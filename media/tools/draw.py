"""Draws media/logo.png (400x400) and media/tooltip.png (a mockup of the crate tooltip)."""
import os, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
FONT = "/usr/share/fonts/truetype/dejavu/"
def font(name, size): return ImageFont.truetype(FONT + name, size)

def logo():
    S = 4; W = 400 * S
    img = Image.new("RGB", (W, W), (18, 16, 24))
    d = ImageDraw.Draw(img)
    # radial glow
    glow = Image.new("L", (W, W), 0); g = ImageDraw.Draw(glow)
    for r in range(W // 2, 0, -8 * S):
        g.ellipse((W/2 - r, W*0.46 - r, W/2 + r, W*0.46 + r), fill=int(120 * (1 - r / (W / 2))))
    img.paste(Image.new("RGB", (W, W), (70, 52, 24)), mask=glow)
    d = ImageDraw.Draw(img)
    # frame
    d.rounded_rectangle((10*S, 10*S, W - 10*S, W - 10*S), radius=28*S, outline=(196, 150, 60), width=5*S)
    d.rounded_rectangle((20*S, 20*S, W - 20*S, W - 20*S), radius=22*S, outline=(110, 80, 34), width=2*S)
    # crate (isometric-ish box)
    cx, cy, s = W*0.42, W*0.50, 108*S
    front = [(cx - s, cy - s*0.35), (cx + s*0.55, cy - s*0.35), (cx + s*0.55, cy + s*0.85), (cx - s, cy + s*0.85)]
    top = [(cx - s, cy - s*0.35), (cx - s*0.55, cy - s*0.85), (cx + s, cy - s*0.85), (cx + s*0.55, cy - s*0.35)]
    side = [(cx + s*0.55, cy - s*0.35), (cx + s, cy - s*0.85), (cx + s, cy + s*0.35), (cx + s*0.55, cy + s*0.85)]
    d.polygon(top, fill=(176, 120, 64)); d.polygon(front, fill=(150, 98, 50)); d.polygon(side, fill=(112, 70, 36))
    plank = (92, 58, 28)
    for i in range(1, 4):  # planks on the front
        y = cy - s*0.35 + i * s*1.2/4
        d.line((cx - s, y, cx + s*0.55, y), fill=plank, width=3*S)
    for poly in (front, top, side): d.line(poly + [poly[0]], fill=(60, 36, 16), width=5*S)
    # cross braces on the front
    d.line((cx - s + 8*S, cy - s*0.35 + 8*S, cx + s*0.55 - 8*S, cy + s*0.85 - 8*S), fill=(120, 78, 38), width=12*S)
    d.line((cx - s + 8*S, cy + s*0.85 - 8*S, cx + s*0.55 - 8*S, cy - s*0.35 + 8*S), fill=(120, 78, 38), width=12*S)
    # gold coins stack
    gx, gy, r = W*0.72, W*0.64, 46*S
    for k in range(3, -1, -1):
        y = gy - k * 15*S
        d.ellipse((gx - r, y - r*0.42 + 10*S, gx + r, y + r*0.42 + 10*S), fill=(120, 84, 10))
        d.ellipse((gx - r, y - r*0.42, gx + r, y + r*0.42), fill=(240, 196, 60), outline=(150, 104, 20), width=3*S)
    d.ellipse((gx - r*0.6, gy - 45*S - r*0.25, gx + r*0.6, gy - 45*S + r*0.25), outline=(255, 232, 140), width=3*S)
    # price tag
    tx, ty = W*0.20, W*0.24
    tag = [(tx, ty), (tx + 120*S, ty - 30*S), (tx + 150*S, ty + 10*S), (tx + 30*S, ty + 40*S)]
    d.polygon(tag, fill=(230, 220, 190), outline=(90, 70, 40))
    d.line((tx + 12*S, ty + 12*S, tx - 20*S, ty + 60*S), fill=(196, 150, 60), width=3*S)
    d.text((tx + 52*S, ty + 2*S), "AH", font=font("DejaVuSans-Bold.ttf", 26*S), fill=(40, 110, 40), anchor="mm")
    # title
    for text, y, size in (("WAYLAID CRATE", 0.80, 34), ("PRICES", 0.90, 40)):
        f = font("DejaVuSerif-Bold.ttf", size*S)
        d.text((W/2 + 2*S, W*y + 3*S), text, font=f, fill=(0, 0, 0), anchor="mm")
        d.text((W/2, W*y), text, font=f, fill=(244, 206, 96), anchor="mm")
    img.resize((400, 400), Image.LANCZOS).save(os.path.join(OUT, "logo.png"))

def tooltip():
    rows = [
        ("Waylaid Crate: Expert Ingots", None, (30, 255, 0), 15, True),
        ("", None, None, 8, False),
        ("Lots (Auctionator)", "30 Favor  7s 79c per Favor", ((255, 153, 51), (153, 153, 153)), 13, False),
        ("> 20 × Mithril Bar", "2g 33s 80c  4 d ago", (64, 255, 64), 13, False),
        ("   15 × Steel Bar  (have 5/15)", "9g 46s", (255, 255, 255), 13, False),
        ("   10 × Gold Bar", "14g 15s", (255, 255, 255), 13, False),
    ]
    S = 2; W, H = 430 * S, 142 * S
    img = Image.new("RGB", (W, H), (8, 8, 20)); d = ImageDraw.Draw(img)
    d.rounded_rectangle((1*S, 1*S, W - 2*S, H - 2*S), radius=6*S, outline=(150, 150, 160), width=2*S)
    y = 12 * S
    for left, right, col, size, bold in rows:
        if col is None: y += size * S; continue
        f = font("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", size * S)
        lc, rc = col if isinstance(col[0], tuple) else (col, col)
        d.text((12*S, y), left, font=f, fill=lc)
        if right: d.text((W - 12*S, y), right, font=f, fill=rc, anchor="ra")
        y += (size + 8) * S
    img.save(os.path.join(OUT, "tooltip.png"))

logo(); tooltip()
