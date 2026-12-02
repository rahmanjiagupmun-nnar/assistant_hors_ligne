"""Genere les animations Lottie de MboaPrepa IA (assets/lottie/).

Usage (depuis mobile/) : python3 tools/make_lottie.py

- splash_logo.json  : la toque tombe et se pose, la pastille « IA » apparait.
- onb_offline.json  : une page de cahier Seyes s'ecrit, sans connexion.
- onb_coef.json     : les coefficients montent, la matiere prioritaire ressort.
- onb_confidence.json : une reponse s'ecrit, l'indicateur de confiance se remplit.
- success.json      : anneau de reussite, coche, eclats discrets.
"""
import base64, json, math, os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'assets/lottie')
FR = 60


def col(h, a=1.0):
    h = h.lstrip('#')
    return [round(int(h[i:i + 2], 16) / 255, 4) for i in (0, 2, 4)] + [a]


VIOLET = col('#4B0FD0')
VIOLET_DEEP = col('#1D037E')
VIOLET_MID = col('#6A2CF0')
VIOLET_LIGHT = col('#A88BFA')
VIOLET_SOFT = col('#DCD2FB')
GREEN = col('#00AA67')
GREEN_BRIGHT = col('#2BD98C')
AMBER = col('#E0A33A')
WHITE = col('#FFFFFF')
INK = col('#17141F')
LINE = col('#E4E1EE')
LINE_SOFT = col('#EFEDF5')
MARGIN = col('#F08AA6')


def st(v):
    return {'a': 0, 'k': v}


EASE = (0.25, 0.0, 0.2, 1.0)        # depart franc, arrivee douce
EASE_IO = (0.6, 0.0, 0.3, 1.0)


def anim(keys, ease=EASE):
    """keys : [(frame, valeur)] ; valeur scalaire ou liste."""
    out = []
    for i, (t, v) in enumerate(keys):
        val = v if isinstance(v, list) else [v]
        kf = {'t': t, 's': val}
        if i < len(keys) - 1:
            n = len(val)
            kf['o'] = {'x': [ease[0]] * n, 'y': [ease[1]] * n}
            kf['i'] = {'x': [ease[2]] * n, 'y': [ease[3]] * n}
        out.append(kf)
    return {'a': 1, 'k': out}


def tr(p=(0, 0), a=(0, 0), s=(100, 100), r=0, o=100):
    def v(x):
        return x if isinstance(x, dict) else st(list(x) if isinstance(x, tuple) else x)
    return {'ty': 'tr', 'p': v(p), 'a': v(a), 's': v(s), 'r': v(r), 'o': v(o),
            'sk': st(0), 'sa': st(0), 'nm': 'transform'}


def rect(w, h, r, p=(0, 0), size=None):
    return {'ty': 'rc', 'd': 1, 's': size or st([w, h]), 'p': st(list(p)), 'r': st(r), 'nm': 'rect'}


def ellipse(w, h, p=(0, 0)):
    return {'ty': 'el', 'd': 1, 's': st([w, h]), 'p': st(list(p)), 'nm': 'ellipse'}


def path(vs, ins=None, outs=None, closed=True):
    n = len(vs)
    return {'ty': 'sh', 'nm': 'path', 'ks': st({
        'v': [list(v) for v in vs],
        'i': [list(x) for x in (ins or [(0, 0)] * n)],
        'o': [list(x) for x in (outs or [(0, 0)] * n)],
        'c': closed})}


def fill(c, o=100, rule=1):
    return {'ty': 'fl', 'c': st(c) if not isinstance(c, dict) else c, 'o': st(o) if not isinstance(o, dict) else o,
            'r': rule, 'nm': 'fill'}


def stroke(c, w, o=100, cap=2):
    return {'ty': 'st', 'c': st(c), 'o': st(o) if not isinstance(o, dict) else o, 'w': st(w), 'lc': cap, 'lj': 2,
            'ml': 4, 'nm': 'stroke'}


def trim(end, start=None):
    return {'ty': 'tm', 's': start or st(0), 'e': end, 'o': st(0), 'm': 1, 'nm': 'trim'}


def group(name, items, transform=None):
    return {'ty': 'gr', 'nm': name, 'it': items + [transform or tr()]}


