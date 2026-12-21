#!/usr/bin/env python3
"""Genere un apercu PNG de la watch face Iron Man (fidele au code Monkey C).

Usage: python3 tools/generate_preview.py [sortie.png]
Necessite: pillow + la police Orbitron (telechargee auto dans /tmp).
"""
import math
import os
import subprocess
import sys
import datetime
from PIL import Image, ImageDraw, ImageFont, ImageFilter

S = 3  # supersampling pour l'anticrénelage
W = 390 * S

# --- Palette (identique a IronManView.mc) ---
BG = (10, 10, 10, 255)        # COLOR_BG
RED = (204, 0, 0, 255)        # COLOR_RED
GOLD = (255, 215, 0, 255)     # COLOR_GOLD
CYAN = (0, 212, 255, 255)     # COLOR_ARC_CYAN
GLOW = (0, 136, 204, 255)     # COLOR_ARC_GLOW
WHITE = (255, 255, 255, 255)  # COLOR_TEXT
DIM = (136, 136, 136, 255)    # COLOR_TEXT_DIM
PANEL = (26, 26, 26, 255)     # COLOR_PANEL

# --- Donnees affichees (simulees) ---
NOW = datetime.datetime.now()
TIME_STR = NOW.strftime("%H:%M")
JOURS = ["LUN.", "MAR.", "MER.", "JEU.", "VEN.", "SAM.", "DIM."]
DATE_STR = f"{JOURS[NOW.weekday()]} {NOW.day:02d}/{NOW.month:02d}"
STEPS = "8432"
HEART = "72"
KCAL = "1204"
BATTERY = "86%"
DIST = "5.42 km"

FONT_PATH = "/tmp/orbitron.ttf"
if not os.path.exists(FONT_PATH):
    subprocess.run([
        "curl", "-sL", "--max-time", "20", "-o", FONT_PATH,
        "https://github.com/google/fonts/raw/main/ofl/orbitron/Orbitron%5Bwght%5D.ttf",
    ], check=True)


def sc(v):
    return int(round(v * S))


def font(size, weight=400):
    f = ImageFont.truetype(FONT_PATH, sc(size))
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "preview.png"
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    dc = ImageDraw.Draw(img)
    dc.rectangle([0, 0, W, W], fill=BG)

    cx = cy = sc(195)

    def text_center(y_top, txt, f, fill):
        bbox = dc.textbbox((0, 0), txt, font=f)
        w = bbox[2] - bbox[0]
        dc.text((cx - w / 2 - bbox[0], sc(y_top) - bbox[1]), txt, font=f, fill=fill)

    # --- Header : barres + heure + date ---
    dc.rectangle([0, 0, W, sc(4)], fill=RED)
    dc.rectangle([0, sc(4), W, sc(5)], fill=GOLD)
    text_center(30, TIME_STR, font(46, 700), GOLD)
    text_center(92, DATE_STR, font(13, 400), DIM)

    # --- Arc reactor ---
    R = 65
    glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for r, alpha in [(R + 16, 60), (R + 10, 90), (R + 4, 140)]:
        gd.ellipse([cx - sc(r), cy - sc(r), cx + sc(r), cy + sc(r)],
                   outline=(0, 212, 255, alpha), width=sc(3))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(sc(3))))
    dc = ImageDraw.Draw(img)

    def ring(r, color, width):
        dc.ellipse([cx - sc(r), cy - sc(r), cx + sc(r), cy + sc(r)],
                   outline=color, width=sc(width))

    ring(R + 8, GLOW, 3)
    ring(R + 4, CYAN, 2)
    ring(R, GOLD, 4)
    ring(R - 6, RED, 2)
    dc.ellipse([cx - sc(R - 12), cy - sc(R - 12), cx + sc(R - 12), cy + sc(R - 12)], fill=CYAN)
    dc.ellipse([cx - sc(R - 20), cy - sc(R - 20), cx + sc(R - 20), cy + sc(R - 20)], fill=WHITE)

    # Triangle (markup Iron Man) sur le coeur lumineux
    tr = R - 27
    pts = [(cx + sc(tr) * math.cos(math.radians(a)),
            cy + sc(tr) * math.sin(math.radians(a))) for a in (-90, 30, 150)]
    dc.line([pts[0], pts[1], pts[2], pts[0]], fill=BG, width=sc(3), joint="curve")

    # --- Panneaux de donnees ---
    def panel(x, y, w, h, label, value, accent):
        x0, y0, x1, y1 = sc(x), sc(y), sc(x + w), sc(y + h)
        dc.rounded_rectangle([x0, y0, x1, y1], radius=sc(6),
                             fill=PANEL, outline=accent, width=sc(2))
        for txt, dy, f, fill in [(label, 8, font(9, 500), DIM),
                                 (value, 24, font(17, 600), accent)]:
            bbox = dc.textbbox((0, 0), txt, font=f)
            tw = bbox[2] - bbox[0]
            dc.text(((x0 + x1) / 2 - tw / 2 - bbox[0], y0 + sc(dy) - bbox[1]),
                    txt, font=f, fill=fill)

    pw, ph, m = 100, 50, 15
    panel(m, 125, pw, ph, "PAS", STEPS, GOLD)
    panel(390 - m - pw, 125, pw, ph, "COEUR", HEART, RED)
    panel(m, 215, pw, ph, "KCAL", KCAL, CYAN)
    panel(390 - m - pw, 215, pw, ph, "BATTERIE", BATTERY, GOLD)

    # --- Footer ---
    dc.rectangle([0, sc(385), W, sc(386)], fill=GOLD)
    dc.rectangle([0, sc(386), W, W], fill=RED)
    text_center(362, DIST, font(11, 400), DIM)

    # --- Masque circulaire (ecran rond) + bezel ---
    mask = Image.new("L", (W, W), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, W - 1, W - 1], fill=255)
    final = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    final.paste(img, (0, 0), mask)
    ImageDraw.Draw(final).ellipse([sc(1), sc(1), W - sc(1) - 1, W - sc(1) - 1],
                                  outline=(45, 45, 45, 255), width=sc(3))

    final = final.resize((780, 780), Image.LANCZOS)
    final.save(out)
    print(f"Apercu genere : {out}")


if __name__ == "__main__":
    main()
