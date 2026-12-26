"""The landing deck of The Ice Road as a real hull: plates with bevels and gaps, light channel, dark band, shells, light well, halo. Then two bakes: shade in the seams, and the warm light the light lines throw on everything near them.
/opt/blender/venv/bin/python3 deck.py <work folder> [bake size, 0 = none] [samples]     -> deck.glb, small.glb and <name>_bake.exr
All numbers in u, x right, y up, z towards the eye; 1 u = 0.1 Godot units. Ledges at x +-80, top at y 0. The side platform is built around 0,0 and used three times."""
import bpy, bmesh, sys, os, time, math, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from common import *
OUT = sys.argv[1]; SIZE = int(sys.argv[2]) if len(sys.argv) > 2 else 0; SPP = int(sys.argv[3]) if len(sys.argv) > 3 else 64; t0 = time.time(); rng = np.random.default_rng(4)
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; MATS = {}
def mat(name, col=(.5, .5, .5), glow=0):
    if name not in MATS:
        m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = .8
        if glow: b.inputs['Base Color'].default_value = (0, 0, 0, 1); b.inputs['Emission Color'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = glow
        MATS[name] = m
    return MATS[name]
WARMC = tuple(lin('#ffbf63')); mat('ceramic', (.82, .82, .84)); mat('graphite', (.10, .10, .13)); mat('steel', (.55, .52, .50)); mat('seal', (.03, .03, .04)); mat('slate', (.07, .075, .10)); mat('glow', WARMC, 14); mat('core', WARMC, 16); mat('window', WARMC, 5)
PARTS = []
V = lambda p: (p[0] * .1, -p[2] * .1, p[1] * .1)
def add(verts, faces, m, bevel=0, seg=2, shade=None, smooth=True, angle=32):
    """One solid piece. shade: 0..1, how light this plate is among its neighbours."""
    me = bpy.data.meshes.new('p'); me.from_pydata([V(v) for v in verts], [], faces); bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('p', me); sc.collection.objects.link(o); me.materials.append(MATS[m]); bpy.context.view_layer.objects.active = o; o.select_set(True)
    if bevel: b = o.modifiers.new('b', 'BEVEL'); b.width = bevel * .1; b.segments = seg; b.limit_method = 'ANGLE'; b.angle_limit = angle * D; b.miter_outer = 'MITER_ARC'; b.use_clamp_overlap = True; bpy.ops.object.modifier_apply(modifier='b')
    me = o.data; me.polygons.foreach_set('use_smooth', [smooth] * len(me.polygons))
    if smooth: bpy.ops.object.shade_smooth_by_angle(angle=40 * D)
    if bevel: w = o.modifiers.new('w', 'WEIGHTED_NORMAL'); w.weight = 60; w.keep_sharp = True; bpy.ops.object.modifier_apply(modifier='w')
    s = rng.uniform(0, 1) if shade is None else shade; r = rng.uniform(0, 1); a = me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER'); a.data.foreach_set('color', np.tile(np.array([s, r, 0, 1], np.float32), len(me.loops))); o.select_set(False); PARTS.append(o); return o
def prism(poly, y0, y1, m, bevel=.2, **k):      # poly: (x, z) going round
    n = len(poly); add([(x, y1, z) for x, z in poly] + [(x, y0, z) for x, z in poly], [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)], m, bevel, **k)
def box(x0, x1, y0, y1, z0, z1, m, bevel=.1, **k): prism([(x0, z0), (x1, z0), (x1, z1), (x0, z1)], y0, y1, m, bevel, **k)
def loft(rows, m, bevel=0, closed=True, caps=True, **k):      # rows of points; closed: every row is a ring
    n = len(rows[0]); v = [p for r in rows for p in r]; f = []
    for i in range(len(rows) - 1):
        for j in range(n if closed else n - 1): a, b = i * n + j, i * n + (j + 1) % n; f.append((a, b, b + n, a + n))
    if caps and closed: f += [tuple(range(n)), tuple(range((len(rows) - 1) * n, len(rows) * n))]
    return add(v, f, m, bevel, **k)