def ks(p=(0, 0), a=(0, 0), s=None, r=None, o=None):
    def v(x, default):
        if x is None:
            return st(default)
        return x if isinstance(x, dict) else st(x)
    pp = p if isinstance(p, dict) else st([p[0], p[1], 0])
    return {'o': v(o, 100), 'r': v(r, 0), 'p': pp, 'a': st([a[0], a[1], 0]), 's': v(s, [100, 100, 100])}


def layer(ind, name, shapes, transform, op, ip=0):
    return {'ddd': 0, 'ind': ind, 'ty': 4, 'nm': name, 'sr': 1, 'ks': transform, 'ao': 0,
            'shapes': shapes, 'ip': ip, 'op': op, 'st': 0, 'bm': 0}


def comp(name, w, h, op, layers):
    return {'v': '5.7.4', 'fr': FR, 'ip': 0, 'op': op, 'w': w, 'h': h, 'nm': name, 'ddd': 0, 'assets': [],
            'layers': layers}


def save(name, data):
    p = os.path.join(OUT, name)
    with open(p, 'w') as f:
        json.dump(data, f, separators=(',', ':'))
    print(name, os.path.getsize(p), 'octets')


# ---------------------------------------------------------------------------
# Toque (glyphe Boxicons « bxs-graduation », boite 24 x 24)
# ---------------------------------------------------------------------------
CAP_TOP = path([(2, 7), (2, 8), (13, 12), (22, 8), (22, 7), (11, 4)])
CAP_BASE = path(
    [(4, 11), (4, 15.267), (13, 19.001), (20, 15.534), (20.037, 15.266), (20.037, 11), (13, 14), (8, 12.333),
     (8, 15.546), (7, 15.182), (7, 12)],
    ins=[(0, 0), (0, 0), (-4.999, 0.159), (-0.414, 1.495), (0, 0.09), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0)],
    outs=[(0, 0), (0, 1.621), (4, -0.126), (0.024, -0.089), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0)],
)


def cap_group(color, scale, center):
    return group('toque', [CAP_TOP, CAP_BASE, fill(color)],
                 tr(p=center, a=(12, 11.5), s=(scale * 100, scale * 100)))


def ia_letters(h):
    """Lettres « IA » en formes pleines, hauteur h, centrees sur (0, 0)."""
    k = h / 18
    i_bar = rect(5.2 * k, 18 * k, 0.6 * k, p=(-8.6 * k, 0))
    a_outer = path([(-1.6 * k, 9 * k), (4.2 * k, -9 * k), (9.0 * k, -9 * k), (14.8 * k, 9 * k), (10.2 * k, 9 * k),
                    (9.0 * k, 5.2 * k), (4.2 * k, 5.2 * k), (3.0 * k, 9 * k)])
    a_hole = path([(5.2 * k, 1.6 * k), (6.6 * k, -3.8 * k), (8.0 * k, 1.6 * k)])
    return [group('I', [i_bar, fill(WHITE)], tr(p=(-2.4 * k, 0))),
            group('A', [a_outer, a_hole, fill(WHITE, rule=2)], tr(p=(-2.4 * k, 0)))]


def ia_pill_group(h, ring):
    w = h * 1.86
    return group('pastille', ia_letters(h * 0.42) + [
        group('fond', [rect(w, h, h / 2), fill(GREEN), stroke(ring, h * 0.12)]),
    ])


# ---------------------------------------------------------------------------
# 1. Splash : la tuile apparait, la toque tombe et se pose, la pastille « IA »
#    surgit. Images extraites du logo officiel (assets/brand).
# ---------------------------------------------------------------------------
BRAND = os.path.join(ROOT, 'assets/brand')


def img_asset(aid, name, scale=1.0):
    im = Image.open(os.path.join(BRAND, name)).convert('RGBA')
    if scale != 1.0:
        im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    import io
    buf = io.BytesIO()
    im.save(buf, 'PNG', optimize=True)
    return {'id': aid, 'w': im.width, 'h': im.height, 'u': '', 'p': 'data:image/png;base64,' +
            base64.b64encode(buf.getvalue()).decode(), 'e': 1}, im.size


def img_layer(ind, name, ref, size, transform, op):
    return {'ddd': 0, 'ind': ind, 'ty': 2, 'nm': name, 'refId': ref, 'sr': 1, 'ks': transform, 'ao': 0,
            'ip': 0, 'op': op, 'st': 0, 'bm': 0}


