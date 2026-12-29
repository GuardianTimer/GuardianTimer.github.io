#!/usr/bin/env python3
"""Verkleinert die Aufnahmen und speichert sie als WebP. Aufruf: bilder.py <Arbeitsordner> (braucht Pillow)"""
import pathlib, sys
from PIL import Image

work = pathlib.Path(sys.argv[1])
img = pathlib.Path(__file__).resolve().parents[2] / "img"
CROPS = {"lock": (0, 2200, 1320, 2540), "island": (0, 0, 1320, 316), "widgets": (60, 250, 1260, 1500)}
for lang in ("de", "en"):
    (img / lang).mkdir(parents=True, exist_ok=True)
    for f in sorted((work / "shots").glob(f"{lang}-*.png")):
        name, im = f.stem[3:], Image.open(f).convert("RGB")
        assert im.size == (1320, 2868), f"{f}: Ausschnitte gelten nur für das iPhone 16 Pro Max"
        if name in CROPS:
            im, name = im.crop(CROPS[name]), name + "-crop"
        im.thumbnail((1120, 1434) if name.endswith("-crop") else (660, 1434), Image.LANCZOS)
        im.save(img / lang / f"{name}.webp", quality=84, method=6)
print("fertig:", img)
