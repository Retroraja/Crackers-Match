# Area 5 (8 Dec): MERSAL Crackers, Madurai. Same pipeline and look as Area 2 (tools/a2gen.py): textured .glb pieces
# from Poly Haven CC0 textures (in /home/claude/dl/ph) + painted signs. Reuses a2gen's Builder / building() / materials.
# Makes: m_row (Madurai shop row), m_old (our old empty shop, faded), m_new (same shop freshly painted),
# m_road (street), gopuram (temple tower, far behind), m_board (blank old board).
# usage: python3 tools/a5gen.py [out_dir]
import os, sys, math, random
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT5 = sys.argv[1] if len(sys.argv) > 1 else f"{REPO}/godot/art/a5/gen"
src = open(f"{REPO}/tools/a2gen.py").read()
src = src.replace("/home/claude/repo/godot", f"{REPO}/godot")
src = src.replace('if im is not None and im.size[0] > 8:\n                    im.format = "JPEG"', 'if im is not None and im.size[0] > 8:\n                    im.format = "PNG" if im.mode == "RGBA" else "JPEG"')
src = src[:src.rindex("shutter(); street();")]       # definitions only, no Area 2 export
sys.argv = [sys.argv[0], OUT5]
exec(src)
random.seed(11)

# ---------------------------------------------------------------- the street (same road, warmer paving)
def m_road():
    B = Builder()
    asph = mat("asph5", ph("asphalt_02"), ph("asphalt_02", "nor_gl"), tint=(1.0, 0.97, 0.94), tile=5.0, rough=0.95)
    pave = mat("pave5", ph("brick_pavement_02"), ph("brick_pavement_02", "nor_gl"), tint=(1.3, 1.12, 0.98), tile=2.5)
    curb = mat("curb5", ph("concrete_wall_006"), tint=(1.2, 1.16, 1.08), tile=1.5)
    paint = mat("paint", flat((236, 232, 216)), rough=0.8)
    X0, X1 = -70, 70
    B.quad(asph, (X0, 0, 16.0), (X1 - X0, 0, 0), (0, 0, -12.6))
    B.box(pave, (0, 0.09, 1.6), (X1 - X0, 0.18, 3.2), "st")
    B.box(curb, (0, 0.1, 3.3), (X1 - X0, 0.2, 0.2), "st")
    for i in range(int((X1 - X0) / 2)):
        B.quad(mat("paintW", flat((235, 232, 225)), rough=0.8) if i % 2 else mat("paintK", flat((40, 40, 40))), (X0 + i * 2, 0.0, 3.401), (2, 0, 0), (0, 0.2, 0))
    B.box(pave, (0, 0.09, 17.6), (X1 - X0, 0.18, 3.2), "st")
    B.box(curb, (0, 0.1, 15.9), (X1 - X0, 0.2, 0.2), "sn")
    B.quad(pave, (X0, 0.18, 40), (X1 - X0, 0, 0), (0, 0, -20.8))
    for x in range(X0, X1, 6):
        B.quad(paint, (x, 0.012, 9.8), (3.0, 0, 0), (0, 0, -0.16))
    B.save("m_road")

# ---------------------------------------------------------------- our shop: old (faded) and new
def m_shop():
    B = Builder()
    building(B, -4.0, 4.0, 2, plaster("clay_plaster", (1.0, 0.9, 0.8)), shutter="box", shop="empty", tank=True, step=True)
    B.save("m_old")
    B = Builder()
    building(B, -4.0, 4.0, 2, plaster("painted_plaster_wall", (1.32, 1.2, 0.95)), shutter="box", shop="empty", tank=True, step=True,
             pillar=plaster("painted_plaster_wall", (1.15, 0.28, 0.25)),
             room=(plaster("painted_plaster_wall", (1.3, 1.05, 0.45)), plaster("painted_plaster_wall", (0.55, 1.15, 1.08))))
    B.save("m_new")
    # the old blank board: faded wood with peeled paint, no name
    B = Builder()
    im = sign_img("", (150, 120, 90), (0, 0, 0), w=1024, h=160, border=(110, 85, 60), old=0.25)
    B.quad(mat("blank", im, rough=0.9, tile=1.0), (-3.5, -0.48, 0), (7.0, 0, 0), (0, 0.96, 0), (0, 0), (1, 1))
    B.save("m_board")

# ---------------------------------------------------------------- Madurai shop row
def m_row():
    B = Builder()
    building(B, -12.6, -4.0, 3, plaster("painted_plaster_wall", (1.25, 0.95, 0.62)), sign=("MEENAKSHI SILKS", (128, 20, 60), (255, 220, 120), "SAREES · DHOTIS"), shop="sarees", balcony=True, awning=((150, 30, 70), (255, 236, 200)), ac=2)
    building(B, -20.6, -12.6, 2, plaster("blue_plaster_weathered", (1.0, 1.05, 1.05)), sign=("JIGARTHANDA", (30, 90, 160), (255, 243, 196), "FAMOUS SINCE 1977"), shop="kaapi", tank=True, awning=((30, 90, 160), (240, 240, 235)))
    building(B, -29.6, -20.6, 4, plaster("yellow_plaster", (1.15, 1.05, 0.85)), sign=("KONAR MESS", (150, 30, 30), (255, 240, 200), "MEALS · KARI DOSAI"), shop="sweets", balcony=True, ac=1)
    building(B, -38.6, -29.6, 3, plaster("clay_plaster", (1.1, 0.95, 0.9)), sign=("SRI MURUGAN JEWELLERY", (90, 30, 90), (255, 214, 90)), shop="vessels")
    building(B, 4.0, 12.6, 3, plaster("painted_plaster_wall", (0.8, 1.1, 1.0)), sign=("MALLI POO STORES", (40, 120, 70), (255, 255, 240), "JASMINE · GARLANDS"), shop="sarees", balcony=True, ac=1, awning=((40, 120, 70), (255, 250, 235)))
    building(B, 12.6, 20.0, 2, plaster("beige_wall_001", (1.25, 1.15, 1.0)), sign=("ANNAPOORNA SWEETS", (211, 84, 0), (255, 243, 196)), shop="sweets", tank=True, awning=((211, 84, 0), (255, 241, 214)))
    building(B, 20.0, 29.0, 4, plaster("painted_plaster_wall", (1.2, 0.85, 0.95)), sign=("KAMATCHI TEXTILES", (180, 30, 100), (255, 255, 255)), shop="sarees", balcony=True, ac=2)
    building(B, 29.0, 38.0, 3, plaster("yellow_plaster", (1.0, 1.0, 0.95)), sign=("SOUTH MASI STREET", (120, 40, 40), (255, 230, 160)), shop="vessels")
    B.save("m_row")

# ---------------------------------------------------------------- the gopuram (temple tower), far behind
from PIL import Image, ImageDraw, ImageFilter
GP = [(214, 52, 60), (240, 180, 50), (46, 150, 110), (60, 110, 200), (232, 120, 40), (140, 70, 170), (250, 230, 200), (220, 90, 130)]

def tier_img(seed, w=1024, h=256):
    """one storey of the tower: a cornice line, pilasters and arched niches with painted figures"""
    rnd = random.Random(seed)
    base = rnd.choice([(196, 120, 80), (60, 120, 150), (170, 70, 70), (90, 130, 90)])
    im = Image.new("RGB", (w, h), base)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w, 22], fill=(196, 70, 50))           # top band
    d.rectangle([0, h - 30, w, h], fill=(120, 60, 40))       # cornice shadow band
    for i in range(0, w, 18):
        d.rectangle([i, h - 30, i + 9, h - 18], fill=(230, 180, 80))
    n = 9
    cw = w / n
    for k in range(n):
        x0 = k * cw
        # pilasters between niches
        d.rectangle([x0, 22, x0 + 10, h - 30], fill=(200, 150, 90))
        # arch niche
        nx0, nx1 = x0 + 20, x0 + cw - 10
        d.rectangle([nx0, 70, nx1, h - 40], fill=(80, 40, 50))
        d.ellipse([nx0, 40, nx1, 100], fill=(80, 40, 50))
        d.arc([nx0 - 6, 34, nx1 + 6, 106], 180, 360, fill=(240, 190, 70), width=6)
        # a painted figure: body, head, crown
        c1, c2 = rnd.choice(GP), rnd.choice(GP)
        mx = (nx0 + nx1) / 2
        d.rounded_rectangle([mx - 22, 120, mx + 22, h - 44], 10, fill=c1)
        d.rectangle([mx - 22, 160, mx + 22, 172], fill=c2)
        d.ellipse([mx - 15, 86, mx + 15, 120], fill=(70, 120, 190) if rnd.random() < 0.4 else (200, 140, 90))
        d.polygon([(mx - 14, 90), (mx, 58), (mx + 14, 90)], fill=(245, 200, 60))
        d.line([(mx - 22, 135), (mx - 40, 115)], fill=c1, width=8)
        d.line([(mx + 22, 135), (mx + 40, 115)], fill=c1, width=8)
    g = ph("painted_plaster_wall", size=w).crop((0, 0, w, h)).convert("L")
    im = Image.blend(im, Image.merge("RGB", [g] * 3), 0.08)
    from PIL import ImageEnhance as IE
    im = IE.Color(im).enhance(1.35)
    return im.filter(ImageFilter.UnsharpMask(1.2, 80))

