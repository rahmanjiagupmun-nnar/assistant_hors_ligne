"""Extrait les elements du logo officiel (PNG fourni) pour l'app.

Usage (depuis mobile/) : python3 tools/extract_brand.py
Entree : ../Logo moderne MboaPrépa IA en violet et vert.png
Sorties (assets/brand/) :
  icon.png      tuile complete, coins transparents
  cap.png       toque + arcs, detouree (sans la pastille)
  ia_pill.png   pastille « IA » de l'icone, detouree
  wordmark.png  « MboaPrépa IA » + arc + slogan, fond transparent
  brand.json    couleurs du degrade (coins de la tuile)
Et les icones Android (mipmap + icone adaptative).
"""
import json, os, sys
from collections import deque

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(os.path.dirname(ROOT), 'Logo moderne MboaPrépa IA en violet et vert.png')
OUT = os.path.join(ROOT, 'assets/brand')
RES = os.path.join(ROOT, 'android/app/src/main/res')

im = Image.open(SRC).convert('RGB')
W, H = im.size
px = im.load()


def is_icon(c):
    # seuil strict : exclut l'ombre lavande sous la tuile
    return min(c) < 140


# ---------------------------------------------------------------------------
# 1. Boite de la tuile (moitie gauche de l'image)
# ---------------------------------------------------------------------------
xs, ys = [], []
for y in range(0, H, 2):
    for x in range(0, W // 3, 2):
        if is_icon(px[x, y]):
            xs.append(x)
            ys.append(y)
L, R, T, B = min(xs), max(xs), min(ys), max(ys)
# affinage au pixel pres
while L > 0 and any(is_icon(px[L - 1, y]) for y in range(T, B)):
    L -= 1
while R < W - 1 and any(is_icon(px[R + 1, y]) for y in range(T, B)):
    R += 1
while T > 0 and any(is_icon(px[x, T - 1]) for x in range(L, R)):
    T -= 1
while B < H - 1 and any(is_icon(px[x, B + 1]) for x in range(L, R)):
    B += 1
S = max(R - L + 1, B - T + 1)
print('tuile', L, T, R, B, 'taille', S)

# rayon des coins : premiere colonne coloree sur la ligne T+1
row = T + 1
first = next(x for x in range(L, R) if is_icon(px[x, row]))
radius = max(8, int((first - L) * 1.05 + 6))
# estimation plus robuste : on cherche le rayon d'un arc passant par la ligne T+row
cand = []
for dy in (2, 6, 12, 20):
    yy = T + dy
    fx = next(x for x in range(L, R) if is_icon(px[x, yy]))
    # (r - dx)^2 + (r - dy)^2 = r^2 -> r^2 - 2r(dx+dy) + dx^2 + dy^2 = 0
    dx = fx - L
    a, b, c = 1, -2 * (dx + dy), dx * dx + dy * dy
    disc = b * b - 4 * a * c
    if disc >= 0:
        cand.append((-b + disc ** 0.5) / 2)
radius = sorted(cand)[len(cand) // 2] if cand else radius
print('rayon des coins', round(radius, 1))


# ---------------------------------------------------------------------------
# 2. Modele du degrade de fond (moindres carres, sans numpy)
# ---------------------------------------------------------------------------
def solve(A, b):
    n = len(b)
    M = [row[:] + [b[i]] for i, row in enumerate(A)]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(M[r][col]))
        M[col], M[piv] = M[piv], M[col]
        for r in range(n):
            if r != col:
                f = M[r][col] / M[col][col]
                for k in range(col, n + 1):
                    M[r][k] -= f * M[col][k]
    return [M[i][n] / M[i][i] for i in range(n)]


def is_bg(c):
    r, g, b = c
    return b > g + 40 and not (r > 170 and g > 170)


def feats(u, v, quad):
    return [1, u, v, u * u, u * v, v * v] if quad else [1, u, v]


def fit(quad):
    n = 6 if quad else 3
    A = [[0.0] * n for _ in range(n)]
    rhs = [[0.0] * n for _ in range(3)]
    inset = radius * 0.4
    for y in range(T + int(inset), B - int(inset), 3):
        for x in range(L + int(inset), R - int(inset), 3):
            c = px[x, y]
            if not is_bg(c):
                continue
            f = feats((x - L) / S, (y - T) / S, quad)
            for i in range(n):
                for j in range(n):
                    A[i][j] += f[i] * f[j]
                for ch in range(3):
                    rhs[ch][i] += f[i] * c[ch]
    return [solve(A, rhs[ch]) for ch in range(3)]


MQ = fit(True)
ML = fit(False)


def model(u, v, m=MQ, quad=True):
    f = feats(u, v, quad)
    return [sum(a * b for a, b in zip(m[ch], f)) for ch in range(3)]


def hexc(c):
    return '#%02X%02X%02X' % tuple(max(0, min(255, round(v))) for v in c)


corners = {k: hexc(model(u, v, ML, False)) for k, (u, v) in
           {'tl': (0, 0), 'tr': (1, 0), 'bl': (0, 1), 'br': (1, 1), 'c': (0.5, 0.5)}.items()}
print('degrade', corners)

# ---------------------------------------------------------------------------
# 3. Detourage de la toque et de la pastille
# ---------------------------------------------------------------------------
WHITE = (255, 255, 255)
GREEN = (0, 170, 103)
fg_cands = [WHITE, GREEN, (40, 210, 140)]


def matte(p, bg):
    best = None
    for f in fg_cands:
        d = [f[i] - bg[i] for i in range(3)]
        dd = sum(v * v for v in d)
        if dd < 1:
            continue
        a = sum((p[i] - bg[i]) * d[i] for i in range(3)) / dd
        a = max(0.0, min(1.0, a))
        res = sum((p[i] - bg[i] - a * d[i]) ** 2 for i in range(3))
        if best is None or res < best[0]:
            best = (res, a)
    a = best[1]
    if a < 0.18:
        return (0, 0, 0, 0)
    if a > 0.97:
        return (p[0], p[1], p[2], 255)
    c = [max(0, min(255, round(bg[i] + (p[i] - bg[i]) / a))) for i in range(3)]
    return (c[0], c[1], c[2], round(a * 255))


def inside_round(x, y, pad=5):
    r = radius + pad
    cx = min(max(x, r), S - 1 - r)
    cy = min(max(y, r), S - 1 - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= (radius - pad) ** 2 if (cx != x or cy != y) else True


art = Image.new('RGBA', (S, S), (0, 0, 0, 0))
ap = art.load()
for y in range(S):
    for x in range(S):
        X, Y = L + x, T + y
        if X > R or Y > B:
            continue
        if not inside_round(x, y):
            continue
        bg = model(x / S, y / S)
        ap[x, y] = matte(px[X, Y], bg)

# separation pastille / toque : composante connexe autour du centre de la pastille
alpha = [[ap[x, y][3] > 40 for x in range(S)] for y in range(S)]
# la pastille est le plus grand bloc vert dans le quart bas-droit
best = None
for y in range(int(S * 0.65), S):
    for x in range(int(S * 0.6), S):
        r, g, b, a = ap[x, y]
        if a > 200 and g > r + 60 and g > b + 30:
            best = (x, y)
            break
    if best:
        break
seen = set()
q = deque([best])
seen.add(best)
while q:
    x, y = q.popleft()
    for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
        if 0 <= nx < S and 0 <= ny < S and (nx, ny) not in seen and alpha[ny][nx]:
            seen.add((nx, ny))
            q.append((nx, ny))
# on elargit d'un pixel pour garder l'anticrenelage du bord
grown = set(seen)
for (x, y) in seen:
    for nx in range(x - 2, x + 3):
        for ny in range(y - 2, y + 3):
            if 0 <= nx < S and 0 <= ny < S:
                grown.add((nx, ny))
pill = Image.new('RGBA', (S, S), (0, 0, 0, 0))
pp = pill.load()
cap = art.copy()
cp = cap.load()
for (x, y) in grown:
    pp[x, y] = ap[x, y]
    cp[x, y] = (0, 0, 0, 0)
pb = pill.getbbox()
cb = cap.getbbox()
print('pastille', pb, 'toque', cb)

os.makedirs(OUT, exist_ok=True)

# tuile complete : coins arrondis anticrenelees (masque sur-echantillonne)
k = 4
mask = Image.new('L', (S * k, S * k), 0)
ImageDraw.Draw(mask).rounded_rectangle([0, 0, S * k - 1, S * k - 1], radius=radius * k, fill=255)
mask = mask.resize((S, S), Image.LANCZOS)
icon = im.crop((L, T, L + S, T + S)).convert('RGBA')
icon.putalpha(mask)
icon.save(os.path.join(OUT, 'icon.png'), optimize=True)
cap.save(os.path.join(OUT, 'cap.png'), optimize=True)
pill.crop(pb).save(os.path.join(OUT, 'ia_pill.png'), optimize=True)

# fond seul de la tuile (pour l'animation) : degrade modelise
bgimg = Image.new('RGBA', (S, S))
bp = bgimg.load()
for y in range(S):
    for x in range(S):
        c = model(x / S, y / S)
        bp[x, y] = tuple(max(0, min(255, round(v))) for v in c) + (255,)
bgimg.putalpha(mask)
bgimg.save(os.path.join(OUT, 'tile_bg.png'), optimize=True)

# ---------------------------------------------------------------------------
# 4. Nom + arc + slogan (fond blanc -> transparent)
# ---------------------------------------------------------------------------
wx0 = R + 20
wxs, wys = [], []
for y in range(0, H, 2):
    for x in range(wx0, W, 2):
        if min(px[x, y]) < 225:
            wxs.append(x)
            wys.append(y)
WL, WR, WT, WB = max(wx0, min(wxs) - 6), min(W - 1, max(wxs) + 6), max(0, min(wys) - 6), min(H - 1, max(wys) + 6)
print('nom', WL, WT, WR, WB)
word = im.crop((WL, WT, WR + 1, WB + 1))
ww, wh = word.size
wp = word.load()


def whiteish(c):
    return min(c) > 236


ext = [[False] * ww for _ in range(wh)]
q = deque()
for x in range(ww):
    for y in (0, wh - 1):
        if whiteish(wp[x, y]) and not ext[y][x]:
            ext[y][x] = True
            q.append((x, y))
for y in range(wh):
    for x in (0, ww - 1):
        if whiteish(wp[x, y]) and not ext[y][x]:
            ext[y][x] = True
            q.append((x, y))
while q:
    x, y = q.popleft()
    for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
        if 0 <= nx < ww and 0 <= ny < wh and not ext[ny][nx] and whiteish(wp[nx, ny]):
            ext[ny][nx] = True
            q.append((nx, ny))

word_cands = [(29, 3, 126), (48, 37, 101), (1, 168, 104), (39, 2, 132)]
out = Image.new('RGBA', (ww, wh), (0, 0, 0, 0))
op = out.load()
for y in range(wh):
    for x in range(ww):
        p = wp[x, y]
        if ext[y][x]:
            continue
        near_ext = any(0 <= x + dx < ww and 0 <= y + dy < wh and ext[y + dy][x + dx]
                       for dx in (-1, 0, 1) for dy in (-1, 0, 1))
        if not near_ext and whiteish(p):
            op[x, y] = (255, 255, 255, 255)   # lettres blanches de la pastille
            continue
        best = None
        for f in word_cands:
            d = [f[i] - 255 for i in range(3)]
            dd = sum(v * v for v in d)
            a = sum((p[i] - 255) * d[i] for i in range(3)) / dd
            a = max(0.0, min(1.0, a))
            res = sum((p[i] - 255 - a * d[i]) ** 2 for i in range(3))
            if best is None or res < best[0]:
                best = (res, a)
        a = best[1]
        if a < 0.04:
            continue
        if a > 0.97 or not near_ext:
            op[x, y] = (p[0], p[1], p[2], 255)
        else:
            c = [max(0, min(255, round(255 + (p[i] - 255) / a))) for i in range(3)]
            op[x, y] = (c[0], c[1], c[2], round(a * 255))
out = out.crop(out.getbbox())
out.save(os.path.join(OUT, 'wordmark.png'), optimize=True)
print('wordmark', out.size)

json.dump({'gradient': corners, 'radius_ratio': radius / S, 'pill_box': [v / S for v in pb],
           'cap_box': [v / S for v in cb]}, open(os.path.join(OUT, 'brand.json'), 'w'), indent=1)

# ---------------------------------------------------------------------------
# 5. Icones Android
# ---------------------------------------------------------------------------
dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
for name, f in dens.items():
    d = os.path.join(RES, f'mipmap-{name}')
    os.makedirs(d, exist_ok=True)
    # icone historique (avant Android 8) : tuile complete
    n = round(48 * f)
    icon.resize((n, n), Image.LANCZOS).save(os.path.join(d, 'ic_launcher.png'), optimize=True)
    # icone adaptative : 108 dp ; la tuile d'origine occupe 60 dp au centre
    m = round(108 * f)
    inner = round(60 * f)
    off = (m - inner) // 2
    bgl = Image.new('RGBA', (m, m))
    bl = bgl.load()
    for y in range(m):
        for x in range(m):
            u, v = (x - off) / inner, (y - off) / inner
            c = model(min(1.0, max(0.0, u)), min(1.0, max(0.0, v)))
            bl[x, y] = tuple(max(0, min(255, round(cc))) for cc in c) + (255,)
    bgl.save(os.path.join(d, 'ic_launcher_background.png'), optimize=True)
    fgl = Image.new('RGBA', (m, m), (0, 0, 0, 0))
    fgl.alpha_composite(art.resize((inner, inner), Image.LANCZOS), (off, off))
    fgl.save(os.path.join(d, 'ic_launcher_foreground.png'), optimize=True)

anydpi = os.path.join(RES, 'mipmap-anydpi-v26')
os.makedirs(anydpi, exist_ok=True)
open(os.path.join(anydpi, 'ic_launcher.xml'), 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@mipmap/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '</adaptive-icon>\n')
print('icones Android ecrites')
