#!/usr/bin/env python3
# 7 Dec: re-lay the crowded level boards (his "hand tied" complaint) - see claude/plan-balance-combos-5dec.md.
# Input: /tmp/levels.json from tools/dump_levels.gd (final Levels.all() rows). Output: GDScript const OPEN_ROWS.
# Rules: same obstacles (so the same goals), stacked up from the bottom of each column ("skyline") so every free cell
# refills from the top, a different skyline shape each level, an open square >= 4x4 (5x5 on 1-10), free >= 50%
# (60% on 1-10). If a board is too packed, two 1-hit crates become one 2-hit crate (same work, more room).
import json, sys

L = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "/tmp/levels.json"))
SKIP = {28, 46, 71}            # portal boards: hand-made structure
FREE = set(".g1234vt")
BRK = set("psnmebfd")
CAB_TL = set("KBUQ")
PATTERNS = ["left", "valley", "right", "steps", "flat", "towers", "wave", "stepsr", "valley2", "lean"]


def shape_f(p, W):
    out = []
    for c in range(W):
        t = c / (W - 1)
        if p == "left": v = 1.0 - t * 0.85
        elif p == "right": v = 0.15 + t * 0.85
        elif p == "valley": v = 0.35 + 1.3 * abs(t - 0.5)
        elif p == "valley2": v = 0.5 + (1.0 if c in (0, 1, W - 2, W - 1) else 0.2)
        elif p == "flat": v = 1.0
        elif p == "towers": v = 1.0 if c in (0, 1, W - 2, W - 1) else 0.35
        elif p == "wave": v = 1.0 if (c // 2) % 2 == 0 else 0.45
        elif p == "steps": v = 1.0 - (c // 2) * 0.25
        elif p == "stepsr": v = 0.25 + (c // 2) * 0.25
        else: v = 0.6 + 0.4 * ((c * 37) % 5) / 4.0      # lean: uneven
        out.append(v)
    return out


def analyse(rows):
    H, W = len(rows), len(rows[0])
    cell = [[rows[r][c] not in "#o" for c in range(W)] for r in range(H)]
    fr = [[rows[r][c] in FREE for c in range(W)] for r in range(H)]
    cells = sum(map(sum, cell)); free = sum(map(sum, fr))
    dp = [[0] * W for _ in range(H)]; best = 0
    for r in range(H):
        for c in range(W):
            if fr[r][c]:
                dp[r][c] = 1 if r == 0 or c == 0 else 1 + min(dp[r - 1][c], dp[r][c - 1], dp[r - 1][c - 1])
                best = max(best, dp[r][c])
    return free / max(1, cells), best


def shape_square(rows):
    # biggest square the board SHAPE allows (holes only) - the target can't be bigger than this
    H, W = len(rows), len(rows[0])
    dp = [[0] * W for _ in range(H)]; best = 0
    for r in range(H):
        for c in range(W):
            if rows[r][c] not in "#o":
                dp[r][c] = 1 if r == 0 or c == 0 else 1 + min(dp[r - 1][c], dp[r][c - 1], dp[r - 1][c - 1])
                best = max(best, dp[r][c])
    return best


def relay(rows, lv, pat, merge, drop_cab=0, drop_brk=0):
    H, W = len(rows), len(rows[0])
    early = lv <= 10
    minfree = 2   # 7 Dec: only keep 2 free at each column top; ok() checks free % + the open square
    gold = [[rows[r][c] in "gxX" for c in range(W)] for r in range(H)]
    fixed = {}
    for r in range(H):
        for c in range(W):
            ch = rows[r][c]
            if ch in "#o" or ch in "vt":
                fixed[(r, c)] = ch
    cabs = []; singles = []; specials = []
    for r in range(H):
        for c in range(W):
            ch = rows[r][c]
            if ch in CAB_TL: cabs.append(ch)
            elif ch in "cx": singles.append("c")
            elif ch in "wX": singles.append("w")
            elif ch in BRK: singles.append(ch)
            elif ch in "1234": specials.append((r, c, ch))
    for _ in range(merge):
        if singles.count("c") >= 2:
            singles.remove("c"); singles.remove("c"); singles.append("w")
    if drop_cab:
        cabs = cabs[:max(1, len(cabs) - drop_cab)]
        singles += ["w"] * min(drop_cab, len(cabs))      # a dropped cabinet leaves one 2-hit crate (keeps some work)
    if drop_brk:
        bk = [x for x in singles if x in BRK]
        for x in bk[:drop_brk]:
            singles.remove(x)
    f = shape_f(pat, W)
    grid = [[None] * W for _ in range(H)]
    for (r, c), ch in fixed.items():
        grid[r][c] = ch
    colc = [[r for r in range(H - 1, -1, -1) if (r, c) not in fixed] for c in range(W)]
    cap = [max(0, len(colc[c]) - minfree) for c in range(W)]
    used = [0] * W
    def lvl(c, add):
        return (used[c] + add) / max(0.05, f[c])
    crates = [x for x in singles if x not in BRK]; brks = [x for x in singles if x in BRK]
    # 1) crates onto gold cells at the bottom of columns first (cabinets can't sit on gold)
    changed = True
    while changed and crates:
        changed = False
        for c in sorted(range(W), key=lambda c: lvl(c, 1)):
            if crates and used[c] < cap[c] and gold[colc[c][used[c]]][c] and (lvl(c, 1) <= 2.5 or True):
                r = colc[c][used[c]]; grid[r][c] = crates.pop(0); used[c] += 1; changed = True
                break
    # 2) cabinets on adjacent columns at the same level, non-gold, inside the caps
    left_cabs = []
    for ch in cabs:
        best = None
        for c in range(W - 1):
            i, j = used[c], used[c + 1]
            if i + 2 > cap[c] or j + 2 > cap[c + 1]:
                continue
            ra, rb = colc[c][i:i + 2], colc[c + 1][j:j + 2]
            if len(ra) < 2 or ra != rb or ra[0] - ra[1] != 1:
                continue
            if any(gold[r][cc] for r in ra for cc in (c, c + 1)):
                continue
            sc = max(lvl(c, 2), lvl(c + 1, 2))
            if best is None or sc < best[0]:
                best = (sc, c, ra)
        if best is None:
            left_cabs.append(ch); continue
        _, c, ra = best
        top = ra[1]
        grid[top][c] = ch; grid[top][c + 1] = "k"; grid[top + 1][c] = "k"; grid[top + 1][c + 1] = "k"
        used[c] += 2; used[c + 1] += 2
    if left_cabs:
        return None
    # 3) the rest: breakables on non-gold cells, crates anywhere, lowest level first
    for it in brks + crates:
        best = None
        for c in range(W):
            k = used[c]
            # a breakable can't sit ON gold, but it can sit above a gold floor (gold stays free under it, like before)
            while it in BRK and k < cap[c] and gold[colc[c][k]][c] and all(grid[colc[c][q]][c] is None for q in range(used[c], k + 1)):
                k += 1
            if k >= cap[c]:
                continue
            r = colc[c][k]
            if it in BRK and gold[r][c]:
                continue
            sc = (k + 1) / max(0.05, f[c])
            if best is None or sc < best[0]:
                best = (sc, c, k)
        if best is None:
            return None
        _, c, k = best; r = colc[c][k]; grid[r][c] = it; used[c] = k + 1
    out = []
    for r in range(H):
        row = ""
        for c in range(W):
            g = grid[r][c]
            if g is None:
                row += "g" if gold[r][c] else "."
            elif g == "c": row += "x" if gold[r][c] else "c"
            elif g == "w": row += "X" if gold[r][c] else "w"
            else: row += g
        out.append(row)
    for (r, c, ch) in specials:
        cand = sorted(((abs(rr - r) + abs(cc - c), rr, cc) for rr in range(H) for cc in range(W) if out[rr][cc] in ".g"))
        if cand:
            _, rr, cc = cand[0]
            out[rr] = out[rr][:cc] + ch + out[rr][cc + 1:]
    return out


SHAPE_SQ = {}
RELAX = {}
def ok(rows, lv):
    fr, sq = analyse(rows)
    early = lv <= 10
    want = min(5 if early else 4, SHAPE_SQ.get(lv, 9)) - RELAX.get(lv, 0)
    return fr >= (0.6 if early else 0.5) and sq >= want, fr, sq


res = {}; report = []; prev = None
for i, o in enumerate(L):
    lv = i + 1
    rows = o["rows"]
    SHAPE_SQ[lv] = shape_square(rows)
    good, fr0, sq0 = ok(rows, lv)
    if good or lv in SKIP:
        report.append((lv, o["name"], round(fr0 * 100), sq0, "keep" if good else "skip(portal)", "", "")); continue
    done = None
    order = PATTERNS[lv % len(PATTERNS):] + PATTERNS[:lv % len(PATTERNS)]
    # pass 1: full rules; if that needs many removals, pass 2 accepts a 1-smaller open square and keeps the pieces
    best_done = None
    for relax in (0, 1):
        RELAX[lv] = relax
        done = None
        combos = sorted(((m, dc, db) for m in range(0, 32, 2) for dc in range(0, 8) for db in range(0, 32, 2)),
                        key=lambda t: t[0] * 1 + t[2] * 4 + t[1] * 14)
        for (merge, drop_cab, drop_brk) in combos:
            for pat in order:
                if pat == prev:
                    continue
                nr = relay(rows, lv, pat, merge, drop_cab, drop_brk)
                if nr is None:
                    continue
                g, fr, sq = ok(nr, lv)
                if g:
                    done = (nr, pat, merge, fr, sq, drop_cab, drop_brk); break
            if done:
                break
        if done and (best_done is None or (done[6] * 4 + done[5] * 14) < (best_done[6] * 4 + best_done[5] * 14) - 8):
            best_done = done + (relax,)
        if best_done and best_done[6] <= 4 and best_done[5] <= 1:
            break
    done = best_done[:7] if best_done else None
    if best_done:
        RELAX[lv] = best_done[7]
    if done:
        nr, pat, merge, fr, sq, dc, db = done
        res[lv] = nr; prev = pat
        note = " ".join(x for x in ["merged %d" % merge if merge else "", "-%d cab" % dc if dc else "", "-%d brk" % db if db else ""] if x)
        report.append((lv, o["name"], round(fr0 * 100), sq0, "NEW %s" % pat, "%d%%/%dx%d" % (round(fr * 100), sq, sq), note))
    else:
        report.append((lv, o["name"], round(fr0 * 100), sq0, "FAILED", "", ""))

for r in report:
    print("%3d %-20s %3d%% %dx%d  %-16s %-10s %s" % (r[0], r[1][:20], r[2], r[3], r[3], r[4], r[5], r[6]))
with open("/tmp/open_rows.gd", "w") as fo:
    fo.write("const OPEN_ROWS := {\n")
    for lv in sorted(res):
        fo.write("\t%d: [%s],\n" % (lv, ", ".join('"%s"' % x for x in res[lv])))
    fo.write("}\n")
json.dump({str(k): v for k, v in res.items()}, open("/tmp/open_rows.json", "w"))
print("relaid", len(res))
