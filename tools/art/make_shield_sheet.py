#!/usr/bin/env python3
"""Converte o escudo.gif (o mesmo do projeto Expo) numa folha horizontal PNG, sem perdas.

O Godot não importa GIF. Uso (na raiz do projeto): python3 tools/art/make_shield_sheet.py
"""
import os

from PIL import Image, ImageSequence

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(ROOT, "assets", "legacy-art", "effects", "escudo.gif")
OUTPUT = os.path.join(ROOT, "assets", "effects", "shield", "escudo_sheet.png")

frames = [frame.convert("RGBA") for frame in ImageSequence.Iterator(Image.open(SOURCE))]
size = frames[0].width
sheet = Image.new("RGBA", (size * len(frames), frames[0].height))
for index, frame in enumerate(frames):
    sheet.paste(frame, (index * size, 0))
sheet.save(OUTPUT, optimize=True)
print(len(frames), "quadros", sheet.size)