def clip(poly, nx, nz, c):      # keeps nx x + nz z <= c
    out = []
    for i, p in enumerate(poly):
        q = poly[(i + 1) % len(poly)]; a = nx * p[0] + nz * p[1] - c; b = nx * q[0] + nz * q[1] - c
        if a <= 0: out.append(p)
        if a * b < 0: t = a / (a - b); out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
    return out
def inset(poly, d):
    n = len(poly); ar = sum(poly[i][0] * poly[(i + 1) % n][1] - poly[(i + 1) % n][0] * poly[i][1] for i in range(n)); s = 1 if ar > 0 else -1; L = []; out = []
    for i in range(n): p, q = np.array(poly[i]), np.array(poly[(i + 1) % n]); e = (q - p) / np.linalg.norm(q - p); nn = np.array([-e[1], e[0]]) * s; L.append((nn, nn @ p + d))
    for i in range(n): (a, c), (b, e) = L[i - 1], L[i]; out.append(tuple(np.linalg.solve(np.array([a, b]), [c, e])))
    return out
def cells(poly, lines_x, slant=0.0):      # upright cuts: x + slant z = c
    out = []; b = [-1e4, *lines_x, 1e4]
    for i in range(len(b) - 1):
        q = clip(clip(poly, 1, slant, b[i + 1]), -1, -slant, -b[i])
        if len(q) > 2: out.append(q)
    return out
def cut(rows, cuts, gap, m, bevel, **k):      # a closed body, cut upright into pieces along x
    n = len(rows[0]); v = [V(p) for r in rows for p in r]; f = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(rows) - 1) for j in range(n)] + [tuple(range(n)), tuple(range((len(rows) - 1) * n, len(rows) * n))]
    b = [-1e3, *cuts, 1e3]
    for i in range(len(b) - 1):
        bm = bmesh.new(); vs = [bm.verts.new(p) for p in v]; [bm.faces.new([vs[a] for a in q]) for q in f]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        for x, sgn in ((b[i] + gap / 2, -1), (b[i + 1] - gap / 2, 1)):
            r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(x * .1, 0, 0), plane_no=(sgn, 0, 0), clear_outer=True); e = [g for g in r['geom_cut'] if isinstance(g, bmesh.types.BMEdge)]
            if e: bmesh.ops.contextual_create(bm, geom=e)
        bm.verts.index_update(); vv = [(p.co.x * 10, p.co.z * 10, -p.co.y * 10) for p in bm.verts]; ff = [tuple(q.index for q in g.verts) for g in bm.faces]; bm.free(); add(vv, ff, m, bevel, **k)
def path_strip(path, y0, y1, th, m, **k):      # a flat band along an open path in the plane, standing upright
    P = [np.array(p, float) for p in path]; nrm = []
    for i in range(len(P)):
        a = P[i] - P[i - 1] if i else P[1] - P[0]; b = P[i + 1] - P[i] if i < len(P) - 1 else a; a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); n = np.array([-a[1] - b[1], a[0] + b[0]]); n /= np.linalg.norm(n); nrm.append(n / max(.4, n @ np.array([-a[1], a[0]])))
    return loft([[(p[0], y1, p[1]), (p[0], y0, p[1]), (p[0] - n[0] * th, y0, p[1] - n[1] * th), (p[0] - n[0] * th, y1, p[1] - n[1] * th)] for p, n in zip(P, nrm)], m, **k)

