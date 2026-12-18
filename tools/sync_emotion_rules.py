#!/usr/bin/env python3
"""Generate Swift tuning constants from the game's authoritative rules."""
import argparse, json, pathlib, re
root = pathlib.Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--check", action="store_true")
args = parser.parse_args()
source = (root / "scripts/systems/wellbeing_system.gd").read_text()
names = {"JOY_LIMIT": "joyLimit", "JOY_HALF_LIFE": "joyHalfLife", "CONTENT_AFTER": "contentAfter", "LONGING_AFTER": "longingAfter", "SAD_AFTER": "sadAfter", "LONGING_LIMIT": "longingLimit", "SETTLING_SECONDS": "settlingSeconds"}
names.update({"SAD_CARE_AFTER": "sadCareAfter", "WEAK_AFTER": "weakAfter", "SICK_AFTER": "sickAfter",
              "WEAK_NEED": "weakNeed", "SICK_FOOD": "sickFood", "SICK_HYGIENE": "sickHygiene"})
source += "\n" + (root / "scripts/systems/needs_system.gd").read_text()
names["RHYTHM_HORIZON"] = "rhythmHorizon"
lines = ["// BEGIN GENERATED EMOTION RULES", "private enum EmotionRules {"]
for key, name in names.items():
    value = re.search(r"const " + key + r" := ([0-9.]+)", source).group(1)
    lines.append(f"    static let {name} = {value}")
weights = json.loads(re.search(r"const WEIGHTS := (.*)", source).group(1))
lines.append("    static let weights: [String: Double] = [" + ", ".join(json.dumps(k) + ": " + str(v) for k, v in weights.items()) + "]")
lines += ["}", "// END GENERATED EMOTION RULES"]
block = "\n".join(lines)
path = root / "native/ios/Shared/PetSnapshot.swift"
old = path.read_text()
pattern = r"// BEGIN GENERATED EMOTION RULES.*?// END GENERATED EMOTION RULES"
new = re.sub(pattern, lambda _: block, old, flags=re.S) if re.search(pattern, old, re.S) else old + "\n" + block + "\n"
if args.check:
    if old != new: raise SystemExit("Swift emotion rules are stale; run tools/sync_emotion_rules.py")
else: path.write_text(new)
