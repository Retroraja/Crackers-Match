# Area 2 preview (5 Dec): all 12 GHILLI shop builds back to back, the same motion as the game (pic_street.gd run_next +
# _pop): builds 1-6 on the street picture, slide to the close picture, builds 7-12. Each build: every piece bounces up
# from its base (0.7 s, back easing), sparkles, ~2.2 s per build. Uses the phone pictures (street/pics/a2*).
# usage: python3 a2_builds_video.py <godot dir> <out.mp4>
import json, math, os, random, subprocess, sys
from PIL import Image, ImageDraw, ImageFont

G = sys.argv[1].rstrip('/') + '/'
OUT = sys.argv[2]
FR = '/tmp/a2_frames/'
W, H, FPS = 540, 1170, 30
NAMES = ["Open the Rusty Shutter", "Clear Old Boxes & Sweep", "GHILLI CRACKERS Signboard", "Fix the Step & Tiles",
         "Paint the Shop Front", "Tube Lights & Ceiling Fan", "Counter & Cash Box", "Wall Shelves of Crackers",
         "Display Racks Outside", "Striped Awning", "Garlands, Lanterns & Photo", "Grand Opening"]
os.makedirs(FR, exist_ok=True)
for f in os.listdir(FR):
    os.remove(FR + f)
D = json.load(open(G + 'street/pics/a2.json'))
res = lambda p: G + p.replace('res://', '')
PICS = []
for P in D['pics']:
    st = {S['i']: [(Image.open(res(q['img'])).convert('RGBA'), q) for q in S['parts']] for S in P['st']}
    PICS.append((Image.open(res(P['base'])).convert('RGBA'), st, P['builds']))
FONT = ImageFont.truetype(G + 'art/LilitaOne.ttf', 30)


def back(t):
    t = min(1.0, max(0.0, t))
    return 1 + 2.6 * (t - 1) ** 3 + 1.6 * (t - 1) ** 2


def pic(p, built, pop_i=None, pop_t=0.0):
    base, st, _ = PICS[p]
    im = base.copy()
    for i in sorted(built):
        for s, q in st.get(i, []):
            im.alpha_composite(s, (q['r'][0], q['r'][1]))
    if pop_i is not None:
        parts = st.get(pop_i, [])
        n = len(parts)
        for j, (s, q) in enumerate(parts):
            t = pop_t - (0.0 if n < 2 else j * min(0.12, 0.9 / n))
            if t <= 0:
                continue
            a = min(1.0, t / 0.16)
            b = back(t / 0.7)
            sx, sy = 0.3 + 0.7 * b, 0.05 + 0.95 * b
            w, h = max(1, int(s.width * sx)), max(1, int(s.height * sy))
            r = s.resize((w, h), Image.BICUBIC)
            if a < 1:
                r.putalpha(r.getchannel('A').point(lambda v: int(v * a)))
            px, py = q['piv']
            x = int(px - (px - q['r'][0]) * sx)
            y = int(py - (py - q['r'][1]) * sy)
            lay = Image.new('RGBA', im.size)
            lay.paste(r, (x, y), r)
            im.alpha_composite(lay)
    return im.resize((W, H), Image.LANCZOS)


def sparkles(v, cx, cy, t, seed):
    rnd = random.Random(seed)
    d = ImageDraw.Draw(v)
    for burst, cnt in ((0.45, 34), (0.95, 18)):
        tt = t - burst
        if tt < 0 or tt > 0.9:
            continue
        if burst == 0.45:
            rr = 30 + 160 * tt
            d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline=(255, 226, 122, int(255 * (1 - tt / 0.9))), width=4)
        for _ in range(cnt):
            ang = rnd.random() * 6.283
            sp = 80 + rnd.random() * 160
            r = max(0.0, 4.5 * (1 - tt / 0.9))
            x = cx + math.cos(ang) * sp * tt
            y = cy + math.sin(ang) * sp * tt + 60 * tt * tt
            d.ellipse((x - r, y - r, x + r, y + r), fill=rnd.choice([(255, 226, 122), (255, 255, 255), (255, 180, 60)]))


def cap(v, text):
    d = ImageDraw.Draw(v)
    tw = d.textlength(text, font=FONT)
    d.rounded_rectangle((W / 2 - tw / 2 - 22, 40, W / 2 + tw / 2 + 22, 92), 24, fill=(60, 20, 90, 215))
    d.text((W / 2 - tw / 2, 48), text, font=FONT, fill=(255, 235, 150))


N = [0]


def save(v):
    v.convert('RGB').save(FR + 'f%05d.png' % N[0])
    N[0] += 1


def site(p, i):
    for S in D['pics'][p]['st']:
        if S['i'] == i:
            return S['site'][0] * W / D['w'], S['site'][1] * H / D['h']
    return W / 2, H / 2


built = set()
cur = 0
for _ in range(FPS):
    save(pic(0, built))
for i in range(12):
    p = 0 if i in PICS[0][2] else 1
    if p != cur:
        a, b = pic(cur, built), pic(p, built)
        for f in range(int(FPS * 0.35)):
            k = f / (FPS * 0.35)
            e = k * k * (3 - 2 * k)
            v = Image.new('RGBA', (W, H))
            v.paste(a, (int(-W * e), 0))
            v.paste(b, (int(W - W * e), 0))
            save(v)
        cur = p
    cx, cy = site(p, i)
    for f in range(int(FPS * 2.2)):
        t = f / FPS
        v = pic(p, built, i, t)
        sparkles(v, cx, cy, t, i)
        cap(v, '%d. %s' % (i + 1, NAMES[i]))
        save(v)
    built.add(i)
    for _ in range(int(FPS * 0.3)):
        save(pic(p, built))
v = pic(cur, built)
cap(v, 'GHILLI CRACKERS is open!')
for _ in range(int(FPS * 1.5)):
    save(v)
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', str(FPS), '-i', FR + 'f%05d.png', '-c:v', 'libx264',
                '-pix_fmt', 'yuv420p', '-crf', '27', '-preset', 'slow', '-movflags', '+faststart', OUT], check=True)
print('saved', OUT, N[0], 'frames')