def slab(half, zf, corner, zs, zb, cornerb, zsb, plan, band, light, cuts, bev, thick, more=()):
    """Field of plates, channel of light, dark band. Outline: front corners, sides, back corners."""
    T = [(-half, zs), (-half + corner, zf), (half - corner, zf), (half, zs), (half, zsb), (half - cornerb, zb), (-half + cornerb, zb), (-half, zsb)]
    for (z1, z0, xs, sl) in plan:
        row = clip(clip(T, 0, 1, z1), 0, -1, -z0)
        for c in cells(row, xs, sl): prism(inset(c, .13), -thick, 0, 'ceramic', bev, seg=2)
    prism(inset(T, .55), -thick - .5, -.22, 'seal', 0)
    front = [T[7], T[0], T[1], T[2], T[3], T[4], T[5], T[6], T[7]]; y1 = -thick - .06; y2 = y1 - light
    o = path_strip([(x, z) for x, z in inset(T, .30)[7:] + inset(T, .30)], y2 - .05, y1 + .05, .5, 'glow', smooth=False); across(o, lambda x, y, z: (y - y2) / (y1 - y2))
    prism(inset(T, .9), y2 - 1.0, y1 + .02, 'seal', 0)
    a = [(0.02, y2 - .06), (-.10, y2 - .42), (.55 * band * .12 + .1, y2 - band * .62), (band * .62, y2 - band)]
    rows = [[(x, y, z) for x, z in inset(T, d)] for d, y in [(1.6, y2 - .06)] + a + [(band * .62 + 2.0, y2 - band)]]; cut(rows, sorted([*cuts, *more]), .26, 'graphite', .12)
    path_strip(inset(T, -.10)[7:] + inset(T, -.10)[:4], y2 - .52, y2 - .34, .35, 'steel', bevel=.03, seg=1)      # a bright rail under the light
    for x in cuts:      # clamps that carry the channel of light
        for z in (zf,): box(x - .55, x + .55, y2 - .5, y1 + .16, z - 1.2, z + .16, 'graphite', .10, seg=1)
    return T, y2

def lamp(x0, x1, y, h, z, rake):      # a long lamp in a frame, set into the dark band. rake: how far the band leans in per u of height
    f = .22; add([(x0 - f, y + h / 2 + f, z(y + h / 2 + f) + .10), (x1 + f, y + h / 2 + f, z(y + h / 2 + f) + .10), (x1 + f, y - h / 2 - f, z(y - h / 2 - f) + .10), (x0 - f, y - h / 2 - f, z(y - h / 2 - f) + .10)] + [(x0 - f, y + h / 2 + f, z(y) - .6), (x1 + f, y + h / 2 + f, z(y) - .6), (x1 + f, y - h / 2 - f, z(y) - .6), (x0 - f, y - h / 2 - f, z(y) - .6)], [(0, 1, 2, 3), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0), (4, 7, 6, 5)], 'steel', .06, seg=1)
    n = max(1, round((x1 - x0) / 1.5)); w = (x1 - x0) / n
    for i in range(n): a = x0 + i * w + .09; b = x0 + (i + 1) * w - .09; o = add([(a, y + h / 2, z(y + h / 2) + .13), (b, y + h / 2, z(y + h / 2) + .13), (b, y - h / 2, z(y - h / 2) + .13), (a, y - h / 2, z(y - h / 2) + .13)], [(0, 1, 2, 3)], 'window', 0, smooth=False); across(o, lambda X, Y, Z: (Y - y) / h + .5)      # single cells of light

