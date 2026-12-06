#!/usr/bin/env python3
"""Fondo de sway: casi negro, un brillo cobalto difuso y una rejilla tenue que se apaga
hacia los bordes. Uso: wallpaper.py salida.png [ancho alto]. Necesita Pillow."""
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops

out = sys.argv[1]
w, h = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (1920, 1200)

base = Image.new("RGB", (w, h), (4, 6, 12))

# Brillos: uno grande abajo a la izquierda y otro pequeño arriba a la derecha
glow = Image.new("RGB", (w, h), (0, 0, 0))
d = ImageDraw.Draw(glow)
d.ellipse((-w * 0.25, h * 0.45, w * 0.55, h * 1.45), fill=(10, 45, 140))
d.ellipse((w * 0.70, -h * 0.30, w * 1.15, h * 0.35), fill=(6, 30, 95))
glow = glow.filter(ImageFilter.GaussianBlur(w // 7))
base = ImageChops.add(base, glow)

# Rejilla fina, más visible en el centro
grid = Image.new("RGB", (w, h), (0, 0, 0))
g = ImageDraw.Draw(grid)
step = 48
for x in range(0, w, step):
    g.line((x, 0, x, h), fill=(16, 28, 56), width=1)
for y in range(0, h, step):
    g.line((0, y, w, y), fill=(16, 28, 56), width=1)
mask = Image.new("L", (w, h), 0)
ImageDraw.Draw(mask).ellipse((w * 0.05, h * 0.05, w * 0.95, h * 0.95), fill=255)
mask = mask.filter(ImageFilter.GaussianBlur(w // 8))
base = Image.composite(ImageChops.add(base, grid), base, mask)

# Una línea de luz diagonal muy suave
streak = Image.new("RGB", (w, h), (0, 0, 0))
ImageDraw.Draw(streak).line((w * 0.35, h, w * 0.95, 0), fill=(40, 90, 200), width=2)
streak = streak.filter(ImageFilter.GaussianBlur(3))
base = ImageChops.add(base, streak)

base.save(out)