def gopuram():
    B = Builder()
    stone = mat("gstone", ph("rock_wall_08"), ph("rock_wall_08", "nor_gl"), tint=(1.1, 1.0, 0.9), tile=3.0)
    ledge = mat("gledge", flat((214, 150, 90)), rough=0.8)
    gold = mat("ggold", flat((232, 180, 60)), rough=0.35, metal=0.7)
    # granite base with a big doorway
    W0, D0 = 22.0, 12.0
    B.box(stone, (0, 5.0, 0), (W0, 10.0, D0), "newt")
    B.quad(stone, (-W0 / 2, 0, D0 / 2), (W0 / 2 - 2.5, 0, 0), (0, 10, 0))
    B.quad(stone, (2.5, 0, D0 / 2), (W0 / 2 - 2.5, 0, 0), (0, 10, 0))
    B.quad(stone, (-2.5, 7.5, D0 / 2), (5.0, 0, 0), (0, 2.5, 0))
    B.quad(mat("gdoor", flat((40, 28, 24))), (-2.5, 0, D0 / 2 - 2.0), (5.0, 0, 0), (0, 7.5, 0))
    B.quad(stone, (-2.5, 0, D0 / 2), (0, 0, -2.0), (0, 7.5, 0))
    B.quad(stone, (2.5, 0, D0 / 2 - 2.0), (0, 0, 2.0), (0, 7.5, 0))
    y = 10.0
    W, D = W0, D0
    for t in range(9):
        H = 4.2 - t * 0.18
        Wt, Dt = W - 1.2, D - 0.8
        tm = mat(("tier", t), tier_img(t), rough=0.7, tile=1.0)
        # front + back painted; sides painted too (narrower stretch of the same art)
        B.quad(tm, (-Wt / 2, y, Dt / 2), (Wt, 0, 0), (0, H, 0), (0, 0), (1, 1))
        B.quad(tm, (Wt / 2, y, -Dt / 2), (-Wt, 0, 0), (0, H, 0), (0, 0), (1, 1))
        B.quad(tm, (Wt / 2, y, Dt / 2), (0, 0, -Dt), (0, H, 0), (0, 0), (0.5, 1))
        B.quad(tm, (-Wt / 2, y, -Dt / 2), (0, 0, Dt), (0, H, 0), (0, 0), (0.5, 1))
        # cornice ledge on top of each storey
        B.box(ledge, (0, y + H + 0.15, 0), (Wt + 0.7, 0.3, Dt + 0.7))
        y += H + 0.3
        W, D = Wt - 0.4, Dt - 0.3
    # barrel-vault crown (shala) and the gold kalasams
    R = D / 2 + 0.4
    crown = mat("gcrown", flat((220, 110, 60)), rough=0.6)
    seg = 10
    for i in range(seg):
        a0, a1 = math.pi * i / seg, math.pi * (i + 1) / seg
        p0 = (-W / 2 - 0.6, y + math.sin(a0) * R * 0.9, math.cos(a0) * R)
        B.quad(crown, p0, (W + 1.2, 0, 0), (0, (math.sin(a1) - math.sin(a0)) * R * 0.9, (math.cos(a1) - math.cos(a0)) * R))
    for side in (-1, 1):
        for i in range(seg):
            a0, a1 = math.pi * i / seg, math.pi * (i + 1) / seg
            x = side * (W / 2 + 0.6)
            B.tri(crown, (x, y, 0), (x, y + math.sin(a0) * R * 0.9, math.cos(a0) * R), (x, y + math.sin(a1) * R * 0.9, math.cos(a1) * R), (0, 0), (1, 0), (1, 1))
            B.tri(crown, (x, y, 0), (x, y + math.sin(a1) * R * 0.9, math.cos(a1) * R), (x, y + math.sin(a0) * R * 0.9, math.cos(a0) * R), (0, 0), (1, 1), (1, 0))
    top = y + R * 0.9
    n = 7
    for i in range(n):
        x = -W / 2 + W * (i + 0.5) / n
        B.cyl(gold, (x, top - 0.1, 0), (x, top + 0.8, 0), 0.28, 8)
        B.cyl(gold, (x, top + 0.8, 0), (x, top + 1.6, 0), 0.14, 8)
        B.cyl(gold, (x, top + 1.6, 0), (x, top + 2.0, 0), 0.05, 6)
    # little lions / horns at the crown ends
    for side in (-1, 1):
        B.box(gold, (side * (W / 2 + 0.6), top - 0.6, 0), (0.6, 1.4, 0.6))
    B.save("gopuram")


# ================================================================ 8 Dec v2: traditional Madurai street (looking DOWN the street)
# The street runs along +x. Left row: fronts at z=0 facing +z. Right row: built the same way, placed rotated PI at z=STW.
STW = 10.5
WOODM = lambda: mat("wood5", ph("brown_planks_03"), ph("brown_planks_03", "nor_gl"), tint=(1.05, 0.85, 0.7), tile=1.2, rough=0.7)
OLDWOOD = lambda: mat("oldwood5", ph("wood_planks_grey"), ph("wood_planks_grey", "nor_gl"), tint=(1.0, 0.92, 0.85), tile=1.2, rough=0.85)
TILES = lambda: mat("tiles5", ph("roof_tiles_14"), ph("roof_tiles_14", "nor_gl"), tint=(1.15, 0.85, 0.7), tile=2.0, rough=0.8)
OLDTILES = lambda: mat("oldtiles5", ph("roof_tiles_14"), ph("roof_tiles_14", "nor_gl"), tint=(0.85, 0.7, 0.62), tile=2.0, rough=0.9)

def door_img(old):
    im = Image.new("RGB", (256, 512), (120, 70, 40) if not old else (110, 90, 75))
    d = ImageDraw.Draw(im)
    for x0 in (0, 128):
        for r in range(3):
            y0 = 30 + r * 160
            d.rectangle([x0 + 18, y0, x0 + 110, y0 + 130], outline=(80, 45, 25) if not old else (85, 70, 60), width=8)
            d.rectangle([x0 + 34, y0 + 16, x0 + 94, y0 + 114], fill=(140, 85, 50) if not old else (125, 105, 90))
        for r in range(6):
            d.ellipse([x0 + 8, 40 + r * 80, x0 + 18, 50 + r * 80], fill=(200, 160, 70))
    d.line([(128, 0), (128, 512)], fill=(60, 35, 20), width=6)
    g = ph("wood_planks_grey", size=512).crop((0, 0, 256, 512)).convert("L")
    im = Image.blend(im, Image.merge("RGB", [g] * 3), 0.25 if old else 0.12)
    return im

