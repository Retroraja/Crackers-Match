# Area 2 preview (5 Dec): all 12 GHILLI shop builds on ONE picture, the same motion as the game (pic_street.gd
# _wide_build + _pop): zoom 1.55x into the spot (0.4 s; Grand Opening only 1.15x), every piece bounces up from its
# base with a gold glow + sparkles, hold, ease back out. No sliding. Uses the phone pictures (street/pics/a2*).
# usage: python3 a2_builds_video.py <godot dir> <out.mp4>
import json, math, os, random, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

G = sys.argv[1].rstrip('/') + '/'
OUT = sys.argv[2]
FR = '/tmp/a2_frames/'
W, H = 540, 1170           # phone view (ratio ~0.46)
FPS = 30
NAMES = ["Open the Rusty Shutter", "Clear Old Boxes & Sweep", "GHILLI CRACKERS Signboard", "Fix the Step & Tiles",
         "Paint the Shop Front", "Tube Lights & Ceiling Fan", "Counter & Cash Box", "Wall Shelves of Crackers",
         "Display Racks Outside", "Striped Awning", "Garlands, Lanterns & Photo", "Grand Opening"]
os.makedirs(FR, exist_ok=True)
for f in os.listdir(FR):
    os.remove(FR + f)
D = json.load(open(G + 'street/pics/a2.json'))
P = D['pics'][0]
res = lambda p: G + p.replace('res://', '')
BASE = Image.open(res(P['base'])).convert('RGBA')
ST = {}
for S in P['st']:
    ST[S['i']] = (S, [(Image.open(res(q['img'])).convert('RGBA'), q) for q in S['parts']])
GLOW = Image.open(G + 'art/fx/flash_gold.png').convert('RGBA')
FONT = ImageFont.truetype(G + 'art/LilitaOne.ttf', 30)
K = max(W / D['w'], H / D['h'])


def sm(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def back(t):
    t = min(1.0, max(0.0, t))
    c = 1.6
    return 1 + (c + 1) * (t - 1) ** 3 + c * (t - 1) ** 2


def cam(p, z):
    """picture -> screen offset + scale, exactly like pic_street._zoom"""
    k = K * z
    cpos = np.array([(W - D['w'] * K) / 2, (H - D['h'] * K) / 2]) + np.array(p) * K
    mid = np.array([W / 2, H / 2])
    a = min(1.0, max(0.0, (z - 1.0) / 0.6))
    at = cpos + (mid - cpos) * a
    pos = at - np.array(p) * k
    pos[0] = min(0.0, max(W - D['w'] * k, pos[0]))
    pos[1] = min(0.0, max(H - D['h'] * k, pos[1]))
    return pos, k


def frame(built, pop_i, pop_t, p, z, glow_t, sparks, cap):
    """built: builds fully shown; pop_i: the build popping (time pop_t since it began)"""
    pic = BASE.copy()
    for i in sorted(built):
        for im, q in ST[i][1]:
            pic.alpha_composite(im, (q['r'][0], q['r'][1]))
    if pop_i is not None:
        parts = ST[pop_i][1]
        n = len(parts)
        for j, (im, q) in enumerate(parts):
            d = 0.0 if n < 2 else j * min(0.12, 0.9 / n)
            t = pop_t - d
            if t <= 0:
                continue
            a = min(1.0, t / 0.16)
            b = back(t / 0.7)
            sx, sy = 0.3 + 0.7 * b, 0.05 + 0.95 * b
            w, h = max(1, int(im.width * sx)), max(1, int(im.height * sy))
            s = im.resize((w, h), Image.BICUBIC)
            if a < 1:
                s.putalpha(s.getchannel('A').point(lambda v: int(v * a)))
            px, py = q['piv']
            x = int(px - (px - q['r'][0]) * sx)
            y = int(py - (py - q['r'][1]) * sy)
            pic.alpha_composite(s, (max(-w, x), max(-h, y))) if x >= 0 and y >= 0 else pic.paste(s, (x, y), s)
    pos, k = cam(p, z)
    # crop the visible part of the picture, then scale it to the phone view
    x0, y0 = -pos[0] / k, -pos[1] / k
    view = pic.crop((int(x0), int(y0), int(x0 + W / k), int(y0 + H / k))).resize((W, H), Image.LANCZOS)
    sp = np.array(p) * k + pos
    if glow_t is not None and 0 <= glow_t <= 1.3:
        g = glow_t / 1.3
        sz = int(120 + 260 * sm(min(1.0, g * 2)))
        gl = GLOW.resize((sz, sz))
        al = math.sin(g * math.pi) * 0.9
        gl.putalpha(gl.getchannel('A').point(lambda v: int(v * al)))
        view.alpha_composite(gl, (int(sp[0] - sz / 2), int(sp[1] - sz / 2)))
    dr = ImageDraw.Draw(view)
    for (sx, sy, r, c) in sparks:
        dr.ellipse((sx - r, sy - r, sx + r, sy + r), fill=c)
    if cap:
        tw = dr.textlength(cap, font=FONT)
        dr.rounded_rectangle((W / 2 - tw / 2 - 22, 40, W / 2 + tw / 2 + 22, 92), 24, fill=(60, 20, 90, 215))
        dr.text((W / 2 - tw / 2, 48), cap, font=FONT, fill=(255, 235, 150))
    return view.convert('RGB')


N = [0]


def save(img):
    img.save(FR + 'f%05d.png' % N[0])
    N[0] += 1


def sparkles(cx, cy, t, seed):
    rnd = random.Random(seed)
    out = []
    for burst, cnt in ((0.45, 34), (0.95, 18)):
        tt = t - burst
        if tt < 0 or tt > 0.9:
            continue
        for _ in range(cnt):
            ang = rnd.random() * 6.283
            sp = 80 + rnd.random() * 160
            r = max(0.0, 4.5 * (1 - tt / 0.9))
            x = cx + math.cos(ang) * sp * tt
            y = cy + math.sin(ang) * sp * tt + 60 * tt * tt
            out.append((x, y, r, rnd.choice([(255, 226, 122), (255, 255, 255), (255, 180, 60)])))
    return out


built = set()
for _ in range(int(FPS * 1.0)):
    save(frame(built, None, 0, (D['w'] / 2, D['h'] / 2), 1.0, None, [], None))
for i in range(12):
    S = ST[i][0]
    p = S['site']
    zm = 1.15 if i == 11 else 1.55
    cap = '%d. %s' % (i + 1, NAMES[i])
    for f in range(int(FPS * 3.0)):
        t = f / FPS
        if t < 0.4:
            z = 1 + (zm - 1) * sm(t / 0.4)
        elif t < 2.4:
            z = zm
        else:
            z = zm - (zm - 1) * sm((t - 2.4) / 0.55)
        pop_t = t - 0.4
        pos, k = cam(p, z)
        sp = np.array(p) * k + pos
        save(frame(built, i if pop_t >= 0 else None, pop_t, p, z, pop_t if pop_t >= 0 else None,
                   sparkles(sp[0], sp[1], pop_t, i), cap))
    built.add(i)
    for _ in range(int(FPS * 0.4)):
        save(frame(built, None, 0, p, 1.0, None, [], None))
for _ in range(int(FPS * 1.5)):
    save(frame(built, None, 0, (D['w'] / 2, D['h'] / 2), 1.0, None, [], 'GHILLI CRACKERS is open!'))
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', str(FPS), '-i', FR + 'f%05d.png',
                '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '27', '-preset', 'slow', '-movflags', '+faststart', OUT], check=True)
print('saved', OUT, N[0], 'frames')