def make_splash():
    brand = json.load(open(os.path.join(BRAND, 'brand.json')))
    sc = 0.75                                   # tuile de 407 px -> ~305 px
    tile, (tw, th) = img_asset('tile', 'tile_bg.png', sc)
    cap, (cw, ch) = img_asset('cap', 'cap.png', sc)
    pill, (pw, ph) = img_asset('pill', 'ia_pill.png', sc)
    W = H = 360
    OP = 70
    cx, cy = W / 2, H / 2
    x0, y0 = cx - tw / 2, cy - th / 2
    pb = brand['pill_box']
    pcx = x0 + (pb[0] + pb[2]) / 2 * tw
    pcy = y0 + (pb[1] + pb[3]) / 2 * th
    layers = [
        img_layer(1, 'IA', 'pill', (pw, ph), ks(
            p=(pcx, pcy), a=(pw / 2, ph / 2),
            s=anim([(0, [0, 0, 100]), (38, [0, 0, 100]), (48, [116, 116, 100]), (55, [95, 95, 100]), (61, [100, 100, 100])]),
            r=anim([(0, -10), (38, -10), (50, 3), (60, 0)])), OP),
        img_layer(2, 'toque', 'cap', (cw, ch), ks(
            p=anim([(0, [cx, cy - 90, 0]), (14, [cx, cy - 90, 0]), (32, [cx, cy + 5, 0]), (39, [cx, cy - 2, 0]), (45, [cx, cy, 0])]),
            a=(cw / 2, ch / 2),
            r=anim([(0, -14), (14, -14), (32, 3), (41, -1), (47, 0)]),
            s=anim([(0, [80, 80, 100]), (14, [80, 80, 100]), (32, [102, 98, 100]), (40, [99, 101, 100]), (46, [100, 100, 100])]),
            o=anim([(0, 0), (14, 0), (22, 100)])), OP),
        img_layer(3, 'tuile', 'tile', (tw, th), ks(
            p=(cx, cy), a=(tw / 2, th / 2),
            s=anim([(0, [62, 62, 100]), (16, [104, 104, 100]), (24, [99, 99, 100]), (30, [100, 100, 100])]),
            r=anim([(0, -6), (18, 1), (28, 0)]),
            o=anim([(0, 0), (8, 100)])), OP),
    ]
    data = comp('MboaPrepa - ouverture', W, H, OP, layers)
    data['assets'] = [pill, cap, tile]
    save('splash_logo.json', data)


# ---------------------------------------------------------------------------
# 2. Onboarding : page de cahier qui s'ecrit, sans connexion.
# ---------------------------------------------------------------------------
def wifi_slash(color, bg):
    # point + deux arcs (beziers) + barre oblique
    def arc(r):
        k = 0.5523 * r
        # demi-cercle superieur tronque (de -50° a -130°) approxime par un arc de cercle
        a0, a1 = math.radians(-135), math.radians(-45)
        p0 = (r * math.cos(a0), r * math.sin(a0))
        p3 = (r * math.cos(a1), r * math.sin(a1))
        alpha = (a1 - a0)
        t = 4 / 3 * math.tan(alpha / 4) * r
        c1 = (p0[0] - t * math.sin(a0), p0[1] + t * math.cos(a0))
        c2 = (p3[0] + t * math.sin(a1), p3[1] - t * math.cos(a1))
        return path([p0, p3], ins=[(0, 0), (c2[0] - p3[0], c2[1] - p3[1])],
                    outs=[(c1[0] - p0[0], c1[1] - p0[1]), (0, 0)], closed=False)
    items = [
        group('barre', [path([(-11, -11), (11, 11)], closed=False), stroke(color, 3.4)]),
        group('arcs', [arc(14), arc(8.5), stroke(color, 3)], tr(p=(0, 7))),
        group('point', [ellipse(4.6, 4.6, (0, 6)), fill(color)]),
        group('fond', [ellipse(46, 46), fill(bg)]),
    ]
    return items


