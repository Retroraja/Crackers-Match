# 1 Dec: profile avatars + frame colours (Edit Profile).
# Avatars: the 18 Canva cartoon pictures (art/avatars/<k>.png, 200px) cut to a rounded square that fills the
# frame's inner window -> art/avatars/a_<k>.png. Frames: gold / silver / ruby / emerald rounded rims with a
# soft bevel, drawn big (3x) so they stay sharp in the profile card -> art/avatars/frame_<c>.png (transparent middle).
from PIL import Image, ImageDraw, ImageFilter
import os, sys

D = os.path.join(os.path.dirname(__file__), "../../art/avatars/")
KEYS = ["kabaddi", "comedy", "auto_driver", "belle", "police", "heroine", "college", "village_head", "mother",
        "army", "spy", "thatha", "angry_young", "villain", "king", "robot", "don", "mass_hero"]
S = 396           # frame size (3x of 132)
IN = 15 / 132     # inner window starts here
R_IN = 0.18       # inner corner radius (of size)
COL = {
    "gold": ((255, 236, 150), (232, 168, 40), (150, 92, 10)),
    "silver": ((250, 252, 255), (180, 188, 204), (96, 104, 122)),
    "ruby": ((255, 150, 160), (210, 30, 60), (110, 6, 26)),
    "emerald": ((170, 255, 190), (30, 170, 90), (6, 90, 44)),
}

def rr_mask(size, box, r, ss=4):
    m = Image.new("L", (size * ss, size * ss), 0)
    ImageDraw.Draw(m).rounded_rectangle([v * ss for v in box], r * ss, fill=255)
    return m.resize((size, size), Image.LANCZOS)

def avatar(k):
    src = Image.open(os.path.join(os.path.dirname(__file__), "avatar_src", k + ".png")).convert("RGB")
    n = 192
    a = src.resize((n, n), Image.LANCZOS)
    a.putalpha(rr_mask(n, [0, 0, n - 1, n - 1], n * R_IN / (1 - 2 * IN)))
    a.save(D + "a_" + k + ".png")

def grad(size, c0, c1):
    g = Image.new("RGB", (1, size))
    for y in range(size):
        t = y / (size - 1)
        g.putpixel((0, y), tuple(int(c0[i] + (c1[i] - c0[i]) * t) for i in range(3)))
    return g.resize((size, size))

def frame(c):
    hi, mid, lo = COL[c]
    outer = rr_mask(S, [0, 0, S - 1, S - 1], S * 0.24)
    inner = rr_mask(S, [S * IN, S * IN, S * (1 - IN), S * (1 - IN)], S * R_IN)
    ring = Image.eval(Image.merge("L", [outer]), lambda v: v)
    ring = Image.composite(Image.new("L", (S, S), 0), ring, inner)
    body = grad(S, hi, lo)
    # lighter middle band of the rim (bevel)
    band_o = rr_mask(S, [S * 0.045, S * 0.045, S * 0.955, S * 0.955], S * 0.21)
    band = Image.composite(Image.new("L", (S, S), 0), band_o, inner)
    face = grad(S, tuple(min(255, v + 30) for v in hi), mid)
    img = Image.composite(face, body, band)
    # dark line around the window
    edge = rr_mask(S, [S * (IN - 0.012), S * (IN - 0.012), S * (1 - IN + 0.012), S * (1 - IN + 0.012)], S * (R_IN + 0.01))
    edge = Image.composite(Image.new("L", (S, S), 0), edge, inner)
    img = Image.composite(Image.new("RGB", (S, S), lo), img, edge)
    # top shine
    sh = Image.new("L", (S, S), 0)
    ImageDraw.Draw(sh).rounded_rectangle([S * 0.08, S * 0.035, S * 0.92, S * 0.09], S * 0.03, fill=120)
    sh = sh.filter(ImageFilter.GaussianBlur(S * 0.01))
    img = Image.composite(Image.new("RGB", (S, S), (255, 255, 255)), img, sh)
    img.putalpha(ring)
    img.save(D + "frame_" + c + ".png")

if __name__ == "__main__":
    for k in KEYS:
        avatar(k)
    for c in COL:
        frame(c)
    # preview
    pv = Image.new("RGB", (6 * 150 + 20, 4 * 150 + 20), (30, 60, 140))
    for i, k in enumerate(KEYS + ["", ""]):
        if not k:
            continue
        x, y = 20 + (i % 6) * 150, 20 + (i // 6) * 150
        c = list(COL)[i % 4]
        fr = Image.open(D + "frame_" + c + ".png").resize((130, 130), Image.LANCZOS)
        av = Image.open(D + "a_" + k + ".png")
        w = int(130 * (1 - 2 * IN)) + 2
        av = av.resize((w, w), Image.LANCZOS)
        o = int(130 * IN) - 1
        pv.paste(av, (x + o, y + o), av)
        pv.paste(fr, (x, y), fr)
    pv.save(sys.argv[1] if len(sys.argv) > 1 else "/tmp/avatar_preview.png")