def trad(B, x0, x1, wall, old=False, sign=None, goods=None, pillar_c=None, upper=True, doors=True, roofc=None):
    """old Madurai shop-house: raised thinnai, carved wooden pillars, sloping clay-tile verandah roof,
    an upper floor with small windows and its own tiled roof"""
    w = x1 - x0; cx = (x0 + x1) / 2
    D = 9.0
    GH = 3.6                 # ground floor wall height
    VZ = 2.4                 # verandah depth
    pl = 0.55                # thinnai height
    tl = OLDTILES() if old else (roofc or TILES())
    wd = OLDWOOD() if old else WOODM()
    stone = mat("thin5", ph("concrete_wall_006"), ph("concrete_wall_006", "nor_gl"), tint=(1.05, 0.98, 0.9), tile=1.5)
    red = mat("redox", flat((150, 45, 35)) if not old else flat((125, 70, 60)), rough=0.8)
    # body
    B.box(wall, (cx, GH / 2, -D / 2), (w, GH, D), "newt")
    # thinnai platform (red oxide top, stone sides) and steps in the middle
    B.box(stone, (cx, pl / 2, VZ / 2), (w, pl, VZ), "sewt" if False else "sew")
    B.quad(red, (x0, pl, VZ), (w, 0, 0), (0, 0, -VZ))
    for i in range(3):
        B.box(stone, (cx, pl * (2 - i) / 3 / 2, VZ + 0.25 + i * 0.3), (2.0, pl * (3 - i) / 3, 0.3))
    # front wall with a wide doorway
    dw = min(3.2, w - 2.4)
    B.quad(wall, (x0, pl, 0), (cx - dw / 2 - x0, 0, 0), (0, GH - pl, 0))
    B.quad(wall, (cx + dw / 2, pl, 0), (x1 - cx - dw / 2, 0, 0), (0, GH - pl, 0))
    B.quad(wall, (cx - dw / 2, pl + 2.6, 0), (dw, 0, 0), (0, GH - pl - 2.6, 0))
    if doors:
        dm = mat(("door", old), door_img(old), rough=0.7, tile=1.0)
        B.quad(dm, (cx - dw / 2, pl, -0.12), (dw, 0, 0), (0, 2.6, 0), (0, 0), (1, 1))
    elif goods:
        gi = mat(("goods", goods), goods_img(goods), emit=(0.55, 0.5, 0.42), tile=1.0)
        B.quad(gi, (cx - dw / 2, pl, -2.5), (dw, 0, 0), (0, 2.6, 0), (0, 0), (1, 1))
        B.quad(DARK(), (cx - dw / 2, pl, 0), (0, 0, -2.5), (0, 2.6, 0))
        B.quad(DARK(), (cx + dw / 2, pl, -2.5), (0, 0, 2.5), (0, 2.6, 0))
    B.box(wd, (cx, pl + 2.65, 0.02), (dw + 0.3, 0.12, 0.12))
    # two small barred windows either side
    for wx in (x0 + (cx - dw / 2 - x0) / 2, cx + dw / 2 + (x1 - cx - dw / 2) / 2):
        if abs(wx - cx) < dw / 2 + 0.6:
            continue
        B.quad(GLASS(), (wx - 0.45, pl + 0.9, -0.1), (0.9, 0, 0), (0, 1.1, 0), (0, 0), (1, 1))
        B.box(wd, (wx, pl + 0.85, 0.02), (1.1, 0.1, 0.12)); B.box(wd, (wx, pl + 2.05, 0.02), (1.1, 0.1, 0.12))
        for k in range(5):
            B.box(METAL(), (wx - 0.36 + k * 0.18, pl + 1.45, 0.0), (0.03, 1.1, 0.03), "sewt")
    # carved wooden pillars on the thinnai edge (base, shaft, bracket)
    n = max(2, int(w // 2.6) + 1)
    for i in range(n):
        px = x0 + 0.35 + (w - 0.7) * i / (n - 1)
        B.box(stone, (px, pl + 0.12, VZ - 0.3), (0.42, 0.24, 0.42))
        B.cyl(pillar_c or wd, (px, pl + 0.24, VZ - 0.3), (px, 3.05, VZ - 0.3), 0.13, 10)
        for yy in (1.0, 2.2):
            B.cyl(mat("brass", flat((200, 160, 70)), metal=0.7, rough=0.3), (px, pl + yy, VZ - 0.3), (px, pl + yy + 0.08, VZ - 0.3), 0.16, 10)
        B.box(wd, (px, 3.05, VZ - 0.3), (0.7, 0.18, 0.28))
    B.box(wd, (cx, 3.2, VZ - 0.3), (w, 0.2, 0.25))          # beam on the pillars
    if sign:
        sm = mat(("sign", sign[0]), sign_img(*sign), rough=0.6, tile=1.0)
        B.quad(sm, (x0 + 0.4, 2.85, VZ - 0.14), (w - 0.8, 0, 0), (0, 0.5, 0), (0, 0), (1, 1))
    # verandah tile roof: from the wall (y 4.2) down to the front edge (y 3.25), a little overhang
    B.quad(tl, (x0 - 0.15, 3.3, VZ + 0.35), (w + 0.3, 0, 0), (0, 1.0, -VZ - 0.35))
    B.quad(tl, (x1 + 0.15, 3.3, VZ + 0.35), (-w - 0.3, 0, 0), (0, 1.0, -VZ - 0.35))   # underside too
    B.box(wd, (cx, 3.27, VZ + 0.35), (w + 0.3, 0.08, 0.1))  # fascia
    # verandah ceiling planks
    B.quad(wd, (x0, 3.29, 0), (w, 0, 0), (0, 0, VZ - 0.2))
    if upper:
        UH = 3.0
        y0 = GH
        B.box(wall, (cx, y0 + UH / 2, -D / 2 - 0.4), (w, UH, D - 0.8), "newt")
        B.quad(wall, (x0, y0, -0.4), (w, 0, 0), (0, UH, 0))
        nw = max(1, int(w // 2.4))
        for i in range(nw):
            wx = x0 + w * (i + 0.5) / nw
            B.quad(DARK(), (wx - 0.4, y0 + 0.9, -0.38), (0.8, 0, 0), (0, 1.2, 0))
            B.box(wd, (wx - 0.42, y0 + 1.5, -0.33), (0.1, 1.3, 0.1)); B.box(wd, (wx + 0.42, y0 + 1.5, -0.33), (0.1, 1.3, 0.1))
            B.box(wd, (wx, y0 + 0.88, -0.33), (0.95, 0.1, 0.12)); B.box(wd, (wx, y0 + 2.12, -0.33), (0.95, 0.1, 0.12))
            for k in range(4):
                B.box(mat("green5", flat((40, 110, 90)) if not old else flat((90, 100, 95)), rough=0.6), (wx - 0.3 + k * 0.2, y0 + 1.5, -0.3), (0.04, 1.15, 0.04), "sewt")
        # pitched tile roof over the upper floor (ridge along x)
        rz0, rz1 = 0.2, -D + 0.4
        mid = (rz0 + rz1) / 2
        top = y0 + UH + 1.8
        B.quad(tl, (x0 - 0.3, y0 + UH - 0.1, rz0), (w + 0.6, 0, 0), (0, top - (y0 + UH - 0.1), mid - rz0))
        B.quad(tl, (x1 + 0.3, y0 + UH - 0.1, rz1), (-w - 0.6, 0, 0), (0, top - (y0 + UH - 0.1), mid - rz1))
        B.tri(wall, (x0, y0 + UH, rz0), (x0, y0 + UH, rz1), (x0, top, mid), (0, 0), (1, 0), (0.5, 0.5))
        B.tri(wall, (x1, y0 + UH, rz1), (x1, y0 + UH, rz0), (x1, top, mid), (0, 0), (1, 0), (0.5, 0.5))
        B.box(mat("ridge5", flat((150, 70, 50)) if not old else flat((120, 85, 70)), rough=0.7), (cx, top, mid), (w + 0.6, 0.18, 0.3))
    else:
        B.box(wall, (cx, GH + 0.4, -0.2), (w, 0.8, 0.4))

def m_v2():
    # our shop: old, faded
    B = Builder()
    trad(B, -4.5, 4.5, plaster("clay_plaster", (0.95, 0.85, 0.75)), old=True)
    B.save("t_old")
    B = Builder()
    trad(B, -4.5, 4.5, plaster("painted_plaster_wall", (1.3, 1.15, 0.9)), pillar_c=mat("redpil", flat((170, 40, 40)), rough=0.5), doors=False, goods="sweets")
    B.save("t_new")
    # left row: traditional + a few concrete, colourful
    B = Builder()
    trad(B, 4.5, 12.5, plaster("painted_plaster_wall", (0.75, 1.05, 1.15)), sign=("MALLI POO STORES", (40, 120, 70), (255, 255, 240)), doors=False, goods="sarees")
    trad(B, 12.5, 19.5, plaster("yellow_plaster", (1.2, 1.1, 0.85)), sign=("KONAR MESS", (150, 30, 30), (255, 240, 200)), doors=False, goods="sweets")
    building(B, 19.5, 28.0, 3, plaster("painted_plaster_wall", (1.25, 0.85, 0.9)), sign=("MEENAKSHI SILKS", (128, 20, 60), (255, 220, 120)), shop="sarees", balcony=True, awning=((150, 30, 70), (255, 236, 200)), ac=1)
    trad(B, 28.0, 36.0, plaster("blue_plaster_weathered", (1.0, 1.05, 1.05)), sign=("JIGARTHANDA", (30, 90, 160), (255, 243, 196)), doors=False, goods="kaapi")
    building(B, 36.0, 44.0, 2, plaster("yellow_plaster", (1.15, 1.05, 0.85)), sign=("ANNAPOORNA SWEETS", (211, 84, 0), (255, 243, 196)), shop="sweets", awning=((211, 84, 0), (255, 241, 214)), tank=True)
    for i, x in enumerate(range(44, 120, 8)):
        wall = plaster(["painted_plaster_wall", "yellow_plaster", "clay_plaster", "beige_wall_001"][i % 4], [(1.2, 0.9, 0.7), (1.1, 1.05, 0.9), (1.0, 0.95, 0.9), (0.9, 1.05, 1.1)][i % 4])
        trad(B, x, x + 8, wall, doors=False, goods=["sarees", "vessels", "sweets", "kaapi"][i % 4], upper=i % 3 != 2)
    trad(B, -12.5, -4.5, plaster("yellow_plaster", (1.15, 1.0, 0.8)), doors=False, goods="vessels")
    trad(B, -20.5, -12.5, plaster("painted_plaster_wall", (1.2, 0.95, 0.95)), doors=False, goods="sarees")
    B.save("t_left")
    # right row (placed rotated PI at z=STW, so its x runs backwards: x here = -world x)
    B = Builder()
    names = [("SRI RAM BANGLES", (170, 40, 110)), ("MADURAI KAAPI", (90, 50, 30)), ("SUNGUDI SAREES", (160, 30, 40)), ("POTHYS", (200, 130, 20)), ("TEMPLE FLOWERS", (40, 120, 70))]
    k = 0
    for x in range(-120, 20, 8):
        wall = plaster(["clay_plaster", "painted_plaster_wall", "yellow_plaster", "blue_plaster_weathered"][k % 4], [(1.1, 0.95, 0.85), (1.15, 1.0, 0.85), (1.15, 1.08, 0.9), (0.95, 1.05, 1.05)][k % 4])
        if k % 3 == 1:
            building(B, x, x + 8, 3, wall, sign=(names[k % 5][0], names[k % 5][1], (255, 245, 220)), shop=["sarees", "vessels", "sweets"][k % 3], balcony=True, ac=1)
        else:
            trad(B, x, x + 8, wall, sign=(names[k % 5][0], names[k % 5][1], (255, 245, 220)), doors=False, goods=["sarees", "vessels", "sweets", "kaapi"][k % 4])
        k += 1
    B.save("t_right")
    # the narrow street
    B = Builder()
    asph = mat("asph5", ph("asphalt_02"), ph("asphalt_02", "nor_gl"), tint=(1.0, 0.97, 0.94), tile=5.0, rough=0.95)
    pave = mat("pave5", ph("brick_pavement_02"), ph("brick_pavement_02", "nor_gl"), tint=(1.3, 1.12, 0.98), tile=2.5)
    X0, X1 = -40, 220
    B.quad(asph, (X0, 0, STW - 3.0), (X1 - X0, 0, 0), (0, 0, -(STW - 6.2)))
    B.box(pave, (70, 0.09, 1.6), (X1 - X0, 0.18, 3.2), "st")
    B.box(pave, (70, 0.09, STW - 1.5), (X1 - X0, 0.18, 3.0), "st")
    B.quad(pave, (X0, 0.0, 60), (X1 - X0, 0, 0), (0, 0, -60 + STW))
    B.save("t_road")
    # festival bunting across the street
    B = Builder()
    cols = [(230, 60, 60), (250, 200, 50), (40, 150, 90), (50, 110, 210), (240, 120, 30), (200, 60, 150)]
    for j, x in enumerate(range(2, 90, 9)):
        a = np.array([x, 4.6, 0.3]); b = np.array([x + 2.5, 4.6, STW - 0.3])
        B.cyl(WIRE(), a, b, 0.01, 4)
        for i in range(14):
            t = (i + 0.5) / 14
            p = a + (b - a) * t - np.array([0, math.sin(t * math.pi) * 0.6, 0])
            fm = mat(("flag", (i + j) % 6), flat(cols[(i + j) % 6]), rough=0.8)
            B.tri(fm, p + [0, 0, -0.18], p + [0, 0, 0.18], p + [0, -0.45, 0], (0, 0), (1, 0), (0.5, 1))
            B.tri(fm, p + [0, 0, 0.18], p + [0, 0, -0.18], p + [0, -0.45, 0], (0, 0), (1, 0), (0.5, 1))
    B.save("t_bunting")

# ================================================================ 8 Dec v3: our shop must READ as a shop
def faded_sign(w=1024, h=180):
    """an old shop board: sun-faded paint, peeling letters of the old name (no new name yet)"""
    im = Image.new("RGB", (w, h), (176, 150, 112))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w - 1, h - 1], outline=(120, 92, 62), width=12)
    f = font(96)
    d.text((w / 2, h * 0.47), "SRI LAKSHMI STORES", font=f, fill=(150, 70, 52), anchor="mm")
    rnd = random.Random(3)
    for i in range(140):                       # peeled patches over the letters
        x, y = rnd.randint(0, w), rnd.randint(0, h)
        r = rnd.randint(6, 26)
        d.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.6], fill=(186, 162, 126))
    g = ph("wood_planks_grey", size=w).crop((0, 0, w, h)).convert("L")
    im = Image.blend(im, Image.merge("RGB", [g] * 3), 0.3)
    return im

