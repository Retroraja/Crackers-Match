# Area 5 new board items (9 Dec). Drawn in the same style as the approved breakables (art/brk/*.png):
# thick dark outline #1B0A24 baked in, light top-left rim, dark bottom-right rim, volume gradients, 312 px canvas
# (object ~240 px in the middle). Drawn 4x and scaled down for sharp edges.
# Output: godot/art/a5i/*.png
import os, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = f"{REPO}/godot/art/a5i"
os.makedirs(OUT, exist_ok=True)
S = 4
N = 312 * S
OUTL = (27, 10, 36, 255)

def canvas(w=N, h=N):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))

def grad(size, c0, c1, vertical=True, radial=False, center=(0.35, 0.3)):
    w, h = size
    g = Image.new("RGBA", (w, h))
    px = g.load()
    for y in range(h):
        for x in range(0, w, 1) if radial else [0]:
            pass
    if radial:
        cx, cy = center[0] * w, center[1] * h
        md = math.hypot(max(cx, w - cx), max(cy, h - cy))
        for y in range(h):
            for x in range(w):
                t = min(1.0, math.hypot(x - cx, y - cy) / md)
                px[x, y] = tuple(int(c0[i] + (c1[i] - c0[i]) * t) for i in range(3)) + (255,)
        return g
    for i in range(h if vertical else w):
        t = i / max(1, (h if vertical else w) - 1)
        col = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3)) + (255,)
        if vertical:
            ImageDraw.Draw(g).line([(0, i), (w, i)], fill=col)
        else:
            ImageDraw.Draw(g).line([(i, 0), (i, h)], fill=col)
    return g

def fill_mask(img, mask, c0, c1=None, vertical=True, radial=False, center=(0.35, 0.3), box=None):
    """paint a gradient through a mask (L image the size of img)"""
    bb = box or mask.getbbox()
    if bb is None:
        return
    x0, y0, x1, y1 = bb
    g = grad((x1 - x0, y1 - y0), c0, c1 or c0, vertical, radial, center) if (c1 and c1 != c0) else Image.new("RGBA", (x1 - x0, y1 - y0), tuple(c0) + (255,))
    layer = canvas(img.size[0], img.size[1])
    layer.paste(g, (x0, y0))
    img.alpha_composite(Image.composite(layer, canvas(img.size[0], img.size[1]), mask))

def mask_poly(pts, size=(N, N)):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return m

def mask_ell(bb, size=(N, N)):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).ellipse(bb, fill=255)
    return m

def mask_rr(bb, r, size=(N, N)):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle(bb, r, fill=255)
    return m

