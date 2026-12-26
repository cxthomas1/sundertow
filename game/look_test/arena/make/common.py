"""Numbers and small helpers shared by the scripts of the look-test arena.
FAR space: radii of the planet, eye at 0, x right, y up, -z ahead, lens 34 degrees, painted places in pixels of 1920 x 1080 (the same as art/props/arena_b/build.mjs)."""
import numpy as np, struct, zlib
F = 540 / np.tan(np.radians(17)); D = np.pi / 180
unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)
px = lambda x, y, t=1.: np.array([(x - 960) / F * t, (540 - y) / F * t, -t])
PD = 1 / np.sin(np.arctan(752 / F)); C = unit(px(1105, 640)) * PD
ROLL, LIFT = 11 * D, 6.6 * D; NRM = np.array([np.cos(LIFT) * np.sin(ROLL), np.cos(LIFT) * np.cos(ROLL), np.sin(LIFT)])
AX = unit(np.cross(NRM * [1, 1, -1], [0, 0, 1])); AZ = np.cross(NRM * [1, 1, -1], AX); AX = AX * [1, 1, -1]; AZ = AZ * [1, 1, -1]
STAR = unit(px(436, 250)); BURST = unit(px(1788, 158)); MOON = unit(px(158, 150)); RI, RO = 1.22, 3.6
SUN = unit([-.74, .44, .10])        # light on the planet: from the left, a little from the front, so that most of the disc is day and the right edge is night
lin = lambda h: np.array([((int(h[i:i+2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (1, 3, 5)], np.float32)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-6) ** (1 / 2.4) - .055)

def lanes(r):
    """The ring from the inside out: (cover 0..1, colour index 0 blue .. 1 pale) at the distance r. Fine lanes, three clear gaps."""
    r = np.asarray(r, float); rng = np.random.default_rng(12); n = 4096; x = np.linspace(RI, RO, n); f = np.zeros(n); g = np.zeros(n)
    for k, a in ((9, .34), (23, .34), (61, .30), (150, .20), (400, .12)): f += a * np.interp(x, np.linspace(RI, RO, k), rng.uniform(-1, 1, k)); g += a * np.interp(x, np.linspace(RI, RO, k), rng.uniform(-1, 1, k))
    c = .56 + .80 * f; bump = lambda a, b, w: 1 / (1 + np.exp(-(x - a) / w)) * 1 / (1 + np.exp((x - b) / w))
    c = c * (1 - .93 * bump(1.865, 1.945, .004)) * (1 - .75 * bump(2.36, 2.385, .002)) * (1 - .8 * bump(1.500, 1.535, .003)) * (1 - .85 * bump(1.655, 1.675, .002)) * (1 - .6 * bump(1.76, 1.772, .002)) * (.42 + .58 / (1 + np.exp(-(x - 1.40) / .02))); c *= 1 / (1 + np.exp((x - 3.45) / .03))
    return np.interp(r, x, np.clip(c, 0, 1), 0, 0), np.interp(r, x, np.clip(.5 + g, 0, 1))

def read_exr(path):
    """Scan line EXR, one or many parts, no or ZIP compression -> {channel: array}."""
    b = open(path, 'rb').read(); multi = b[5] & 0x10; p = 8; parts = []; res = {}
    def z(p): e = b.index(b'\0', p); return b[p:e].decode(), e + 1
    while True:
        h = {'ch': [], 'comp': 0}; n, p = z(p)
        if not n: break
        while n:
            t, p = z(p); s = struct.unpack_from('<i', b, p)[0]; p += 4; v = b[p:p + s]; p += s
            if n == 'channels':
                q = 0
                while v[q]: e = v.index(b'\0', q); h['ch'].append((v[q:e].decode(), struct.unpack_from('<i', v, e + 1)[0])); q = e + 17
            elif n == 'compression': h['comp'] = v[0]
            elif n == 'dataWindow': h['win'] = struct.unpack('<4i', v)
            n, p = z(p)
        parts.append(h)
        if not multi: break
    for h in parts:
        x0, y0, x1, y1 = h['win']; w, hh = x1 - x0 + 1, y1 - y0 + 1; h['rows'] = {0: 1, 2: 1, 3: 16}[h['comp']]; n = (hh + h['rows'] - 1) // h['rows']; h['offs'] = struct.unpack_from('<%dQ' % n, b, p); p += 8 * n
    size = {1: 2, 2: 4, 0: 4}; dt = {1: '<f2', 2: '<f4', 0: '<u4'}
    for h in parts:
        x0, y0, x1, y1 = h['win']; w, hh = x1 - x0 + 1, y1 - y0 + 1; line = sum(size[t] * w for _, t in h['ch']); out = {c: np.zeros((hh, w), np.float32) for c, _ in h['ch']}
        for o in h['offs']:
            o += 4 if multi else 0; y, s = struct.unpack_from('<ii', b, o); y -= y0; d = b[o + 8:o + 8 + s]; nr = min(h['rows'], hh - y)
            if h['comp'] and s < line * nr:
                a = np.frombuffer(zlib.decompress(d), np.uint8).astype(np.int64).copy(); a[1:] -= 128; a = (np.cumsum(a) & 255).astype(np.uint8); m = (len(a) + 1) // 2; r = np.empty_like(a); r[0::2] = a[:m]; r[1::2] = a[m:]; d = r.tobytes()
            q = 0
            for j in range(nr):
                for c, t in h['ch']: out[c][y + j] = np.frombuffer(d, dt[t], w, q); q += size[t] * w
        res.update(out)
    return res

def write_hdr(path, img):
    """Radiance picture (float RGB, linear), flat, no run lengths."""
    h, w, _ = img.shape; m = np.maximum(img.max(-1), 1e-32); fr, e = np.frexp(m); k = fr * 256 / m; o = np.concatenate([np.clip(img * k[..., None], 0, 255), (e + 128)[..., None]], -1).astype(np.uint8); o[m < 1e-30] = 0
    open(path, 'wb').write(b'#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y %d +X %d\n' % (h, w) + o.tobytes())

def denoise(img, work):
    """Takes the grain of a render with few samples out of a picture (H, W, 3, linear light). Uses the denoiser that is part of Blender (Open Image Denoise, Apache 2.0)."""
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; h, w = img.shape[:2]; a = np.ones((h, w, 4), np.float32); a[..., :3] = img; im = bpy.data.images.new('n', w, h, float_buffer=True, alpha=True, is_data=True); im.pixels.foreach_set(a.ravel()); im.update()
    t = bpy.data.node_groups.new('c', 'CompositorNodeTree'); t.interface.new_socket('Image', in_out='OUTPUT', socket_type='NodeSocketColor'); i = t.nodes.new('CompositorNodeImage'); i.image = im; d = t.nodes.new('CompositorNodeDenoise'); o = t.nodes.new('NodeGroupOutput'); t.links.new(i.outputs[0], d.inputs[0]); t.links.new(d.outputs[0], o.inputs[0]); sc.compositing_node_group = t; sc.render.use_compositing = True
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; r = sc.render; r.engine = 'CYCLES'; sc.cycles.samples = 1; sc.cycles.device = r.compositor_device = r.compositor_denoise_device = 'CPU'; r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.image_settings.file_format = 'OPEN_EXR'; r.image_settings.color_depth = '32'; r.filepath = work + '/denoised.exr'; bpy.ops.render.render(write_still=True)
    q = bpy.data.images.load(r.filepath); b = np.zeros(w * h * 4, np.float32); q.pixels.foreach_get(b); return b.reshape(h, w, 4)[..., :3]
