#!/usr/bin/env python3
"""Builds GuitarTuner/Resources/Localizable.xcstrings from the Flutter .arb files.

Keys stay the same as the Flutter app. ICU placeholders become positional
%n$@ arguments in the order they appear in the English string. ICU plurals
(`{count, plural, one{..} other{..}}`) become two keys, `<key>.one` and
`<key>.other`; the app picks one by count (see `Localized.plural`). Entries in
swift_only_strings.json add strings or override Flutter-only wording.

Usage: python3 -I swift/scripts/arb_to_xcstrings.py
"""
import json
import pathlib
import re

here = pathlib.Path(__file__).resolve().parent
swift = here.parent
arb_dir = swift.parent / "flutter" / "lib" / "l10n"
out = swift / "GuitarTuner" / "Resources" / "Localizable.xcstrings"

langs = {"en": json.loads((arb_dir / "app_en.arb").read_text()),
         "es": json.loads((arb_dir / "app_es.arb").read_text())}
extra = json.loads((here / "swift_only_strings.json").read_text())
placeholder = re.compile(r"\{(\w+)\}")
plural = re.compile(r"^\{(\w+),\s*plural,\s*one\{(.*?)\}\s*other\{(.*)\}\}$")


def convert(text, order):
    return placeholder.sub(lambda m: f"%{order.index(m.group(1)) + 1}$@", text.replace("%", "%%"))


def entry(values):
    return {"extractionState": "manual", "localizations": {
        lang: {"stringUnit": {"state": "translated", "value": v}} for lang, v in values.items()}}


strings = {}
for key, en in langs["en"].items():
    if key.startswith("@") or key == "@@locale":
        continue
    if plural.match(en):
        for form in (2, 3):  # one, other
            label = "one" if form == 2 else "other"
            values = {}
            for lang, data in langs.items():
                m = plural.match(data.get(key, en))
                text = m.group(form).replace("{" + m.group(1) + "}", "{count}")
                values[lang] = convert(text, ["count"])
            strings[f"{key}.{label}"] = entry(values)
        continue
    order = list(dict.fromkeys(placeholder.findall(en)))
    strings[key] = entry({lang: convert(data.get(key, en), order) for lang, data in langs.items()})

for key, values in extra.items():
    strings[key] = entry(values)

out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps({"sourceLanguage": "en", "strings": dict(sorted(strings.items())), "version": "1.0"},
                          ensure_ascii=False, indent=2) + "\n")
print(f"wrote {len(strings)} strings to {out.relative_to(swift.parent)}")
