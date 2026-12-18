"""Render the original YuFriend guitar phrase using plucked string modes."""
from array import array
from math import exp, pi, sin, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 48000
LENGTH = 2.85
# A fingerpicked G6 figure, then a soft rolled G chord.
# Onset (s), MIDI note, strength, sounding time (s).
NOTES = (
    (0.000, 43, .76, 1.26), (0.036, 59, .70, .67),
    (0.286, 62, .83, .46), (0.498, 64, .88, .31),
    (0.861, 67, .92, .35), (1.095, 64, .66, .32),
    (1.351, 43, .67, 1.45), (1.384, 55, .50, 1.39),
    (1.417, 59, .47, 1.34), (1.456, 62, .75, 1.36),
)


def render():
    mix = [0.] * round(LENGTH * RATE)
    rng = Random(86)
    for start, midi, level, duration in NOTES:
        first = round(start * RATE)
        string = [0.] * round(duration * RATE)
        freq = 440 * 2 ** ((midi - 69) / 12)
        pick = rng.uniform(.14, .21)
        # Position of the fingertip shapes the harmonics. Higher modes ring
        # slightly sharp and die out first, leaving a warm fundamental.
        for n in range(1, 25):
            hz = freq * n * (1 + .000018 * n * n)
            amp = sin(pi * pick * n) / (n ** 1.31)
            phase = rng.uniform(-.45, .45)
            fall = exp(-(2.5 + .21 * n + .088 * n * n) / RATE)
            for i in range(len(string)):
                string[i] += amp * sin(phase)
                phase += tau * hz / RATE
                amp *= fall
        for i, sample in enumerate(string):
            t = i / RATE
            attack = .065 * rng.uniform(-1, 1) * exp(-260 * t)
            envelope = min(1., t / .002, (duration - t) / .064)
            mix[first + i] += (sample + attack) * envelope * level
    # Short room reflections, with a fade to silence before the clip ends.
    for delay, gain in ((.021, .105), (.037, .065), (.053, .045)):
        lag = round(delay * RATE)
        for i in range(lag, len(mix)):
            mix[i] += mix[i - lag] * gain
    peak = max(map(abs, mix))
    return array('h', (round(x * 27200 / peak * min(1, (len(mix)-1-i) / (.09 * RATE)))
                       for i, x in enumerate(mix)))


if __name__ == '__main__':
    data = render()
    if sys.byteorder != 'little':
        data.byteswap()
    out = Path(__file__).resolve().parents[1] / 'assets/audio/sfx/guitar.wav'
    with wave.open(str(out), 'wb') as wav:
        wav.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        wav.writeframes(data.tobytes())