def make_offline():
    W, H, OP = 320, 240, 210
    px, py, pw, ph = 160, 124, 196, 168   # page
    layers = []
    # coche finale
    check = layer(1, 'coche', [
        group('trait', [path([(-7, 0.5), (-2, 5.5), (8, -5.5)], closed=False),
                        trim(anim([(0, 0), (132, 0), (146, 100)])), stroke(WHITE, 3.6)]),
        group('disque', [ellipse(38, 38), fill(GREEN)]),
    ], ks(p=(px + pw / 2 - 6, py + ph / 2 - 8),
          s=anim([(0, [0, 0, 100]), (124, [0, 0, 100]), (134, [116, 116, 100]), (142, [100, 100, 100]),
                  (190, [100, 100, 100]), (200, [0, 0, 100])])), OP)
    layers.append(check)
    # pastille « sans connexion »
    badge = layer(2, 'sans-connexion', wifi_slash(WHITE, INK), ks(
        p=(px + pw / 2 - 4, py - ph / 2 + 6),
        s=anim([(0, [0, 0, 100]), (8, [0, 0, 100]), (20, [112, 112, 100]), (28, [100, 100, 100]),
                (190, [100, 100, 100]), (200, [0, 0, 100])])), OP)
    layers.append(badge)
    # lignes d'ecriture (violet), tracees l'une apres l'autre
    writing = []
    rows = [(0.86, 26), (0.64, 50), (0.78, 74), (0.5, 98)]
    left = px - pw / 2 + 40
    for n, (frac, y0) in enumerate(rows):
        x1 = left + (pw - 62) * frac
        t0 = 26 + n * 24
        # petit trace ondule facon ecriture manuscrite
        pts, ins, outs = [], [], []
        steps = 6
        for k in range(steps + 1):
            x = left + (x1 - left) * k / steps
            y = py - ph / 2 + y0 + (1.6 if k % 2 else -1.6)
            pts.append((x, y))
            dx = (x1 - left) / steps / 3
            ins.append((-dx, 0))
            outs.append((dx, 0))
        writing.append(group(f'ligne {n}', [
            path(pts, ins, outs, closed=False),
            trim(anim([(0, 0), (t0, 0), (t0 + 22, 100), (190, 100), (200, 0)])),
            stroke(VIOLET_MID if n == 0 else VIOLET, 3.2),
        ]))
    layers.append(layer(3, 'ecriture', writing, ks(), OP))
    # page : reglure Seyes + marge rose
    rules = []
    top = py - ph / 2
    for k in range(1, 14):
        y = top + k * 8
        rules.append(group(f'r{k}', [path([(px - pw / 2 + 12, y), (px + pw / 2 - 12, y)], closed=False),
                                     stroke(LINE if k % 3 == 0 else LINE_SOFT, 1.2 if k % 3 == 0 else 1)]))
    rules.append(group('marge', [path([(left - 12, top + 10), (left - 12, top + ph - 10)], closed=False),
                                 stroke(MARGIN, 1.6, o=80)]))
    page = [group('reglure', rules),
            group('page', [rect(pw, ph, 18, p=(px, py)), fill(WHITE), stroke(LINE, 1.5)])]
    layers.append(layer(4, 'page', page, ks(
        s=anim([(0, [96, 96, 100]), (14, [100, 100, 100])]), o=anim([(0, 0), (10, 100)])), OP))
    # page arriere (profondeur)
    layers.append(layer(5, 'page arriere', [
        group('p', [rect(pw, ph, 18, p=(px + 12, py + 10)), fill(col('#EEEAF8'))])], ks(), OP))
    save('onb_offline.json', comp('MboaPrepa - hors ligne', W, H, OP, layers))