def rim(img, mask, light=(255, 255, 255), a=110, dark=(40, 10, 30), da=90, w=10 * S):
    """light rim top-left, dark rim bottom-right, inside the mask"""
    sh = ImageChops.offset(mask, w // 2, w // 2)
    lt = ImageChops.subtract(mask, sh).filter(ImageFilter.GaussianBlur(w / 3))
    sh2 = ImageChops.offset(mask, -w // 2, -w // 2)
    dk = ImageChops.subtract(mask, sh2).filter(ImageFilter.GaussianBlur(w / 3))
    lt = ImageChops.multiply(lt, mask)
    dk = ImageChops.multiply(dk, mask)
    L = Image.new("RGBA", img.size, light + (0,)); L.putalpha(lt.point(lambda v: v * a // 255))
    D = Image.new("RGBA", img.size, dark + (0,)); D.putalpha(dk.point(lambda v: v * da // 255))
    img.alpha_composite(D); img.alpha_composite(L)

def finish(img, name, outline=14 * S, size=312):
    a = img.split()[3]
    ol = a.point(lambda v: 255 if v > 30 else 0).filter(ImageFilter.MaxFilter(outline | 1)).filter(ImageFilter.GaussianBlur(1.5 * S))
    base = Image.new("RGBA", img.size, OUTL[:3] + (0,))
    base.putalpha(ol)
    base.alpha_composite(img)
    out = base.resize((size, int(size * img.size[1] / img.size[0])), Image.LANCZOS)
    out = out.filter(ImageFilter.UnsharpMask(1.0, 60, 2))
    out.save(f"{OUT}/{name}.png")
    return out

def flame(img, x, y, s, lit=1.0):
    """a small oil-lamp flame centred at x, bottom at y"""
    if lit <= 0:
        return
    gl = Image.new("L", img.size, 0)
    ImageDraw.Draw(gl).ellipse([x - s * 1.4, y - s * 2.6, x + s * 1.4, y + s * 0.2], fill=int(150 * lit))
    gl = gl.filter(ImageFilter.GaussianBlur(s * 0.8))
    G = Image.new("RGBA", img.size, (255, 190, 70, 0)); G.putalpha(gl)
    img.alpha_composite(G)
    pts = [(x, y - s * 2.4), (x + s * 0.55, y - s * 1.0), (x + s * 0.5, y - s * 0.2), (x, y + s * 0.15), (x - s * 0.5, y - s * 0.2), (x - s * 0.55, y - s * 1.0)]
    fill_mask(img, mask_poly(pts, img.size), (255, 120, 30), (255, 230, 120))
    pts2 = [(x, y - s * 1.5), (x + s * 0.28, y - s * 0.6), (x, y - s * 0.05), (x - s * 0.28, y - s * 0.6)]
    fill_mask(img, mask_poly(pts2, img.size), (255, 255, 230), (255, 240, 170))

# ------------------------------------------------------------------ jasmine bunch (goal piece)
def jas_flower(img, cx, cy, r, rot=0.0, bud=False):
    if bud:
        m = mask_ell([cx - r * 0.45, cy - r, cx + r * 0.45, cy + r * 0.3], img.size)
        fill_mask(img, m, (255, 255, 255), (220, 232, 225))
        rim(img, m, a=80, da=60, w=int(r * 0.25))
        return
    for i in range(5):
        a = rot + i * 2 * math.pi / 5
        px, py = cx + math.cos(a) * r * 0.55, cy + math.sin(a) * r * 0.55
        pts = []
        for k in range(16):
            t = k / 16 * 2 * math.pi
            ex = math.cos(t) * r * 0.62
            ey = math.sin(t) * r * 0.32
            pts.append((px + ex * math.cos(a) - ey * math.sin(a), py + ex * math.sin(a) + ey * math.cos(a)))
        m = mask_poly(pts, img.size)
        fill_mask(img, m, (255, 255, 255), (226, 236, 232), radial=True, center=(0.3, 0.3))
        rim(img, m, a=60, da=70, w=int(r * 0.18))
    c = mask_ell([cx - r * 0.2, cy - r * 0.2, cx + r * 0.2, cy + r * 0.2], img.size)
    fill_mask(img, c, (250, 220, 120), (210, 170, 60))

def jasmine():
    img = canvas()
    # green leaves behind
    for a in (-2.3, -0.9, 0.5, 1.9):
        cx, cy = N / 2 + math.cos(a) * 300, N / 2 + 40 + math.sin(a) * 230
        pts = [(N / 2, N / 2 + 40), (cx + math.cos(a + 1.2) * 120, cy + math.sin(a + 1.2) * 120), (cx + math.cos(a) * 140, cy + math.sin(a) * 140), (cx + math.cos(a - 1.2) * 120, cy + math.sin(a - 1.2) * 120)]
        m = mask_poly(pts)
        fill_mask(img, m, (60, 160, 70), (20, 100, 45))
        rim(img, m, a=70, da=80)
        ImageDraw.Draw(img).line([(N / 2, N / 2 + 40), (cx + math.cos(a) * 120, cy + math.sin(a) * 120)], fill=(140, 210, 120, 200), width=8)
    random.seed(4)
    spots = [(0, -60, 150), (-170, 40, 130), (170, 50, 130), (-60, 170, 120), (110, 190, 115), (-200, -150, 95), (200, -140, 95)]
    for x, y, r in spots:
        jas_flower(img, N / 2 + x, N / 2 + y, r, rot=random.random())
    for x, y in [(-30, -260), (60, -250), (-280, 160), (280, 180), (10, 300)]:
        jas_flower(img, N / 2 + x, N / 2 + y, 90, bud=True)
    return finish(img, "jas_1")

# ------------------------------------------------------------------ jasmine basket (spawner, never breaks)
def basket():
    img = canvas()
    cx = N / 2
    # basket body: a wide bowl
    top, bot = N * 0.5, N * 0.86
    pts = [(cx - 470, top), (cx + 470, top), (cx + 360, bot), (cx - 360, bot)]
    body = mask_poly(pts)
    body = ImageChops.lighter(body, mask_ell([cx - 470, top - 60, cx + 470, top + 60]))
    fill_mask(img, body, (214, 160, 90), (140, 88, 40))
    # weave
    d = ImageDraw.Draw(img)
    layer = canvas(); dl = ImageDraw.Draw(layer)
    for i in range(14):
        y = top + 20 + i * (bot - top - 20) / 14
        dl.line([(cx - 480, y), (cx + 480, y)], fill=(110, 68, 30, 190), width=10)
    for j in range(-12, 13):
        x = cx + j * 40
        for i in range(14):
            y = top + 20 + i * (bot - top - 20) / 14
            if (i + j) % 2 == 0:
                dl.rounded_rectangle([x - 16, y + 4, x + 16, y + (bot - top) / 14 - 4], 6, fill=(236, 190, 120, 160))
    img.alpha_composite(Image.composite(layer, canvas(), body))
    rim(img, body, a=90, da=110, w=40)
    # rim of the basket (thick plaited band)
    band = mask_ell([cx - 490, top - 70, cx + 490, top + 70])
    hole = mask_ell([cx - 440, top - 45, cx + 440, top + 45])
    ring_m = ImageChops.subtract(band, hole)
    fill_mask(img, ring_m, (236, 186, 110), (150, 95, 40))
    for k in range(40):
        a = k / 40 * 2 * math.pi
        x = cx + math.cos(a) * 465; y = top + math.sin(a) * 58
        d.ellipse([x - 14, y - 8, x + 14, y + 8], fill=(120, 70, 30, 150))
    # jasmine heaped inside
    random.seed(9)
    inside = canvas()
    for i in range(26):
        x = cx + random.uniform(-380, 380)
        y = top - random.uniform(-10, 150) - (1 - abs(x - cx) / 420) * 110
        jas_flower(inside, x, y, random.uniform(70, 95), rot=random.random(), bud=random.random() < 0.25)
    img.alpha_composite(inside)
    # a garland string hanging over the edge
    for k in range(9):
        t = k / 8
        x = cx + 250 + t * 160; y = top + 30 + math.sin(t * math.pi) * 180
        jas_flower(img, x, y, 48, bud=True)
    return finish(img, "basket")

# ------------------------------------------------------------------ kuthu vilakku v2 (10 Dec): slim, fits the tile,
# polished brass (dark edges, bright centre streak, engraved rings). NO flames in the picture: the game draws live
# flickering flames on the lit wicks. Wick tips (in 312-px image units) are in LAMP_WICKS (copied into cm_game.gd).
LAMP_WICKS = []
def brass(img, m, box=None):
    bb = box or m.getbbox()
    if bb is None:
        return
    x0, y0, x1, y1 = bb
    w, h = x1 - x0, y1 - y0
    g = Image.new("RGBA", (w, h))
    stops = [(0.0, (120, 70, 10)), (0.18, (210, 150, 40)), (0.38, (255, 236, 150)), (0.5, (255, 250, 210)), (0.62, (240, 196, 80)), (0.85, (170, 108, 18)), (1.0, (95, 55, 8))]
    d = ImageDraw.Draw(g)
    for i in range(w):
        t = i / max(1, w - 1)
        for k in range(len(stops) - 1):
            if stops[k][0] <= t <= stops[k + 1][0]:
                f = (t - stops[k][0]) / (stops[k + 1][0] - stops[k][0])
                c = tuple(int(stops[k][1][j] + (stops[k + 1][1][j] - stops[k][1][j]) * f) for j in range(3))
                break
        d.line([(i, 0), (i, h)], fill=c + (255,))
    layer = canvas(); layer.paste(g, (x0, y0))
    img.alpha_composite(Image.composite(layer, canvas(), m))
    rim(img, m, light=(255, 255, 230), a=90, dark=(60, 30, 0), da=120, w=22)

def engrave(img, y, x0, x1):
    d = ImageDraw.Draw(img)
    d.line([(x0, y), (x1, y)], fill=(110, 60, 5, 200), width=7)
    d.line([(x0, y + 7), (x1, y + 7)], fill=(255, 240, 170, 170), width=4)

def lamp(lit):
    global LAMP_WICKS
    img = canvas()
    cx = N / 2
    def E(x0, y0, x1, y1):
        return mask_ell([cx + x0 * N, y0 * N, cx + x1 * N, y1 * N])
    def P(pts):
        return mask_poly([(cx + x * N, y * N) for x, y in pts])
    # foot: wide round base in two tiers
    brass(img, E(-0.3, 0.86, 0.3, 0.97))
    brass(img, P([(-0.27, 0.9), (0.27, 0.9), (0.19, 0.8), (-0.19, 0.8)]))
    brass(img, E(-0.2, 0.77, 0.2, 0.84))
    engrave(img, 0.865 * N, cx - 0.24 * N, cx + 0.24 * N)
    # stem with bulbs and rings
    brass(img, P([(-0.045, 0.79), (0.045, 0.79), (0.035, 0.42), (-0.035, 0.42)]))
    for yy, rw in ((0.72, 0.09), (0.6, 0.075), (0.5, 0.085)):
        brass(img, E(-rw, yy - 0.04, rw, yy + 0.04))
        engrave(img, yy * N, cx - rw * 0.8 * N, cx + rw * 0.8 * N)
    # oil bowl: a shallow dish with 5 spouts (petals) round the rim
    brass(img, P([(-0.33, 0.33), (0.33, 0.33), (0.2, 0.44), (-0.2, 0.44)]))
    brass(img, E(-0.36, 0.29, 0.36, 0.37))
    oil = E(-0.3, 0.305, 0.3, 0.35)
    fill_mask(img, oil, (130, 70, 15), (80, 40, 5))
    LAMP_WICKS = []
    for i in range(5):
        a = math.pi * (1.0 + i / 4.0)
        sx = cx + math.cos(a) * 0.38 * N
        sy = 0.33 * N + math.sin(a) * 0.05 * N
        dx = math.cos(a)
        brass(img, P([((sx - cx) / N - 0.045, 0.335), ((sx - cx) / N + 0.045, 0.335), ((sx - cx) / N + 0.02 * dx + 0.02, 0.285 + math.sin(a) * 0.03), ((sx - cx) / N + 0.02 * dx - 0.02, 0.285 + math.sin(a) * 0.03)]))
        wx, wy = sx + dx * 0.02 * N, 0.285 * N + math.sin(a) * 0.03 * N
        d = ImageDraw.Draw(img)
        d.line([(wx, wy + 8), (wx, wy - 26)], fill=(250, 244, 225, 255), width=16)
        d.ellipse([wx - 9, wy - 38, wx + 9, wy - 20], fill=(70, 40, 25, 255) if i >= lit else (255, 200, 90, 255))
        LAMP_WICKS.append((round(wx / S, 1), round((wy - 30) / S, 1)))
    # the top finial: a small swan (annam) on a spike
    brass(img, P([(-0.018, 0.29), (0.018, 0.29), (0.014, 0.13), (-0.014, 0.13)]))
    brass(img, E(-0.06, 0.08, 0.06, 0.15))
    brass(img, P([(-0.03, 0.09), (0.03, 0.09), (0.0, 0.03)]))
    return finish(img, "lamp_%d" % lit, outline=11 * S)

# ------------------------------------------------------------------ temple elephant (2x2 -> 624 px), hunger 4..0
def elephant(hunger):
    W = 2 * N
    img = canvas(W, W)
    cx = W / 2
    sk0, sk1 = (150, 150, 165), (88, 86, 104)
    def part(m, c0=sk0, c1=sk1, vert=True, a=90, da=120):
        fill_mask(img, m, c0, c1, vertical=vert)
        rim(img, m, a=a, da=da, w=50)
    size = (W, W)
    # ears
    for side in (-1, 1):
        ex = cx + side * 560
        pts = [(cx + side * 260, W * 0.22), (ex + side * 200, W * 0.2), (ex + side * 260, W * 0.42), (ex + side * 170, W * 0.66), (cx + side * 300, W * 0.62)]
        m = mask_poly(pts, size)
        m = ImageChops.lighter(m, mask_ell([ex - 260, W * 0.14, ex + 260, W * 0.66], size))
        part(m, (160, 150, 170), (100, 92, 112))
        inner = mask_ell([ex - 190, W * 0.22, ex + 190, W * 0.58], size)
        fill_mask(img, inner, (196, 150, 160), (150, 110, 125))
    # head
    head = mask_ell([cx - 420, W * 0.1, cx + 420, W * 0.7], size)
    part(head)
    # trunk (curving down, curled tip)
    tr = Image.new("L", size, 0)
    dtr = ImageDraw.Draw(tr)
    pts = []
    for k in range(40):
        t = k / 39
        x = cx + math.sin(t * 2.4) * 90 * t
        y = W * 0.5 + t * W * 0.38
        w = 150 * (1 - 0.55 * t)
        pts.append((x, y, w))
    for x, y, w in pts:
        dtr.ellipse([x - w, y - w, x + w, y + w], fill=255)
    tip = pts[-1]
    dtr.ellipse([tip[0] - 40, tip[1] - 120, tip[0] + 160, tip[1] + 50], fill=255)
    part(tr, (150, 148, 165), (95, 92, 110), vert=False)
    for k in range(4, 38, 3):   # trunk wrinkles
        x, y, w = pts[k]
        ImageDraw.Draw(img).arc([x - w * 0.9, y - 20, x + w * 0.9, y + 20], 20, 160, fill=(70, 66, 84, 170), width=8)
    # tusks
    for side in (-1, 1):
        tm = mask_poly([(cx + side * 150, W * 0.6), (cx + side * 230, W * 0.6), (cx + side * 330, W * 0.82), (cx + side * 290, W * 0.84)], size)
        fill_mask(img, tm, (255, 250, 235), (215, 200, 170))
        rim(img, tm, a=120, da=80, w=24)
        xa, xb = sorted([cx + side * 150, cx + side * 235]); ImageDraw.Draw(img).rectangle([xa - 10, W * 0.6, xb + 10, W * 0.63], fill=(232, 182, 60, 255))
    # eyes
    for side in (-1, 1):
        ex, ey = cx + side * 200, W * 0.42
        ImageDraw.Draw(img).ellipse([ex - 40, ey - 30, ex + 40, ey + 30], fill=(250, 245, 235, 255))
        ImageDraw.Draw(img).ellipse([ex - 22, ey - 22, ex + 22, ey + 22], fill=(40, 25, 20, 255))
        ImageDraw.Draw(img).ellipse([ex - 8, ey - 14, ex + 4, ey - 2], fill=(255, 255, 255, 255))
        ImageDraw.Draw(img).arc([ex - 60, ey - 60, ex + 60, ey + 10], 200, 340, fill=(70, 66, 84, 200), width=10)
    # gold forehead caparison (nettipattam): a shield of gold discs with a red edge and bells
    cap_pts = [(cx, W * 0.05), (cx + 230, W * 0.14), (cx + 170, W * 0.42), (cx, W * 0.56), (cx - 170, W * 0.42), (cx - 230, W * 0.14)]
    cap = mask_poly(cap_pts, size)
    fill_mask(img, cap, (200, 30, 40), (140, 10, 25))
    inner = mask_poly([(cx, W * 0.08), (cx + 200, W * 0.155), (cx + 148, W * 0.405), (cx, W * 0.525), (cx - 148, W * 0.405), (cx - 200, W * 0.155)], size)
    gl = canvas(W, W); dg = ImageDraw.Draw(gl)
    for row in range(9):
        y = W * 0.1 + row * W * 0.048
        for col in range(-5, 6):
            x = cx + col * 48 + (24 if row % 2 else 0)
            dg.ellipse([x - 21, y - 21, x + 21, y + 21], fill=(255, 210, 80, 255), outline=(170, 110, 20, 255), width=5)
            dg.ellipse([x - 8, y - 12, x + 4, y - 2], fill=(255, 250, 210, 255))
    img.alpha_composite(Image.composite(gl, canvas(W, W), inner))
    rim(img, cap, a=120, da=100, w=30)
    # three gold bells at the bottom of the caparison
    for bx in (-110, 0, 110):
        bm = mask_ell([cx + bx - 34, W * 0.5 - 20 + (0 if bx == 0 else -60), cx + bx + 34, W * 0.5 + 48 + (0 if bx == 0 else -60)], size)
        fill_mask(img, bm, (255, 226, 120), (190, 130, 20))
    # hunger: banana bunch icons on the left side = bananas still wanted (hunger), eaten ones fade
    return finish(img, "eleph_%d" % hunger, outline=16 * S, size=624)

# ------------------------------------------------------------------ banana (flies to the elephant when fed)
def banana():
    img = canvas()
    ox, oy = N / 2 + 150, N * 0.12
    for i, off in enumerate((-70, 0, 70)):
        pts = []
        R0 = 560 + off
        for k in range(30):
            t = k / 29
            a = math.pi * (0.2 + 0.62 * t)
            pts.append((ox + math.cos(a) * R0, oy + math.sin(a) * R0))
        for k in range(29, -1, -1):
            t = k / 29
            a = math.pi * (0.2 + 0.62 * t)
            w = 120 * math.sin(t * math.pi) ** 0.7 + 14
            pts.append((ox + math.cos(a) * (R0 - w), oy + math.sin(a) * (R0 - w)))
        m = mask_poly(pts)
        fill_mask(img, m, (255, 236, 100), (222, 168, 28))
        rim(img, m, a=130, da=120, w=34)
        # dark tip at the free end
        t = 0.0; a2 = math.pi * 0.2
        ImageDraw.Draw(img).ellipse([ox + math.cos(a2) * (R0 - 60) - 22, oy + math.sin(a2) * (R0 - 60) - 22, ox + math.cos(a2) * (R0 - 60) + 22, oy + math.sin(a2) * (R0 - 60) + 22], fill=(90, 60, 20, 255))
    # the crown where the bananas join (at the left ends)
    a3 = math.pi * 0.82
    jx, jy = ox + math.cos(a3) * 520, oy + math.sin(a3) * 520
    st = mask_poly([(jx - 40, jy - 30), (jx + 40, jy + 30), (jx - 90, jy - 200), (jx - 160, jy - 160)])
    fill_mask(img, st, (140, 170, 60), (80, 110, 30))
    rim(img, st, a=110, da=110, w=24)
    return finish(img, "banana")

# ------------------------------------------------------------------ shop shutter (closed) and its rolled-up state
def shutter():
    img = canvas()
    x0, x1, y0, y1 = N * 0.08, N * 0.92, N * 0.1, N * 0.92
    body = mask_rr([x0, y0, x1, y1], 30)
    fill_mask(img, body, (62, 140, 110), (30, 86, 70))
    d = ImageDraw.Draw(img)
    slats = 11
    for i in range(slats):
        y = y0 + 60 + i * (y1 - y0 - 80) / slats
        d.rectangle([x0 + 10, y, x1 - 10, y + 22], fill=(20, 60, 50, 200))
        d.rectangle([x0 + 10, y + 22, x1 - 10, y + 34], fill=(130, 210, 180, 140))
    d.rounded_rectangle([x0, y0, x1, y0 + 70], 24, fill=(40, 100, 80, 255))
    d.rounded_rectangle([x0 - 10, y1 - 70, x1 + 10, y1], 16, fill=(160, 130, 60, 255))
    # padlock
    lx, ly = N / 2, y1 - 150
    d.arc([lx - 70, ly - 150, lx + 70, ly - 10], 180, 360, fill=(190, 190, 200, 255), width=26)
    lock = mask_rr([lx - 100, ly - 70, lx + 100, ly + 90], 26)
    fill_mask(img, lock, (255, 220, 110), (180, 120, 20))
    d.ellipse([lx - 18, ly - 10, lx + 18, ly + 26], fill=(60, 40, 20, 255))
    d.rectangle([lx - 7, ly + 10, lx + 7, ly + 55], fill=(60, 40, 20, 255))
    rim(img, body, a=120, da=120, w=40)
    rim(img, lock, a=140, da=110, w=26)
    finish(img, "shut_c", outline=10 * S)
    # open: just the rolled-up drum at the top of the cell
    img = canvas()
    drum = mask_rr([x0 - 10, y0 - 20, x1 + 10, y0 + 120], 60)
    fill_mask(img, drum, (90, 170, 140), (30, 86, 70))
    for i in range(6):
        ImageDraw.Draw(img).line([(x0, y0 + 5 + i * 20), (x1, y0 + 5 + i * 20)], fill=(20, 60, 50, 160), width=6)
    rim(img, drum, a=140, da=120, w=30)
    return finish(img, "shut_o", outline=10 * S)

# ------------------------------------------------------------------ smoke (spreads)
def smoke():
    img = canvas()
    random.seed(21)
    blobs = [(0, 40, 300), (-200, 100, 220), (210, 90, 230), (-120, -120, 220), (140, -140, 210), (0, -230, 170), (-260, -40, 170), (270, -30, 170)]
    m = Image.new("L", (N, N), 0)
    for x, y, r in blobs:
        ImageDraw.Draw(m).ellipse([N / 2 + x - r, N / 2 + y - r, N / 2 + x + r, N / 2 + y + r], fill=255)
    fill_mask(img, m, (205, 205, 215), (110, 108, 125))
    # inner puffs for volume
    for x, y, r in blobs:
        pm = mask_ell([N / 2 + x - r * 0.75, N / 2 + y - r * 0.85, N / 2 + x + r * 0.6, N / 2 + y + r * 0.45])
        pm = ImageChops.multiply(pm, m)
        L = Image.new("RGBA", (N, N), (240, 240, 248, 0)); L.putalpha(pm.point(lambda v: v * 120 // 255).filter(ImageFilter.GaussianBlur(30)))
        img.alpha_composite(L)
    # dark swirl lines
    d = ImageDraw.Draw(img)
    for k in range(3):
        r = 120 + k * 90
        d.arc([N / 2 - r, N / 2 - r + 30, N / 2 + r, N / 2 + r + 30], 200 + k * 30, 330 + k * 30, fill=(80, 78, 96, 170), width=18)
    rim(img, m, a=110, da=120, w=50)
    return finish(img, "smoke_1")

# ------------------------------------------------------------------ pushcart belt (10 Dec, banner + goal art):
# a wooden thallu-vandi pushcart loaded with cracker boxes, riding a dark belt with yellow arrows
def belt():
    img = canvas()
    cx = N / 2
    # belt
    bm = mask_rr([N * 0.04, N * 0.74, N * 0.96, N * 0.92], 60)
    fill_mask(img, bm, (70, 68, 82), (34, 32, 42))
    d = ImageDraw.Draw(img)
    for k in range(6):
        ax = N * 0.12 + k * N * 0.15
        d.line([(ax, N * 0.775), (ax + 50, N * 0.83), (ax, N * 0.885)], fill=(255, 205, 70, 230), width=22, joint="curve")
    for x in (N * 0.1, N * 0.9):
        rm = mask_ell([x - 70, N * 0.76, x + 70, N * 0.9])
        fill_mask(img, rm, (150, 150, 165), (80, 80, 95))
    rim(img, bm, a=80, da=110, w=30)
    # cart bed
    bed = mask_rr([N * 0.14, N * 0.46, N * 0.86, N * 0.6], 24)
    fill_mask(img, bed, (190, 120, 60), (120, 70, 30))
    for k in range(5):
        y = N * 0.47 + k * N * 0.026
        d.line([(N * 0.15, y), (N * 0.85, y)], fill=(100, 55, 20, 170), width=8)
    rim(img, bed, a=110, da=110, w=30)
    # handle
    hm = mask_poly([(N * 0.84, N * 0.5), (N * 0.98, N * 0.36), (N * 0.99, N * 0.39), (N * 0.86, N * 0.54)])
    fill_mask(img, hm, (170, 110, 50), (110, 65, 25))
    # spoked wheels
    for wx in (N * 0.3, N * 0.7):
        wm = mask_ell([wx - 130, N * 0.55, wx + 130, N * 0.81])
        hole = mask_ell([wx - 95, N * 0.585, wx + 95, N * 0.775])
        ring_ = ImageChops.subtract(wm, hole)
        fill_mask(img, ring_, (60, 50, 50), (25, 20, 20))
        wy = N * 0.68
        for a in range(6):
            an = a * math.pi / 3
            d.line([(wx - math.cos(an) * 100, wy - math.sin(an) * 100), (wx + math.cos(an) * 100, wy + math.sin(an) * 100)], fill=(150, 90, 40, 255), width=18)
        hub = mask_ell([wx - 30, wy - 30, wx + 30, wy + 30])
        fill_mask(img, hub, (255, 210, 90), (180, 120, 20))
        rim(img, ring_, a=90, da=110, w=24)
    # cracker boxes stacked on the cart
    cols = [((230, 50, 60), (255, 220, 90)), ((40, 110, 210), (255, 255, 255)), ((40, 160, 90), (255, 230, 120)), ((240, 140, 30), (120, 20, 40)), ((150, 60, 180), (255, 215, 80))]
    boxes = [(0.18, 0.36, 0.34, 0.47), (0.35, 0.35, 0.52, 0.47), (0.53, 0.37, 0.68, 0.47), (0.69, 0.36, 0.83, 0.47), (0.25, 0.25, 0.43, 0.36), (0.44, 0.24, 0.62, 0.35), (0.6, 0.26, 0.76, 0.36), (0.36, 0.14, 0.54, 0.24)]
    for i, (x0, y0, x1, y1) in enumerate(boxes):
        c0, c1 = cols[i % len(cols)]
        m = mask_rr([N * x0, N * y0, N * x1, N * y1], 14)
        fill_mask(img, m, c0, tuple(int(v * 0.7) for v in c0))
        bx, by = N * (x0 + x1) / 2, N * (y0 + y1) / 2
        d.regular_polygon((bx, by, (y1 - y0) * N * 0.3), 5, fill=c1 + (255,))
        d.rectangle([N * x0 + 10, N * y1 - 26, N * x1 - 10, N * y1 - 14], fill=c1 + (200,))
        rim(img, m, a=120, da=110, w=22)
    return finish(img, "belt")

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        for f in sys.argv[1:]:
            if f == "lamp":
                for k in range(6): lamp(k)
                print("LAMP_WICKS", LAMP_WICKS)
            else:
                globals()[f]()
        raise SystemExit
    jasmine(); basket(); banana(); shutter(); smoke()
    for k in range(6):
        lamp(k)
    print("LAMP_WICKS", LAMP_WICKS)
    for h in range(5):
        elephant(h)
    print("ok", sorted(os.listdir(OUT)))