def trad_shop(B, x0, x1, wall, old=True):
    """old Madurai shop: thinnai + pillars + tile roof (like trad), but the whole front is a SHOP OPENING:
    removable wooden plank shutters (half of them off and leaning on the wall), empty shelves inside,
    an old wooden counter at the front, a faded signboard"""
    w = x1 - x0; cx = (x0 + x1) / 2
    D, GH, VZ, pl = 9.0, 3.6, 2.4, 0.55
    tl = OLDTILES() if old else TILES()
    wd = OLDWOOD() if old else WOODM()
    stone = mat("thin5", ph("concrete_wall_006"), ph("concrete_wall_006", "nor_gl"), tint=(1.05, 0.98, 0.9), tile=1.5)
    red = mat("redox", flat((125, 70, 60)), rough=0.8)
    B.box(wall, (cx, GH / 2, -D / 2), (w, GH, D), "newt")
    B.box(stone, (cx, pl / 2, VZ / 2), (w, pl, VZ), "sew")
    B.quad(red, (x0, pl, VZ), (w, 0, 0), (0, 0, -VZ))
    for i in range(3):
        B.box(stone, (cx, pl * (2 - i) / 3 / 2, VZ + 0.25 + i * 0.3), (2.4, pl * (3 - i) / 3, 0.3))
    # the shop opening: almost the full width, 2.9 high
    ow, oh = w - 1.0, 2.9
    B.quad(wall, (x0, pl, 0), (0.5, 0, 0), (0, GH - pl, 0))
    B.quad(wall, (x1 - 0.5, pl, 0), (0.5, 0, 0), (0, GH - pl, 0))
    B.quad(wall, (x0 + 0.5, pl + oh, 0), (ow, 0, 0), (0, GH - pl - oh, 0))
    # inside: dusty room, back wall with 3 rows of EMPTY wooden shelves, side walls
    inner = mat("inner5", ph("concrete_wall_006"), ph("concrete_wall_006", "nor_gl"), tint=(0.85, 0.75, 0.62), tile=2.0)
    B.quad(inner, (x0 + 0.5, pl, -3.6), (ow, 0, 0), (0, oh, 0))
    B.quad(inner, (x0 + 0.5, pl, 0), (0, 0, -3.6), (0, oh, 0))
    B.quad(inner, (x1 - 0.5, pl, -3.6), (0, 0, 3.6), (0, oh, 0))
    B.quad(mat("ceil5", flat((150, 130, 110))), (x0 + 0.5, pl + oh, -3.6), (ow, 0, 0), (0, 0, 3.6))
    B.quad(mat("ifloor", ph("concrete_pavement"), tint=(0.75, 0.68, 0.6), tile=2.0), (x0 + 0.5, pl + 0.005, 0), (ow, 0, 0), (0, 0, -3.6))
    for r in range(4):
        y = pl + 0.5 + r * 0.62
        B.box(wd, (cx, y, -3.35), (ow - 0.3, 0.06, 0.5))
    for k in range(5):
        B.box(wd, (x0 + 0.65 + (ow - 0.3) * k / 4, pl + 1.4, -3.35), (0.07, 2.4, 0.5))
    # an old counter across the front (wood, a glass top gone dull)
    B.box(wd, (cx - ow * 0.12, pl + 0.5, -0.8), (ow * 0.6, 1.0, 0.6))
    B.box(mat("dullglass", flat((150, 150, 140)), rough=0.5), (cx - ow * 0.12, pl + 1.02, -0.8), (ow * 0.62, 0.04, 0.64))
    # plank shutters: the left part still closed (vertical boards in the opening), the rest leaning on the wall
    pw = 0.42
    npl = int(ow * 0.4 / pw)
    for i in range(npl):
        px = x0 + 0.5 + pw / 2 + i * pw
        B.box(wd, (px, pl + oh / 2, 0.05), (pw - 0.03, oh - 0.05, 0.06))
        B.box(METAL(), (px, pl + oh * 0.5, 0.09), (0.06, 0.08, 0.02))
    for i in range(4):   # leaning boards at the right side of the verandah
        px = x1 - 0.9 + i * 0.12
        B.quad(wd, (px, pl, 0.45), (0.38, 0, 0), (0.0, oh - 0.1, -0.35))
    B.box(METAL(), (cx, pl + oh + 0.03, 0.05), (ow, 0.06, 0.12))   # the rail the planks slot into
    # faded signboard above the opening, under the verandah roof
    sm = mat("fsign", faded_sign(), rough=0.8, tile=1.0)
    B.quad(sm, (x0 + 0.4, 2.75 + 0.0, VZ - 0.14), (w - 0.8, 0, 0), (0, 0.55, 0), (0, 0), (1, 1))
    # pillars, beam, verandah roof (same as trad)
    n = max(2, int(w // 2.6) + 1)
    for i in range(n):
        px = x0 + 0.35 + (w - 0.7) * i / (n - 1)
        B.box(stone, (px, pl + 0.12, VZ - 0.3), (0.42, 0.24, 0.42))
        B.cyl(wd, (px, pl + 0.24, VZ - 0.3), (px, 3.05, VZ - 0.3), 0.13, 10)
        for yy in (1.0, 2.2):
            B.cyl(mat("brass_old", flat((150, 125, 70)), metal=0.5, rough=0.5), (px, pl + yy, VZ - 0.3), (px, pl + yy + 0.08, VZ - 0.3), 0.16, 10)
        B.box(wd, (px, 3.05, VZ - 0.3), (0.7, 0.18, 0.28))
    B.box(wd, (cx, 3.2, VZ - 0.3), (w, 0.2, 0.25))
    B.quad(tl, (x0 - 0.15, 3.3, VZ + 0.35), (w + 0.3, 0, 0), (0, 1.0, -VZ - 0.35))
    B.quad(tl, (x1 + 0.15, 3.3, VZ + 0.35), (-w - 0.3, 0, 0), (0, 1.0, -VZ - 0.35))
    B.box(wd, (cx, 3.27, VZ + 0.35), (w + 0.3, 0.08, 0.1))
    B.quad(wd, (x0, 3.29, 0), (w, 0, 0), (0, 0, VZ - 0.2))
    # upper floor + pitched roof
    UH, y0 = 3.0, GH
    B.box(wall, (cx, y0 + UH / 2, -D / 2 - 0.4), (w, UH, D - 0.8), "newt")
    B.quad(wall, (x0, y0, -0.4), (w, 0, 0), (0, UH, 0))
    for i in range(2):
        wx = x0 + w * (i + 0.5) / 2
        B.quad(DARK(), (wx - 0.4, y0 + 0.9, -0.38), (0.8, 0, 0), (0, 1.2, 0))
        for k in range(4):
            B.box(mat("green5o", flat((90, 100, 95)), rough=0.6), (wx - 0.3 + k * 0.2, y0 + 1.5, -0.3), (0.04, 1.15, 0.04), "sewt")
        B.box(wd, (wx, y0 + 0.88, -0.33), (0.95, 0.1, 0.12)); B.box(wd, (wx, y0 + 2.12, -0.33), (0.95, 0.1, 0.12))
    rz0, rz1 = 0.2, -D + 0.4; mid = (rz0 + rz1) / 2; top = y0 + UH + 1.8
    B.quad(tl, (x0 - 0.3, y0 + UH - 0.1, rz0), (w + 0.6, 0, 0), (0, top - (y0 + UH - 0.1), mid - rz0))
    B.quad(tl, (x1 + 0.3, y0 + UH - 0.1, rz1), (-w - 0.6, 0, 0), (0, top - (y0 + UH - 0.1), mid - rz1))
    B.tri(wall, (x0, y0 + UH, rz0), (x0, y0 + UH, rz1), (x0, top, mid), (0, 0), (1, 0), (0.5, 0.5))
    B.tri(wall, (x1, y0 + UH, rz1), (x1, y0 + UH, rz0), (x1, top, mid), (0, 0), (1, 0), (0.5, 0.5))
    B.box(mat("ridge5o", flat((120, 85, 70)), rough=0.7), (cx, top, mid), (w + 0.6, 0.18, 0.3))

def m_v3():
    B = Builder()
    trad_shop(B, -3.5, 3.5, plaster("clay_plaster", (0.95, 0.85, 0.75)))
    B.save("s_old")
    # a wider street with a little open space in front of our shop (so the camera can face it)
    global STW
    STW = 17.0
    B = Builder()
    asph = mat("asph5", ph("asphalt_02"), ph("asphalt_02", "nor_gl"), tint=(1.0, 0.97, 0.94), tile=5.0, rough=0.95)
    pave = mat("pave5", ph("brick_pavement_02"), ph("brick_pavement_02", "nor_gl"), tint=(1.3, 1.12, 0.98), tile=2.5)
    X0, X1 = -60, 220
    B.quad(asph, (X0, 0, STW - 3.0), (X1 - X0, 0, 0), (0, 0, -(STW - 6.2)))
    B.box(pave, (80, 0.09, 1.6), (X1 - X0, 0.18, 3.2), "st")
    B.box(pave, (80, 0.09, STW - 1.5), (X1 - X0, 0.18, 3.0), "st")
    B.quad(pave, (X0, 0.0, 80), (X1 - X0, 0, 0), (0, 0, -80 + STW))
    B.save("s_road")
    B = Builder()
    cols = [(230, 60, 60), (250, 200, 50), (40, 150, 90), (50, 110, 210), (240, 120, 30), (200, 60, 150)]
    for j, x in enumerate(range(6, 90, 9)):
        a = np.array([x, 5.0, 0.3]); b = np.array([x + 2.5, 5.0, STW - 0.3])
        B.cyl(WIRE(), a, b, 0.01, 4)
        for i in range(20):
            t = (i + 0.5) / 20
            pp = a + (b - a) * t - np.array([0, math.sin(t * math.pi) * 0.8, 0])
            fm = mat(("flag", (i + j) % 6), flat(cols[(i + j) % 6]), rough=0.8)
            B.tri(fm, pp + [0, 0, -0.18], pp + [0, 0, 0.18], pp + [0, -0.45, 0], (0, 0), (1, 0), (0.5, 1))
            B.tri(fm, pp + [0, 0, 0.18], pp + [0, 0, -0.18], pp + [0, -0.45, 0], (0, 0), (1, 0), (0.5, 1))
    B.save("s_bunting")
    # left row neighbours sized around a 7 m shop
    B = Builder()
    trad(B, 3.5, 11.0, plaster("painted_plaster_wall", (0.7, 1.0, 1.35)), sign=("MALLI POO STORES", (40, 120, 70), (255, 255, 240)), doors=False, goods="sarees")
    trad(B, -11.0, -3.5, plaster("painted_plaster_wall", (0.8, 1.25, 1.0)), sign=("KONAR MESS", (150, 30, 30), (255, 240, 200)), doors=False, goods="sweets")
    building(B, -19.5, -11.0, 3, plaster("painted_plaster_wall", (1.25, 0.85, 0.9)), sign=("MEENAKSHI SILKS", (128, 20, 60), (255, 220, 120)), shop="sarees", balcony=True, awning=((150, 30, 70), (255, 236, 200)), ac=1)
    trad(B, 11.0, 19.0, plaster("blue_plaster_weathered", (1.0, 1.05, 1.05)), sign=("JIGARTHANDA", (30, 90, 160), (255, 243, 196)), doors=False, goods="kaapi")
    building(B, 19.0, 27.0, 2, plaster("yellow_plaster", (1.15, 1.05, 0.85)), sign=("ANNAPOORNA SWEETS", (211, 84, 0), (255, 243, 196)), shop="sweets", awning=((211, 84, 0), (255, 241, 214)), tank=True)
    for i, x in enumerate(range(27, 120, 8)):
        wall = plaster(["painted_plaster_wall", "yellow_plaster", "clay_plaster", "beige_wall_001"][i % 4], [(1.2, 0.9, 0.7), (1.1, 1.05, 0.9), (1.0, 0.95, 0.9), (0.9, 1.05, 1.1)][i % 4])
        trad(B, x, x + 8, wall, doors=False, goods=["sarees", "vessels", "sweets", "kaapi"][i % 4], upper=i % 3 != 2)
    for i, x in enumerate(range(-51, -19, 8)):
        trad(B, x, x + 8, plaster(["clay_plaster", "yellow_plaster"][i % 2], (1.1, 1.0, 0.85)), doors=False, goods=["vessels", "sarees"][i % 2])
    B.save("s_left")

# ================================================================ 9 Dec: gopuram v2 - real 3D detail, same textures as the houses
def gopuram2():
    B = Builder()
    rnd = random.Random(5)
    stone = mat("g2stone", ph("rock_wall_08"), ph("rock_wall_08", "nor_gl"), tint=(1.05, 0.98, 0.88), tile=3.0)
    P = lambda name, tint, key: mat(("g2p", key), ph(name), ph(name, "nor_gl"), tint=tint, tile=2.0, rough=0.8)
    body_c = [(1.3, 1.0, 0.65), (1.3, 0.85, 0.55), (1.35, 1.1, 0.7)]
    bay_c = [((0.35, 0.65, 1.45), "blue"), ((1.45, 0.38, 0.3), "red"), ((1.45, 1.1, 0.25), "yel"), ((0.35, 1.1, 0.55), "grn"), ((1.35, 0.45, 0.9), "pink")]
    ledge = P("painted_plaster_wall", (1.35, 1.2, 0.95), "ledge")
    VIV = {k: mat(("viv", k), flat(c), ph("painted_plaster_wall", "nor_gl"), rough=0.6, tile=2.0) for k, c in
           {"blue": (40, 110, 220), "red": (215, 45, 45), "yel": (245, 190, 30), "grn": (30, 160, 90), "pink": (220, 70, 150)}.items()}
    dark = mat("g2dark", flat((60, 35, 40)), rough=0.9)
    gold = mat("g2gold", flat((236, 186, 70)), rough=0.3, metal=0.75)
    skin = [mat(("g2skin", i), flat(c), rough=0.7) for i, c in enumerate([(70, 120, 200), (210, 150, 100), (90, 160, 120), (200, 110, 140)])]
    cloth = [mat(("g2cl", i), flat(c), rough=0.7) for i, c in enumerate([(220, 50, 60), (250, 200, 60), (60, 140, 220), (240, 130, 40), (150, 70, 180), (40, 150, 100)])]

    def statue(x, y, z, h, face):
        """little god figure: legs, body, arms, head, crown. face = +1 (front, +z) or -1 (back)"""
        c, k = rnd.choice(cloth), rnd.choice(skin)
        B.box(c, (x, y + h * 0.22, z), (h * 0.3, h * 0.44, h * 0.22))
        B.box(k, (x, y + h * 0.6, z), (h * 0.34, h * 0.34, h * 0.22))
        B.box(c, (x, y + h * 0.52, z + face * 0.02), (h * 0.4, h * 0.12, h * 0.24))
        B.box(k, (x - h * 0.26, y + h * 0.66, z), (h * 0.1, h * 0.36, h * 0.1))
        B.box(k, (x + h * 0.26, y + h * 0.66, z), (h * 0.1, h * 0.36, h * 0.1))
        B.box(k, (x, y + h * 0.86, z), (h * 0.2, h * 0.2, h * 0.2))
        B.cyl(gold, (x, y + h * 0.95, z), (x, y + h * 1.12, z), h * 0.08, 6)

    def face_detail(xa, xb, y, H, z, face, tier):
        """a row of bays along one face: projecting pavilions with a niche + statue, pilasters between"""
        w = xb - xa
        n = max(3, int(w / 2.0))
        bw = w / n
        for i in range(n):
            bx = xa + bw * (i + 0.5)
            col, key = bay_c[(i + tier) % len(bay_c)]
            bm = VIV[key]
            proj = 0.35 if i % 2 == 0 else 0.18
            zz = z + face * proj / 2
            # bay block
            B.box(bm, (bx, y + H * 0.48, zz), (bw * 0.82, H * 0.9, proj))
            # dark niche on the bay front, statue standing in it
            nz = z + face * (proj + 0.005)
            nw, nh = bw * 0.42, H * 0.52
            if face > 0:
                B.quad(dark, (bx - nw / 2, y + H * 0.14, nz), (nw, 0, 0), (0, nh, 0))
            else:
                B.quad(dark, (bx + nw / 2, y + H * 0.14, nz), (-nw, 0, 0), (0, nh, 0))
            statue(bx, y + H * 0.15, nz + face * 0.12, nh * 0.92, face)
            # little arched hood (kudu) above the niche
            B.box(ledge, (bx, y + H * 0.7, nz + face * 0.1), (nw * 1.3, 0.14, 0.3))
            B.cyl(bm, (bx - nw * 0.55, y + H * 0.78, nz + face * 0.1), (bx + nw * 0.55, y + H * 0.78, nz + face * 0.1), H * 0.07, 8)
            B.cyl(gold, (bx, y + H * 0.86, nz + face * 0.1), (bx, y + H * 0.94, nz + face * 0.1), 0.06, 6)
            # pilasters at the bay sides
            for sx in (-1, 1):
                B.box(ledge, (bx + sx * bw * 0.43, y + H * 0.45, z + face * 0.05), (0.12, H * 0.85, 0.1))

    def side_detail(za, zb, y, H, x, side, tier):
        d = zb - za
        n = max(2, int(d / 2.0))
        bd = d / n
        for i in range(n):
            bz = za + bd * (i + 0.5)
            col, key = bay_c[(i + tier + 2) % len(bay_c)]
            bm = VIV[key]
            B.box(bm, (x + side * 0.12, y + H * 0.48, bz), (0.24, H * 0.9, bd * 0.8))
            B.box(dark, (x + side * 0.25, y + H * 0.42, bz), (0.02, H * 0.5, bd * 0.38))

    # granite base with the big doorway
    W0, D0, HB = 22.0, 12.0, 10.0
    B.box(stone, (0, HB / 2, -D0 / 4 - 0.5), (W0, HB, D0 / 2 + 1.0))
    B.box(stone, (-W0 / 4 - 1.25, HB / 2, D0 / 4), (W0 / 2 - 2.5, HB, D0 / 2))
    B.box(stone, (W0 / 4 + 1.25, HB / 2, D0 / 4), (W0 / 2 - 2.5, HB, D0 / 2))
    B.box(stone, (0, 8.75, D0 / 4), (5.0, 2.5, D0 / 2))
    B.quad(mat("g2door", flat((34, 24, 20))), (-2.5, 0, -0.5), (5.0, 0, 0), (0, 7.5, 0))
    for sx in (-1, 1):                       # carved stone pillars and bands at the base
        for k in range(4):
            px = sx * (3.4 + k * 2.4)
            B.box(stone, (px, HB / 2, D0 / 2 + 0.15), (0.6, HB, 0.3))
    for yy in (2.0, 6.0, 9.6):
        B.box(stone, (0, yy, D0 / 2 + 0.2), (W0 + 0.4, 0.35, 0.4))
    y, W, D = HB, W0, D0
    for t in range(9):
        H = 4.0 - t * 0.17
        Wt, Dt = W - 1.4, D - 0.9
        bm = P("painted_plaster_wall", body_c[t % 3], ("body", t % 3))
        B.box(bm, (0, y + H / 2, 0), (Wt, H, Dt))
        face_detail(-Wt / 2 + 0.3, Wt / 2 - 0.3, y, H, Dt / 2, 1, t)
        face_detail(-Wt / 2 + 0.3, Wt / 2 - 0.3, y, H, -Dt / 2, -1, t)
        side_detail(-Dt / 2 + 0.3, Dt / 2 - 0.3, y, H, Wt / 2, 1, t)
        side_detail(-Dt / 2 + 0.3, Dt / 2 - 0.3, y, H, -Wt / 2, -1, t)
        # deep cornice: overhanging slab + a row of small brackets under it + a gold-tipped parapet row on top
        B.box(ledge, (0, y + H + 0.18, 0), (Wt + 1.1, 0.36, Dt + 1.1))
        for k in range(int(Wt / 0.9)):
            bx = -Wt / 2 + 0.45 + k * 0.9
            for zf in (1, -1):
                B.box(ledge, (bx, y + H - 0.08, zf * (Dt / 2 + 0.3)), (0.2, 0.2, 0.5))
        for k in range(int(Wt / 1.6)):
            bx = -Wt / 2 + 0.8 + k * 1.6
            for zf in (1, -1):
                B.box(VIV[bay_c[k % 5][1]], (bx, y + H + 0.55, zf * (Dt / 2 + 0.3)), (0.9, 0.38, 0.3))
                B.cyl(gold, (bx, y + H + 0.74, zf * (Dt / 2 + 0.3)), (bx, y + H + 0.95, zf * (Dt / 2 + 0.3)), 0.07, 6)
        y += H + 0.36
        W, D = Wt - 0.3, Dt - 0.2
    # barrel-vault crown (shala) with painted ends, big face masks at both ends, gold kalasams
    R = D / 2 + 0.5
    crown = P("painted_plaster_wall", (1.3, 0.75, 0.55), "crown")
    seg = 14
    for i in range(seg):
        a0, a1 = math.pi * i / seg, math.pi * (i + 1) / seg
        p0 = (-W / 2 - 0.8, y + math.sin(a0) * R, math.cos(a0) * R)
        B.quad(crown, p0, (W + 1.6, 0, 0), (0, (math.sin(a1) - math.sin(a0)) * R, (math.cos(a1) - math.cos(a0)) * R))
        # ribs
        if i % 2 == 0:
            for k in range(6):
                rx = -W / 2 + W * (k + 0.5) / 6
                B.box(ledge, (rx, y + math.sin(a0) * R + 0.05, math.cos(a0) * R), (0.18, 0.12, 0.18))
    for side in (-1, 1):
        x = side * (W / 2 + 0.8)
        for i in range(seg):
            a0, a1 = math.pi * i / seg, math.pi * (i + 1) / seg
            B.tri(crown, (x, y, 0), (x, y + math.sin(a0) * R, math.cos(a0) * R), (x, y + math.sin(a1) * R, math.cos(a1) * R), (0, 0), (1, 0), (1, 1))
            B.tri(crown, (x, y, 0), (x, y + math.sin(a1) * R, math.cos(a1) * R), (x, y + math.sin(a0) * R, math.cos(a0) * R), (0, 0), (1, 1), (1, 0))
        # kirtimukha-style mask: a big round gold-rimmed face on each end
        B.cyl(gold, (x, y + R * 0.45, 0), (x + side * 0.25, y + R * 0.45, 0), R * 0.55, 16)
        B.cyl(mat("g2mask", flat((60, 140, 110)), rough=0.6), (x + side * 0.25, y + R * 0.45, 0), (x + side * 0.32, y + R * 0.45, 0), R * 0.42, 16)
        B.box(gold, (x + side * 0.35, y + R * 0.55, -0.35), (0.1, 0.3, 0.3)); B.box(gold, (x + side * 0.35, y + R * 0.55, 0.35), (0.1, 0.3, 0.3))
        B.box(gold, (x + side * 0.4, y + R * 1.05, 0), (0.5, 0.9, 0.5))
    top = y + R
    n = 7
    for i in range(n):
        x = -W / 2 + W * (i + 0.5) / n
        B.cyl(gold, (x, top - 0.1, 0), (x, top + 0.35, 0), 0.32, 10)
        B.cyl(gold, (x, top + 0.35, 0), (x, top + 1.0, 0), 0.22, 10)
        B.cyl(gold, (x, top + 1.0, 0), (x, top + 1.25, 0), 0.32, 10)
        B.cyl(gold, (x, top + 1.25, 0), (x, top + 1.9, 0), 0.12, 8)
        B.cyl(gold, (x, top + 1.9, 0), (x, top + 2.3, 0), 0.04, 6)
    B.save("gopuram")

# ================================================================ 9 Dec: the 10 builds. s_step{k}.glb = our shop after k builds
def mbox_img(i):
    name, bg, fg = BOXART[i % len(BOXART)]
    im = Image.new("RGB", (256, 128), bg)
    d = ImageDraw.Draw(im)
    for k in range(0, 256, 32):
        d.polygon([(k, 128), (k + 16, 100), (k + 32, 128)], fill=fg)
    d.ellipse([10, 14, 70, 74], fill=fg)
    d.regular_polygon((40, 44, 22), 5, fill=bg)
    f = font(30)
    while d.textlength(name, font=f) > 170: f = font(f.size - 2)
    d.text((166, 40), name, font=f, fill=fg, anchor="mm")
    d.text((166, 74), "MERSAL · MADURAI", font=font(15), fill=fg, anchor="mm")
    d.rectangle([0, 0, 255, 127], outline=(255, 255, 255), width=3)
    return im.filter(ImageFilter.UnsharpMask(1, 60))

def mbox(B, c, s, i, face=1):
    m = mat(("mbox", i % len(BOXART)), mbox_img(i), rough=0.55, tile=1.0)
    x, y, z = c; sx, sy, sz = s
    B.quad(m, (x - sx / 2, y - sy / 2, z + sz / 2), (sx, 0, 0), (0, sy, 0), (0, 0), (1, 1))
    side = mat(("mside", i % len(BOXART)), flat(BOXART[i % len(BOXART)][1]), rough=0.6)
    B.box(side, c, (sx, sy, sz * 0.999), "newtb")

def kolam_img(n=1024):
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = n / 2
    cols = [(230, 40, 80), (250, 190, 30), (40, 140, 220), (40, 170, 90), (240, 110, 30), (150, 60, 190)]
    for k in range(8, 0, -1):
        r = c * k / 8.6
        pts = []
        petals = 8 + (k % 3) * 4
        for i in range(petals * 8):
            a = 2 * math.pi * i / (petals * 8)
            rr = r * (0.86 + 0.14 * math.cos(petals * a))
            pts.append((c + rr * math.cos(a), c + rr * math.sin(a)))
        d.polygon(pts, fill=cols[k % 6] + (255,), outline=(255, 255, 255, 255))
        d.line(pts + [pts[0]], fill=(255, 255, 255, 255), width=6)
    for i in range(24):                         # white dot ring
        a = 2 * math.pi * i / 24
        d.ellipse([c + c * 0.9 * math.cos(a) - 10, c + c * 0.9 * math.sin(a) - 10, c + c * 0.9 * math.cos(a) + 10, c + c * 0.9 * math.sin(a) + 10], fill=(255, 255, 255, 255))
    d.regular_polygon((c, c, c * 0.16), 8, fill=(255, 255, 255, 255))
    return im

def banana_tree(B, x, z, s=1.0, flip=1):
    trunk = mat("btrunk", flat((95, 125, 60)), ph("rock_wall_08", "nor_gl"), rough=0.8, tile=0.8)
    leafs = [mat("bleafA", flat((45, 140, 55)), rough=0.55), mat("bleafB", flat((80, 170, 60)), rough=0.55)]
    B.cyl(trunk, (x, 0.18, z), (x, 2.7 * s, z), 0.12 * s, 12)
    B.cyl(trunk, (x, 0.18, z), (x, 0.7 * s, z), 0.16 * s, 12)
    for i in range(10):
        a = 2 * math.pi * i / 10 + 0.2 * (i % 2)
        dirv = np.array([math.cos(a), 0, math.sin(a)])
        side = np.array([-math.sin(a), 0, math.cos(a)])
        base = np.array([x, (2.5 + 0.25 * (i % 3)) * s, z])
        mid = base + dirv * 0.9 * s + np.array([0, 0.45 * s, 0])
        tip = base + dirv * 1.9 * s - np.array([0, (0.2 + 0.25 * (i % 3)) * s, 0])
        m = leafs[i % 2]
        wb, wm = 0.12 * s, 0.38 * s
        for p0, p1, w0, w1 in ((base, mid, wb, wm), (mid, tip, wm, 0.06 * s)):
            q = [p0 - side * w0, p0 + side * w0, p1 + side * w1, p1 - side * w1]
            B.tri(m, q[0], q[1], q[2], (0, 0), (1, 0), (1, 1)); B.tri(m, q[0], q[2], q[3], (0, 0), (1, 1), (0, 1))
            B.tri(m, q[0], q[2], q[1], (0, 0), (1, 1), (1, 0)); B.tri(m, q[0], q[3], q[2], (0, 0), (0, 1), (1, 1))
        B.cyl(mat("midrib", flat((150, 180, 80)), rough=0.6), base, mid, 0.02 * s, 4)
        B.cyl(mat("midrib", flat((150, 180, 80)), rough=0.6), mid, tip, 0.015 * s, 4)
    yb = mat("bunch", flat((235, 205, 60)), rough=0.5)
    for j in range(6):
        B.cyl(yb, (x + 0.22 * flip * s, (1.75 + j * 0.09) * s, z - 0.12 + (j % 3) * 0.12), (x + 0.34 * flip * s, (1.82 + j * 0.09) * s, z - 0.12 + (j % 3) * 0.12), 0.05 * s, 6)

def shop_step(k, x0=-3.5, x1=3.5):
    """our shop after k builds (0..10). Everything new is detailed and sharp; old parts faded."""
    B = Builder()
    w = x1 - x0; cx = (x0 + x1) / 2
    D, GH, VZ, pl = 9.0, 3.6, 2.4, 0.55
    old_wall = plaster("clay_plaster", (0.95, 0.85, 0.75))
    new_wall = plaster("painted_plaster_wall", (1.5, 1.47, 1.4))     # 9 Dec: clean white, not yellow
    wall = new_wall if k >= 3 else old_wall
    tl = TILES() if k >= 2 else OLDTILES()
    wd = WOODM() if k >= 4 else OLDWOOD()
    stone = mat("thin5", ph("concrete_wall_006"), ph("concrete_wall_006", "nor_gl"), tint=(1.05, 0.98, 0.9), tile=1.5)
    red = mat("redoxN", flat((165, 42, 34)), rough=0.35) if k >= 1 else mat("redox", flat((125, 70, 60)), rough=0.8)
    gold = mat("sgold", flat((240, 190, 70)), rough=0.3, metal=0.75)
    B.box(wall, (cx, GH / 2, -D / 2), (w, GH, D), "newt")
    B.box(stone, (cx, pl / 2, VZ / 2), (w, pl, VZ), "sew")
    B.quad(red, (x0, pl, VZ), (w, 0, 0), (0, 0, -VZ))
    for i in range(3):
        B.box(stone, (cx, pl * (2 - i) / 3 / 2, VZ + 0.25 + i * 0.3), (2.4, pl * (3 - i) / 3, 0.3))
    ow, oh = w - 1.0, 2.9
    B.quad(wall, (x0, pl, 0), (0.5, 0, 0), (0, GH - pl, 0))
    B.quad(wall, (x1 - 0.5, pl, 0), (0.5, 0, 0), (0, GH - pl, 0))
    B.quad(wall, (x0 + 0.5, pl + oh, 0), (ow, 0, 0), (0, GH - pl - oh, 0))
    inner = mat("inner5N" if k >= 3 else "inner5", ph("concrete_wall_006"), ph("concrete_wall_006", "nor_gl"), tint=(1.3, 1.1, 0.85) if k >= 3 else (0.85, 0.75, 0.62), tile=2.0)
    B.quad(inner, (x0 + 0.5, pl, -3.6), (ow, 0, 0), (0, oh, 0))
    B.quad(inner, (x0 + 0.5, pl, 0), (0, 0, -3.6), (0, oh, 0))
    B.quad(inner, (x1 - 0.5, pl, -3.6), (0, 0, 3.6), (0, oh, 0))
    B.quad(mat("ceil5", flat((150, 130, 110))), (x0 + 0.5, pl + oh, -3.6), (ow, 0, 0), (0, 0, 3.6))
    B.quad(mat("ifloorN" if k >= 1 else "ifloor", ph("checkered_pavement_tiles" if k >= 1 else "concrete_pavement"), tint=(1.2, 1.0, 0.9) if k >= 1 else (0.75, 0.68, 0.6), tile=1.2 if k >= 1 else 2.0), (x0 + 0.5, pl + 0.005, 0), (ow, 0, 0), (0, 0, -3.6))
    # shelves: 4 rows on the back wall (+ 2 short side shelves). Build 7 fills them with cracker boxes.
    for r in range(4):
        y = pl + 0.5 + r * 0.62
        B.box(wd, (cx, y, -3.35), (ow - 0.3, 0.06, 0.5))
        if k >= 7:
            n = int((ow - 0.5) / 0.42)
            for i in range(n):
                bx = x0 + 0.5 + 0.35 + i * 0.42
                h = 0.36 + ((i * 7 + r * 3) % 3) * 0.06
                mbox(B, (bx, y + 0.03 + h / 2, -3.3), (0.38, h, 0.36), i + r * 3)
    for kk in range(5):
        B.box(wd, (x0 + 0.65 + (ow - 0.3) * kk / 4, pl + 1.4, -3.35), (0.07, 2.4, 0.5))
    # counter: old dull one, or (build 6) a glass counter with brass edges, cash box, scale, sparkler sample tray
    if k >= 6:
        ccx = cx - ow * 0.12
        B.box(WOODM(), (ccx, pl + 0.45, -0.9), (ow * 0.6, 0.9, 0.6))
        B.box(mat("cglass", flat((190, 225, 235)), rough=0.08, metal=0.2), (ccx, pl + 0.97, -0.9), (ow * 0.6, 0.12, 0.62))
        for sx in (-1, 1):
            B.box(gold, (ccx + sx * ow * 0.3, pl + 0.97, -0.9), (0.05, 0.14, 0.64))
        B.box(gold, (ccx, pl + 1.04, -0.59), (ow * 0.6, 0.04, 0.04))
        for i in range(4):                               # boxes on show under the glass
            mbox(B, (ccx - ow * 0.22 + i * ow * 0.15, pl + 0.7, -0.62), (0.4, 0.28, 0.06), i + 2)
        B.box(mat("cashbox", flat((40, 90, 60)), rough=0.4), (ccx + ow * 0.2, pl + 1.13, -0.95), (0.5, 0.22, 0.35))
        B.cyl(gold, (ccx - ow * 0.22, pl + 1.03, -0.95), (ccx - ow * 0.22, pl + 1.4, -0.95), 0.03, 6)
        B.box(gold, (ccx - ow * 0.22, pl + 1.4, -0.95), (0.6, 0.03, 0.03))
        for sx in (-1, 1):
            B.cyl(gold, (ccx - ow * 0.22 + sx * 0.28, pl + 1.2, -0.95), (ccx - ow * 0.22 + sx * 0.28, pl + 1.22, -0.95), 0.12, 10)
    else:
        B.box(wd, (cx - ow * 0.12, pl + 0.5, -0.8), (ow * 0.6, 1.0, 0.6))
        B.box(mat("dullglass", flat((150, 150, 140)), rough=0.5), (cx - ow * 0.12, pl + 1.02, -0.8), (ow * 0.62, 0.04, 0.64))
    # junk (gone after build 1): plank shutters still in, leaning boards
    if k < 1:
        pw = 0.42
        for i in range(int(ow * 0.4 / pw)):
            px = x0 + 0.5 + pw / 2 + i * pw
            B.box(wd, (px, pl + oh / 2, 0.05), (pw - 0.03, oh - 0.05, 0.06))
            B.box(METAL(), (px, pl + oh * 0.5, 0.09), (0.06, 0.08, 0.02))
        for i in range(4):
            px = x1 - 0.9 + i * 0.12
            B.quad(wd, (px, pl, 0.45), (0.38, 0, 0), (0.0, oh - 0.1, -0.35))
    B.box(METAL(), (cx, pl + oh + 0.03, 0.05), (ow, 0.06, 0.12))
    # signboard: faded old one, or (build 5) MERSAL CRACKERS with a gold frame and a row of bulbs
    if k >= 5:
        sm = mat("msign", sign_img("MERSAL CRACKERS", (176, 20, 34), (255, 214, 80), "WHOLESALE & RETAIL · MADURAI", w=1400, h=220), rough=0.45, tile=1.0)
        B.quad(sm, (x0 + 0.2, 2.7, VZ - 0.1), (w - 0.4, 0, 0), (0, 0.66, 0), (0, 0), (1, 1))
        B.box(gold, (cx, 2.68, VZ - 0.08), (w - 0.3, 0.06, 0.08)); B.box(gold, (cx, 3.37, VZ - 0.08), (w - 0.3, 0.06, 0.08))
        bulb = mat("bulb", flat((255, 236, 170)), emit=(1.0, 0.85, 0.5), rough=0.3)
        for i in range(18):
            bx = x0 + 0.35 + (w - 0.7) * i / 17
            B.box(bulb, (bx, 3.44, VZ - 0.06), (0.07, 0.07, 0.07))
            B.box(bulb, (bx, 2.62, VZ - 0.06), (0.07, 0.07, 0.07))
    else:
        sm = mat("fsign", faded_sign(), rough=0.8, tile=1.0)
        B.quad(sm, (x0 + 0.4, 2.75, VZ - 0.14), (w - 0.8, 0, 0), (0, 0.55, 0), (0, 0), (1, 1))
    # pillars: old wood, or (build 4) red lacquer with bright brass bands and carved brackets
    n = max(2, int(w // 2.6) + 1)
    pil = mat("redpil", flat((170, 32, 34)), rough=0.35) if k >= 4 else wd
    brass = gold if k >= 4 else mat("brass_old", flat((150, 125, 70)), metal=0.5, rough=0.5)
    for i in range(n):
        px = x0 + 0.35 + (w - 0.7) * i / (n - 1)
        B.box(stone, (px, pl + 0.12, VZ - 0.3), (0.42, 0.24, 0.42))
        B.cyl(pil, (px, pl + 0.24, VZ - 0.3), (px, 3.05, VZ - 0.3), 0.13, 12)
        for yy in (0.35, 1.0, 1.6, 2.2):
            if k >= 4 or yy in (1.0, 2.2):
                B.cyl(brass, (px, pl + yy, VZ - 0.3), (px, pl + yy + 0.08, VZ - 0.3), 0.16, 12)
        B.box(WOODM() if k >= 4 else wd, (px, 3.05, VZ - 0.3), (0.7, 0.18, 0.28))
        if k >= 4:
            for sx in (-1, 1):
                B.box(gold, (px + sx * 0.3, 2.98, VZ - 0.3), (0.08, 0.08, 0.3))
    B.box(WOODM() if k >= 4 else wd, (cx, 3.2, VZ - 0.3), (w, 0.2, 0.25))
    B.quad(tl, (x0 - 0.15, 3.3, VZ + 0.35), (w + 0.3, 0, 0), (0, 1.0, -VZ - 0.35))
    B.quad(tl, (x1 + 0.15, 3.3, VZ + 0.35), (-w - 0.3, 0, 0), (0, 1.0, -VZ - 0.35))
    B.box(mat("fasciaN", flat((40, 110, 80)), rough=0.5) if k >= 2 else wd, (cx, 3.27, VZ + 0.35), (w + 0.3, 0.1, 0.12))
    B.quad(wd, (x0, 3.29, 0), (w, 0, 0), (0, 0, VZ - 0.2))
    # upper floor, windows (green after build 3), pitched roof (new tiles after build 2)
    UH, y0 = 3.0, GH
    B.box(wall, (cx, y0 + UH / 2, -D / 2 - 0.4), (w, UH, D - 0.8), "newt")
    B.quad(wall, (x0, y0, -0.4), (w, 0, 0), (0, UH, 0))
    win = mat("green5", flat((30, 120, 90)), rough=0.4) if k >= 3 else mat("green5o", flat((90, 100, 95)), rough=0.6)
    for i in range(2):
        wx = x0 + w * (i + 0.5) / 2
        B.quad(DARK(), (wx - 0.4, y0 + 0.9, -0.38), (0.8, 0, 0), (0, 1.2, 0))
        for kk in range(4):
            B.box(win, (wx - 0.3 + kk * 0.2, y0 + 1.5, -0.3), (0.04, 1.15, 0.04), "sewt")
        fr = mat("wframeN", flat((245, 235, 215)), rough=0.5) if k >= 3 else wd
        B.box(fr, (wx, y0 + 0.88, -0.33), (0.95, 0.1, 0.12)); B.box(fr, (wx, y0 + 2.12, -0.33), (0.95, 0.1, 0.12))
        B.box(fr, (wx - 0.45, y0 + 1.5, -0.33), (0.08, 1.3, 0.12)); B.box(fr, (wx + 0.45, y0 + 1.5, -0.33), (0.08, 1.3, 0.12))
    rz0, rz1 = 0.2, -D + 0.4; mid = (rz0 + rz1) / 2; top = y0 + UH + 1.8
    B.quad(tl, (x0 - 0.3, y0 + UH - 0.1, rz0), (w + 0.6, 0, 0), (0, top - (y0 + UH - 0.1), mid - rz0))
    B.quad(tl, (x1 + 0.3, y0 + UH - 0.1, rz1), (-w - 0.6, 0, 0), (0, top - (y0 + UH - 0.1), mid - rz1))
    B.tri(wall, (x0, y0 + UH, rz0), (x0, y0 + UH, rz1), (x0, top, mid), (0, 0), (1, 0), (0.5, 0.5))
    B.tri(wall, (x1, y0 + UH, rz1), (x1, y0 + UH, rz0), (x1, top, mid), (0, 0), (1, 0), (0.5, 0.5))
    B.box(mat("ridgeN", flat((170, 70, 45)), rough=0.6) if k >= 2 else mat("ridge5o", flat((120, 85, 70)), rough=0.7), (cx, top, mid), (w + 0.6, 0.18, 0.3))
    # build 8: display on the steps and the verandah edge + a cracker pushcart on the road
    if k >= 8:
        for i, (bx, bz) in enumerate([(-2.6, 2.2), (-2.1, 2.2), (2.1, 2.2), (2.6, 2.2)]):
            for j in range(3):
                mbox(B, (bx, pl + 0.16 + j * 0.3, bz - j * 0.05), (0.46 - j * 0.06, 0.28, 0.4), i * 3 + j)
        cart_w = mat("cartw", flat((40, 110, 170)), rough=0.5)
        ccx, ccz = 1.9, 4.9
        B.box(cart_w, (ccx, 0.95, ccz), (2.2, 0.12, 1.1))
        B.box(mat("cartside", flat((250, 200, 60)), rough=0.5), (ccx, 1.08, ccz + 0.56), (2.2, 0.2, 0.04))
        for sx in (-1, 1):
            B.cyl(METAL(), (ccx + sx * 0.7, 0.4, ccz - 0.6), (ccx + sx * 0.7, 0.4, ccz + 0.6), 0.03, 6)
            for sz in (-1, 1):
                B.cyl(mat("tyre", flat((30, 30, 32)), rough=0.8), (ccx + sx * 0.7, 0.4, ccz + sz * 0.6), (ccx + sx * 0.7, 0.4, ccz + sz * 0.72), 0.4, 18)
                B.cyl(mat("hub", flat((200, 160, 60)), rough=0.4, metal=0.6), (ccx + sx * 0.7, 0.4, ccz + sz * 0.72), (ccx + sx * 0.7, 0.4, ccz + sz * 0.75), 0.12, 10)
                for sp in range(4):
                    a = math.pi * sp / 4
                    B.cyl(mat("spoke", flat((120, 70, 40)), rough=0.6), (ccx + sx * 0.7 - math.cos(a) * 0.38, 0.4 - math.sin(a) * 0.38, ccz + sz * 0.66), (ccx + sx * 0.7 + math.cos(a) * 0.38, 0.4 + math.sin(a) * 0.38, ccz + sz * 0.66), 0.025, 6)
        B.box(METAL(), (ccx - 1.3, 1.0, ccz), (0.6, 0.05, 0.05))
        for i in range(10):
            mbox(B, (ccx - 0.9 + (i % 5) * 0.45, 1.16 + (i // 5) * 0.27, ccz - 0.25 + (i // 5) * 0.32), (0.4, 0.26, 0.3), i + 1)
    # build 9: jasmine + marigold garlands between pillars, mango-leaf toran over the opening, hanging lanterns
    if k >= 9:
        jas = mat("jasmine", flat((250, 250, 240)), rough=0.6)
        mari = mat("marigold", flat((250, 150, 20)), rough=0.6)
        for i in range(n - 1):
            ax = x0 + 0.35 + (w - 0.7) * i / (n - 1); bx = x0 + 0.35 + (w - 0.7) * (i + 1) / (n - 1)
            for j in range(30):
                t = (j + 0.5) / 30
                yy = 3.0 - math.sin(t * math.pi) * 0.55
                B.box(mari if (j // 3) % 2 else jas, (ax + (bx - ax) * t, yy, VZ - 0.1), (0.075, 0.075, 0.075))
        leafm = mat("mango", flat((40, 130, 50)), rough=0.6)
        for i in range(22):
            lx = x0 + 0.6 + (ow - 0.2) * i / 21
            B.tri(leafm, (lx - 0.08, pl + oh - 0.02, 0.12), (lx + 0.08, pl + oh - 0.02, 0.12), (lx, pl + oh - 0.42, 0.12), (0, 0), (1, 0), (0.5, 1))
            B.box(mari, (lx, pl + oh - 0.04, 0.13), (0.06, 0.06, 0.06))
        lan = mat("lantern", flat((255, 150, 60)), emit=(1.0, 0.55, 0.2), rough=0.4)
        for i in range(n - 1):
            lx = x0 + 0.35 + (w - 0.7) * (i + 0.5) / (n - 1)
            B.cyl(WIRE(), (lx, 3.25, VZ - 0.6), (lx, 2.75, VZ - 0.6), 0.01, 4)
            B.cyl(lan, (lx, 2.75, VZ - 0.6), (lx, 2.3, VZ - 0.6), 0.2, 12)
            B.cyl(gold, (lx, 2.78, VZ - 0.6), (lx, 2.73, VZ - 0.6), 0.14, 10)
            B.cyl(gold, (lx, 2.32, VZ - 0.6), (lx, 2.27, VZ - 0.6), 0.14, 10)
    # build 10: banana trees at the entrance + a big kolam on the road
    if k >= 10:
        banana_tree(B, x0 - 0.2, VZ + 0.5, 0.85, 1)
        banana_tree(B, x1 + 0.2, VZ + 0.5, 0.85, -1)
        km = mat("kolam", kolam_img(), rough=0.8, tile=1.0, alpha=True)
        B.quad(km, (cx + 3.2 - 1.9, 0.03, 9.9), (3.8, 0, 0), (0, 0, -3.8), (0, 0), (1, 1))
    B.save("s_step%d" % k)

def m_steps():
    for k in range(11):
        shop_step(k)

if __name__ == "__main__" or True:
    which = os.environ.get("ONLY", "road,shop,row,gopuram").split(",")
    for n, f in [("road", m_road), ("shop", m_shop), ("row", m_row), ("gopuram", gopuram), ("v2", m_v2), ("v3", m_v3), ("gop2", gopuram2), ("steps", m_steps)]:
        if n in which: f()
