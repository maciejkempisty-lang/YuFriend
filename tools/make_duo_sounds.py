#!/usr/bin/env python3
"""Render the two toy drums, harmonised reprises and closing flourish. No samples."""
from math import sin, tau, exp
from pathlib import Path
from random import Random
from struct import pack
import wave

RATE = 48000
ROOT = Path(__file__).resolve().parents[1] / "assets/audio/sfx"
C, E, G, A = 261.62557, 329.62756, 391.99544, 440.0


def strike(t, hz, decay, pitch=0.0):
    # A stretched head bends down to the centre pitch just after the hit.
    if t < 0:
        return 0
    phase = hz * (t + pitch * 0.012 * (1 - exp(-t / 0.012)))
    return sin(tau * phase) * (1 - exp(-t / 0.0016)) * exp(-t / decay)


def voice(t, paw, noise):
    if paw:
        # Rounded mallet, short inharmonic overtones, lightly resonant shell.
        return (strike(t, C*2, 0.115) + 0.35*strike(t, C, 0.083) +
                0.28*strike(t, C*4.02, 0.063) + 0.15*strike(t, C*8.15, 0.031) +
                0.08*noise*exp(-t/0.009))
    return (strike(t, G/2, 0.087, 0.7) + 0.66*strike(t, G, 0.081, 0.18) +
            0.25*strike(t, G*1.52, 0.040, 0.29) + 0.22*strike(t, G*2, 0.021) +
            0.23*noise*exp(-t/0.017))


def backing(t, paw):
    notes = [C/2, E, G, E*2] if paw else [G/4, C, E, G*2]
    return sum(0.30*strike(t-0.017*i, hz, 0.16) for i, hz in enumerate(notes))


def ending(t):
    return sum(strike(t-i*0.095, hz, 0.18) + 0.42*strike(t-i*0.095, hz*2, 0.11)
               for i, hz in enumerate((C, E, G, A, C*2))) + backing(t-0.38, True)


def render(name, duration, instrument):
    rng = Random(103)
    samples, noise = [], 0.0
    for i in range(round(RATE*duration)):
        t = i/RATE
        noise = 0.70*noise + 0.30*rng.uniform(-1, 1)
        samples.append(instrument(t, noise)*min(1.0, t/0.0007, (duration-t)/0.045))
    scale = 27500/max(map(abs, samples))
    with wave.open(str(ROOT / (name+".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(b"".join(pack("<h", round(value*scale)) for value in samples))


if __name__ == "__main__":
    for key in ("p", "b"):
        paw = key == "p"
        render("duo_"+key, 0.45, lambda t, n: voice(t, paw, n))
        render("duo_chord_"+key, 0.66, lambda t, n: voice(t, paw, n) + backing(t, paw))
    render("duo_final", 1.15, lambda t, _: ending(t))