def spire(y0, half, deep, neck, zc, depth, cutrow, rows_c, rows_g, well, sc_, thick, res=1.0):
    """The body: two hollow sides that run into one point. Dark inside, light shells outside, a well of light in front."""
    X = lambda t: half * (1 - t) ** 3.2 + neck * (1 - t) ** .9 * t ** .35 if t < 1 else 0.; Y = lambda t: y0 - deep * t ** 1.55; Z = lambda t: depth * (1 - t) ** .72
    def S(t, a, off=0.):      # a: 0 right, 90 front, 180 left, 270 back
        c, s = math.cos(a), math.sin(a); e = .80; x = X(t) * math.copysign(abs(c) ** e, c); z = Z(t) * math.copysign(abs(s) ** e, s); n = np.array([c * max(Z(t), .3), 0, s * max(X(t), .3)]); n /= np.linalg.norm(n) + 1e-9; dy = -.55 - .3 * (1 - t); n = np.array([n[0] * .8, dy, n[2] * .8]); n /= np.linalg.norm(n); return np.array([x, Y(t), zc + z]) + n * off
    ts = [1 - (1 - i / 26) ** 1.15 for i in range(26)] + [.995]; loft([[tuple(S(t, j / 36 * 2 * math.pi)) for j in range(36)] for t in ts], 'graphite', 0, shade=.3)
    def shell(ta, tb, a, b, m, nt, na, gap=.30, off=thick, bev=.16):
        La = np.linalg.norm(S((ta + tb) / 2, a) - S((ta + tb) / 2, b)) + 1e-6; Lt = np.linalg.norm(S(ta, (a + b) / 2) - S(tb, (a + b) / 2)) + 1e-6; da = gap / 2 / La * (b - a); dt = gap / 2 / Lt * (tb - ta); a, b = a + da, b - da; ta, tb = ta + dt, tb - dt
        g = lambda o: [[tuple(S(ta + (tb - ta) * i / nt, a + (b - a) * j / na, o)) for j in range(na + 1)] for i in range(nt + 1)]; top, bot = g(off), g(.02); w = na + 1; N = (nt + 1) * w; v = [p for r in top for p in r] + [p for r in bot for p in r]; f = []
        for i in range(nt):
            for j in range(na): q = i * w + j; f += [(q, q + 1, q + w + 1, q + w), (N + q, N + q + w, N + q + w + 1, N + q + 1)]
        for i in range(nt): q = i * w; f += [(q, q + w, N + q + w, N + q), (q + na, N + q + na, N + q + w + na, q + w + na)]
        for j in range(na): q = nt * w; f += [(j, N + j, N + j + 1, j + 1), (q + j, q + j + 1, N + q + j + 1, N + q + j)]
        add(v, f, m, bev, seg=2, angle=50)
    R = math.pi / 180; front = 90 * R; op = well['open'] * R
    side = [(-32, 12), (12, 52), (52, 90 - well['open'])] if res > .8 else [(-30, 40), (40, 90 - well['open'])]
    for i in range(len(rows_c) - 1):
        for (a, b) in side:
            for m in (0, 1): p, q = (a * R, b * R) if m == 0 else (math.pi - b * R, math.pi - a * R); shell(rows_c[i], rows_c[i + 1], p, q, 'ceramic', max(3, int(9 * (rows_c[i + 1] - rows_c[i]) / .2 * res)), 6)
        shell(rows_c[i], rows_c[i + 1], 215 * R, 325 * R, 'ceramic', 4, 6)
    if res > .8:
        for i, (ta, tb) in enumerate(((.006, .055), (.055, .115), (.115, .20), (.20, .31))):
            for (a, b) in ((73, 86.5), (86.5, 93.5), (93.5, 107)): shell(ta, tb, a * R, b * R, 'graphite', 3, 5, off=thick * (.9 if a != 86.5 else .5))
    for i in range(len(rows_g) - 1):
        for (a, b) in ((-60, 25), (25, 90 - well['open'] * .8)):
            for m in (0, 1): p, q = (a * R, b * R) if m == 0 else (math.pi - b * R, math.pi - a * R); shell(rows_g[i], rows_g[i + 1], p, q, 'graphite', 5, 6, off=thick * .8)
    # the bright collar between white and dark, and two spars that run down beside the well
    tc = (rows_c[-1] + rows_g[0]) / 2; a0 = front + op * 1.0; q = [(.05, -.004), (thick * 1.25, -.004), (thick * 1.25, .004), (.05, .004)]
    o = loft([[tuple(S(tc + dt, a0 + (2 * math.pi - 2 * op) * j / 44, o_)) for o_, dt in q] for j in range(45)], 'glow', 0, smooth=False, shade=.5)
    for sg in (-1, 1):
        rows = []
        for t in np.concatenate([np.linspace(.012, well['t0'] - .1, 10)[:-1], np.linspace(well['t0'] - .10, .97, 60)]):
            a = front - sg * op * .86; c = S(t, a, 0); p = np.clip((t - well['t0']) / (well['t1'] - well['t0']), 0, 1)
            if t > well['t0'] and abs(c[0]) < math.sin((.014 + .972 * p ** .86) * math.pi) ** .75 * well['w'] + .35 * sc_: break      # it ends in the frame of the well
            w = .42 * sc_ * (1 - .55 * t) * min(1, .45 + t * 4); n = S(t, a, 1) - c; tg = np.array([1., 0, 0]); rows.append([tuple(c - tg * w), tuple(c - tg * w * .8 + n * (thick + .75 * sc_)), tuple(c + tg * w * .8 + n * (thick + .75 * sc_)), tuple(c + tg * w)])
        loft(rows, 'steel', .10 * sc_, seg=1)
    # the well: a pointed drop of light behind a frame
    W = lambda p: math.sin((.014 + .972 * p ** .86) * math.pi) ** .75 * well['w']; ps = .5 - .5 * np.cos(np.linspace(0, 1, 25) * math.pi); tt = [well['t0'] + (well['t1'] - well['t0']) * p for p in ps]; zf = lambda t: S(t, front, 0)
    v = []; f = []
    for t, p in zip(tt, ps):
        for k in range(-3, 4): c = zf(t); v.append((W(p) * k / 3, c[1], c[2] + .25 + .45 * sc_ * (1 - (k / 3) ** 2)))
    for i in range(24):
        for k in range(6): q = i * 7 + k; f.append((q, q + 1, q + 8, q + 7))
    o = add(v, f, 'core', 0, shade=1); co = o.data.color_attributes['Color']; val = np.zeros((len(o.data.loops), 4), np.float32)
    for li, l in enumerate(o.data.loops): k = l.vertex_index % 7 - 3; val[li] = (1 - abs(k) / 3, ps[l.vertex_index // 7], 0, 1)
    assert len(o.data.vertices) == 175; co.data.foreach_set('color', val.ravel())
    path = [(W(p), t) for p, t in zip(ps, tt)] + [(-W(p), t) for p, t in zip(ps[::-1], tt[::-1])]; rows = []
    for i, (x, t) in enumerate(path):
        c = zf(t); px_, pt = path[i - 1]; nx_, nt_ = path[(i + 1) % len(path)]; tg = np.array([nx_ - px_, Y(nt_) - Y(pt)]); tg /= np.linalg.norm(tg) + 1e-9; n = np.array([tg[1], -tg[0]]); n = n if n @ np.array([x, (.5 - (t - well['t0']) / (well['t1'] - well['t0'])) * .4]) >= 0 else -n; q = lambda o, z: (x + n[0] * o, c[1] + n[1] * o, c[2] + z); s = sc_; rows.append([q(-.10 * s, .2), q(-.02 * s, 1.0 * s), q(.55 * s, 1.15 * s), q(1.0 * s, .7 * s), q(1.1 * s, -.1)])
    rows.append(rows[0]); loft(rows, 'steel', 0, closed=False, caps=False)
    return S

def halo(x, y, z, r, tilt, w):
    P = lambda a, u, v: (x + (r + u * w) * math.cos(a), y + v * w - tilt * (r + u * w) * math.cos(a), z + (r + u * w) * math.sin(a)); T2 = 2 * math.pi
    def sweep(sec, a0, a1, n, m, bev=0, mark=None, **k):
        o = loft([[P(a0 + (a1 - a0) * i / n, u, v) for u, v in sec] for i in range(n + 1)], m, bev, **k)
        if mark:
            for i, v in enumerate(o.data.vertices): v.co = v.co
            across(o, lambda X, Y, Z: np.clip((Y - (y - tilt * (X - x))) / (.6 * w) + .5, 0, 1))
        return o
    up = [(-1.30, .26), (-1.30, .55), (-.75, .98), (.75, .98), (1.30, .55), (1.30, .26), (.9, .20), (-.9, .20)]; dn = [(u, -v) for u, v in up][::-1]
    for s in range(8):
        c = (s + .5) / 8 * T2; g = .020; a0, a1 = c + g, c + T2 / 8 - g; n = 14
        for sec in (up, dn): sweep(sec, a0, a1, n, 'ceramic', .10, seg=1)
        sweep([(-1.0, .3), (1.0, .3), (1.0, -.3), (-1.0, -.3)], a0 - .02, a1 + .02, n, 'glow', 0, smooth=False, mark=lambda i, j: (0., 1., 1., 0.)[j] if False else (1., 1., 0., 0.)[j])
        k = 1.28; sweep([(u * k, v * k) for u, v in up[:6]] + [(u * k, -v * k) for u, v in up[:6]][::-1], c - .024, c + .024, 2, 'graphite', .14, seg=1); sweep([(u * 1.36, v * 1.36) for u, v in up[1:5]] + [(u * 1.36, -v * 1.36) for u, v in up[1:5]][::-1], c - .006, c + .006, 1, 'steel', 0)

def across(o, f):      # COLOR.r of a light line = 0 at one edge .. 1 at the other, f(x, y, z) in u
    me = o.data; val = np.zeros((len(me.loops), 4), np.float32); val[:, 3] = 1
    for i, l in enumerate(me.loops): c = me.vertices[l.vertex_index].co; val[i, 0] = f(c.x * 10, c.z * 10, -c.y * 10)
    me.color_attributes['Color'].data.foreach_set('color', val.ravel())
def finish(name, tile=14.):
    bpy.ops.object.select_all(action='DESELECT')
    for o in PARTS: o.select_set(True)
    bpy.context.view_layer.objects.active = PARTS[0]; bpy.ops.object.join(); o = bpy.context.object; o.name = name; PARTS.clear(); tr = o.modifiers.new('t', 'TRIANGULATE'); tr.min_vertices = 4; bpy.ops.object.modifier_apply(modifier='t'); me = o.data
    # first set of coordinates: the surface pattern, laid on from the six sides in the size of the world; every plate starts somewhere else
    uv = me.uv_layers.new(name='UVMap'); n = len(me.loops); co = np.zeros(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3) * 10; vi = np.zeros(n, np.int32); me.loops.foreach_get('vertex_index', vi); pn = np.zeros(len(me.polygons) * 3, np.float32); me.polygons.foreach_get('normal', pn); pn = np.abs(pn.reshape(-1, 3)); lt = np.zeros(len(me.polygons), np.int32); me.polygons.foreach_get('loop_total', lt); ax = np.repeat(pn.argmax(1), lt); p = co[vi]; q = np.where((ax == 0)[:, None], p[:, [1, 2]], np.where((ax == 1)[:, None], p[:, [0, 2]], p[:, [0, 1]])) / tile
    cl = np.zeros(n * 4, np.float32); me.color_attributes['Color'].data.foreach_get('color', cl); cl = cl.reshape(-1, 4); q = q + np.floor(cl[:, 1:2] * 97) * np.array([.371, .617]); uv.data.foreach_set('uv', q.astype(np.float32).ravel())
    uv2 = me.uv_layers.new(name='Light'); me.uv_layers.active = uv2; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=60 * D, island_margin=.0014, area_weight=0, correct_aspect=False, scale_to_bounds=False); bpy.ops.object.mode_set(mode='OBJECT'); me.uv_layers.active = me.uv_layers['UVMap']; me.uv_layers['UVMap'].active_render = True
    print(name, 'triangles', sum(len(p.vertices) - 2 for p in me.polygons), 'vertices', len(me.vertices), round(time.time() - t0, 1), flush=True); return o

def bake(o, name, size):      # shade in full size; the warm light is soft, half the size and few bounces are enough
    sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 4; o.data.uv_layers.active = o.data.uv_layers['Light']; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.light_settings.distance = 2.2; w.node_tree.nodes['Background'].inputs[1].default_value = 0; sc.cycles.max_bounces = 2; sc.cycles.diffuse_bounces = 2
    for kind, sz, spp in (('AO', size, SPP), ('GLOW', size // 2, SPP * 2)):
        img = bpy.data.images.new(name + kind, sz, sz, alpha=True, float_buffer=True, is_data=True); img.generated_color = (0, 0, 0, 0)
        for m in o.data.materials: nt = m.node_tree; n = nt.nodes.get('bk') or nt.nodes.new('ShaderNodeTexImage'); n.name = 'bk'; n.image = img; nt.nodes.active = n
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; t = time.time(); sc.cycles.samples = spp
        if kind == 'AO': bpy.ops.object.bake(type='AO', margin=4)
        else: bpy.ops.object.bake(type='DIFFUSE', pass_filter={'DIRECT', 'INDIRECT'}, margin=4)
        a = np.zeros(sz * sz * 4, np.float32); img.pixels.foreach_get(a); np.save('%s/%s_%s.npy' % (OUT, name, kind), a.reshape(sz, sz, 4)[::-1, :, :3].astype(np.float16)); np.save('%s/%s_MASK%s.npy' % (OUT, name, kind), a.reshape(sz, sz, 4)[::-1, :, 3] > .5); print('bake', name, kind, round(time.time() - t, 1), flush=True)
    o.data.uv_layers.active = o.data.uv_layers['UVMap']
def save(o, name): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.export_scene.gltf(filepath='%s/%s.glb' % (OUT, name), use_selection=True, export_tangents=True, export_vertex_color='ACTIVE', export_materials='EXPORT', export_image_format='NONE'); print(name, os.path.getsize('%s/%s.glb' % (OUT, name)) // 1024, 'KB')

# ================================================================ the main deck
CUT = [-61, -46, -23.5, 23.5, 46, 61]
T, y2 = slab(80, 14, 5, 3, -36, 9, -22, [(14, 5.2, [-62, -40, -17, 17, 40, 62], -.55), (5.2, -14, [-66, -50, -26, 0, 26, 50, 66], 0), (-14, -36, [-58, -30, 30, 58], .4)], 3.5, .92, CUT, .16, .62, more=(-72, -33, 33, 72))
bz = lambda y: 14 - np.interp(-(y - y2), [0, .42, 3.5 * .62, 3.5], [-.02, .10, -.33, -2.17][0:4])
for s in (-1, 1):
    for a, b in ((63.2, 69.2), (57.6, 59.4), (36.5, 42.5), (12.0, 20.0)): lamp(min(s * a, s * b), max(s * a, s * b), y2 - 1.35, .62, lambda y: 14 + .1 - .43 * max(0, (-(y - y2) - .42)) / 1.75, 0)
E = [(31, 1.0, .00, .09, 'steel')]
def orbit(rx, rz, w, y0, y1, m, zc=-10, a0=0, a1=360, n=120): loft([[(rx * math.cos(a) + 0, y0, zc + rz * math.sin(a)), (rx * math.cos(a), y1, zc + rz * math.sin(a)), ((rx - w) * math.cos(a), y1, zc + (rz - w) * math.sin(a)), ((rx - w) * math.cos(a), y0, zc + (rz - w) * math.sin(a))] for a in np.linspace(a0 * D, a1 * D, n)], m, 0, shade=.5)
DISC = [(33.7 * math.cos(a), -10 + 16.2 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 72, endpoint=False)]
for c in cells(clip(DISC, 0, 1, -3.2), [-12.5, 12.5]) + cells(clip(clip(clip(DISC, 0, -1, 3.2), 1, 0, 29.6), -1, 0, 29.6), [-20, 0, 20]): prism(inset([p for i, p in enumerate(c) if np.hypot(p[0] - c[i - 1][0], p[1] - c[i - 1][1]) > .05], .10), -.3, .06, 'slate', .07, seg=1, shade=.5)
orbit(35, 17.5, 1.5, -.3, .05, 'steel', a0=-100, a1=80, n=70); orbit(35, 17.5, 1.5, -.3, .05, 'steel', a0=84, a1=256, n=70); orbit(34.45, 16.95, .40, -.3, .075, 'window', a0=-99, a1=79, n=70); orbit(34.45, 16.95, .40, -.3, .075, 'window', a0=85, a1=255, n=70)
S = spire(y2 - 3.45, 68, 23.0, 15, -9, 19, .55, [.004, .085, .19, .33, .45, .55], [.57, .72, .86, .985], dict(open=17, t0=.30, t1=.975, w=3.1), 1.0, .42)
halo(0, -15.5, -9, 43, .115, 1.05)
deck = finish('deck'); save(deck, 'deck')
if SIZE: bake(deck, 'deck', SIZE)
deck.hide_render = True
# ================================================================ a side platform, around 0,0
T, y2 = slab(19, 5.6, 1.8, 1.6, -13, 3.2, -8, [(5.6, -1.5, [-7, 7], -.5), (-1.5, -13, [-10, 10], .3)], 1.9, .78, [-8, 8], .13, .5)
spire(y2 - 1.85, 16.2, 7.0, 4.1, -3.4, 7.2, .55, [.01, .20, .40, .55], [.58, .78, .98], dict(open=19, t0=.26, t1=.97, w=1.0), .42, .24, res=.6)
small = finish('small'); save(small, 'small')
if SIZE: bake(small, 'small', SIZE // 2)