# ---------------------------------------------------------------------------
# 3. Onboarding : les coefficients montent ; la matiere prioritaire ressort.
# ---------------------------------------------------------------------------
def make_coef():
    W, H, OP = 320, 240, 210
    base_y = 196
    coefs = [7, 4, 4, 3, 2, 2, 1]
    bw, gap = 26, 12
    x0 = 160 - (len(coefs) * bw + (len(coefs) - 1) * gap) / 2 + bw / 2
    unit = 19
    layers = []
    # repere au-dessus de la premiere barre
    top1 = base_y - coefs[0] * unit
    layers.append(layer(1, 'repere', [
        group('pointe', [path([(-6, 0), (6, 0), (0, 7)]), fill(VIOLET)], tr(p=(0, 15))),
        group('etiquette', [rect(46, 26, 13), fill(VIOLET)]),
        group('x7', [path([(-12, -5), (-4, 5)], closed=False), path([(-4, -5), (-12, 5)], closed=False),
                     path([(1, -5), (11, -5), (4, 6)], closed=False), stroke(WHITE, 2.6)]),
    ], ks(p=(x0, top1 - 26),
          s=anim([(0, [0, 0, 100]), (86, [0, 0, 100]), (96, [112, 112, 100]), (104, [100, 100, 100]),
                  (188, [100, 100, 100]), (198, [0, 0, 100])])), OP))
    bars = []
    for n, c in enumerate(coefs):
        h = c * unit
        t0 = 12 + n * 9
        size = anim([(0, [bw, 0.1]), (t0, [bw, 0.1]), (t0 + 34, [bw, h]), (188, [bw, h]), (200, [bw, 0.1])])
        color = VIOLET if n == 0 else (VIOLET_LIGHT if n < 3 else VIOLET_SOFT)
        x = x0 + n * (bw + gap)
        # rectangle ancre en bas : on anime la taille et on decale la position de -h/2
        pos = anim([(0, [x, base_y, 0]), (t0, [x, base_y, 0]), (t0 + 34, [x, base_y - h / 2, 0]),
                    (188, [x, base_y - h / 2, 0]), (200, [x, base_y, 0])])
        bars.append(group(f'barre {n}', [{'ty': 'rc', 'd': 1, 's': size, 'p': st([0, 0]), 'r': st(7), 'nm': 'r'},
                                         fill(color)], {'ty': 'tr', 'p': pos, 'a': st([0, 0]), 's': st([100, 100]),
                                                         'r': st(0), 'o': st(100), 'sk': st(0), 'sa': st(0)}))
    layers.append(layer(2, 'barres', bars, ks(), OP))
    # ligne de base + lignes de grille
    grid = [group('base', [path([(36, base_y + 1), (284, base_y + 1)], closed=False), stroke(LINE, 2)])]
    for k in range(1, 4):
        y = base_y - k * 2 * unit
        grid.append(group(f'g{k}', [path([(36, y), (284, y)], closed=False), stroke(LINE_SOFT, 1.2)]))
    layers.append(layer(3, 'grille', grid, ks(o=anim([(0, 0), (12, 100)])), OP))
    save('onb_coef.json', comp('MboaPrepa - coefficients', W, H, OP, layers))


