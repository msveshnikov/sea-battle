"""itch.io cover 630x500 (same art and lettering as the Play banner).

    python scripts/tools/itch_cover.py      -> store/itch/cover_630x500.png
"""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FONT = os.path.join(ROOT, "assets", "fonts", "RussoOne-Regular.ttf")
OUT = os.path.join(ROOT, "store", "itch")
W, H = 630, 500

src = Image.open(os.path.join(ROOT, "concept", "scenes", "battle_day.png")).convert("RGB")
sw, sh = src.size
cw = int(sh * W / H)
left = max(0, min(sw - cw, int(sw * 0.08)))
img = src.crop((left, 0, left + cw, sh)).resize((W, H), Image.LANCZOS)
shade = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(shade)
for y in range(H):
    d.line([(0, y), (W, y)], fill=int(170 * max(0, 1 - y / 240)))
img = Image.composite(Image.new("RGB", img.size, (2, 10, 20)), img, shade)
d = ImageDraw.Draw(img)
for text, size, y, col, stroke in [("SEA BATTLE", 84, 34, (255, 158, 51), 8),
                                   ("Fleet vs fleet • 3D • online", 28, 136, (90, 240, 255), 4)]:
    font = ImageFont.truetype(FONT, size)
    d.text(((W - d.textlength(text, font=font)) / 2, y), text, font=font, fill=col, stroke_width=stroke, stroke_fill=(6, 14, 26))
os.makedirs(OUT, exist_ok=True)
img.save(os.path.join(OUT, "cover_630x500.png"))
print(src.size, "->", os.path.join(OUT, "cover_630x500.png"))