# ---------------------------------------------------------------------------
# 4. Onboarding : la reponse s'ecrit, l'indicateur de confiance se remplit.
# ---------------------------------------------------------------------------
def make_confidence():
    W, H, OP = 320, 240, 220
    cx, cy, cw, chh = 160, 122, 228, 150
    left = cx - cw / 2 + 22
    layers = []
    # badge bouclier/coche en fin de sequence
    layers.append(layer(1, 'verifie', [
        group('coche', [path([(-6, 0.5), (-1.5, 5), (7, -4.5)], closed=False),
                        trim(anim([(0, 0), (150, 0), (162, 100)])), stroke(WHITE, 3.4)]),
        group('disque', [ellipse(36, 36), fill(GREEN)]),
    ], ks(p=(cx + cw / 2 - 10, cy - chh / 2 + 4),
          s=anim([(0, [0, 0, 100]), (142, [0, 0, 100]), (152, [116, 116, 100]), (160, [100, 100, 100]),
                  (200, [100, 100, 100]), (210, [0, 0, 100])])), OP))
    # segments de confiance
    segs = []
    sw, sg = 40, 6
    sy = cy + chh / 2 - 30
    for n in range(3):
        t0 = 96 + n * 16
        x = left + n * (sw + sg) + sw / 2
        segs.append(group(f'plein {n}', [
            {'ty': 'rc', 'd': 1, 's': anim([(0, [0.1, 8]), (t0, [0.1, 8]), (t0 + 14, [sw, 8]), (200, [sw, 8]), (210, [0.1, 8])]),
             'p': st([0, 0]), 'r': st(4), 'nm': 'r'}, fill(GREEN)],
            {'ty': 'tr', 'p': anim([(0, [x - sw / 2, sy, 0]), (t0, [x - sw / 2, sy, 0]), (t0 + 14, [x, sy, 0]),
                                    (200, [x, sy, 0]), (210, [x - sw / 2, sy, 0])]),
             'a': st([0, 0]), 's': st([100, 100]), 'r': st(0), 'o': st(100), 'sk': st(0), 'sa': st(0)}))
        segs.append(group(f'piste {n}', [rect(sw, 8, 4, p=(x, sy)), fill(LINE)]))
    layers.append(layer(2, 'confiance', segs, ks(), OP))
    # lignes de texte de la reponse
    lines = []
    for n, frac in enumerate([0.92, 0.8, 0.86, 0.48]):
        y = cy - chh / 2 + 34 + n * 18
        x1 = left + (cw - 44) * frac
        t0 = 18 + n * 16
        lines.append(group(f'l{n}', [path([(left, y), (x1, y)], closed=False),
                                     trim(anim([(0, 0), (t0, 0), (t0 + 18, 100), (200, 100), (210, 0)])),
                                     stroke(col('#CFCADB'), 7, cap=2)]))
    layers.append(layer(3, 'texte', lines, ks(), OP))
    # carte
    card = [group('logo', [rect(26, 26, 7), fill(VIOLET)], tr(p=(left + 2, cy - chh / 2 - 2))),
            group('carte', [rect(cw, chh, 20, p=(cx, cy)), fill(WHITE), stroke(LINE, 1.5)])]
    layers.append(layer(4, 'carte', card, ks(
        s=anim([(0, [96, 96, 100]), (14, [100, 100, 100])]), o=anim([(0, 0), (10, 100)])), OP))
    # bulle de question (au dos)
    layers.append(layer(5, 'question', [
        group('q', [rect(120, 34, 17, p=(cx + 70, cy - chh / 2 - 26)), fill(VIOLET)]),
        group('t', [path([(cx + 30, cy - chh / 2 - 26), (cx + 104, cy - chh / 2 - 26)], closed=False),
                    stroke(col('#B9A5F5'), 6)]),
    ], ks(o=anim([(0, 0), (6, 100)])), OP))
    save('onb_confidence.json', comp('MboaPrepa - confiance', W, H, OP, layers))


# ---------------------------------------------------------------------------
# 5. Reussite : anneau qui se ferme, coche, eclats discrets.
# ---------------------------------------------------------------------------
def make_success():
    W = H = 200
    OP = 90
    c = (100, 100)
    layers = []
    layers.append(layer(1, 'coche', [
        group('trait', [path([(-17, 1), (-5, 13), (19, -12)], closed=False),
                        trim(anim([(0, 0), (22, 0), (38, 100)])), stroke(WHITE, 8)]),
    ], ks(p=c), OP))
    layers.append(layer(2, 'disque', [group('d', [ellipse(98, 98), fill(GREEN)])], ks(
        p=c, s=anim([(0, [0, 0, 100]), (14, [0, 0, 100]), (26, [110, 110, 100]), (34, [100, 100, 100])])), OP))
    layers.append(layer(3, 'anneau', [group('a', [ellipse(132, 132), trim(anim([(0, 0), (24, 100)], ease=EASE_IO)),
                                                  stroke(col('#BBF0CF'), 6)])], ks(p=c, r=-90), OP))
    # eclats
    sparks = []
    colors = [VIOLET, GREEN_BRIGHT, AMBER, VIOLET_LIGHT]
    for n in range(10):
        a = math.radians(n * 36 + 8)
        r0, r1 = 70, 92
        p0 = [c[0] + r0 * math.cos(a), c[1] + r0 * math.sin(a), 0]
        p1 = [c[0] + r1 * math.cos(a), c[1] + r1 * math.sin(a), 0]
        sparks.append(layer(4 + n, f'eclat {n}', [group('e', [rect(5, 11, 2.5), fill(colors[n % 4])])], ks(
            p=anim([(0, p0), (26, p0), (50, p1)]),
            r=math.degrees(a) + 90,
            s=anim([(0, [0, 0, 100]), (26, [0, 0, 100]), (32, [100, 100, 100]), (50, [60, 60, 100])]),
            o=anim([(0, 100), (40, 100), (56, 0)]),
        ), OP))
    layers.extend(sparks)
    save('success.json', comp('MboaPrepa - reussite', W, H, OP, layers))


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    make_splash()
    make_offline()
    make_coef()
    make_confidence()
    make_success()
