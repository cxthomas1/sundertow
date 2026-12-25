"""Signal tools for all SUNDERTOW sound: sources, filters, shaping, rooms, meters, files. 44.1 kHz, float64 inside."""
import ctypes, os, subprocess, wave, hashlib
import numpy as np
from scipy import signal, ndimage

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "out", "audio")
CACHE = os.path.join(OUT, "cache")
os.makedirs(CACHE, exist_ok=True)

# ---------------------------------------------------------------- C kernels
def _load():
    src = os.path.join(HERE, "kernels.c")
    so = os.path.join(CACHE, "k_" + hashlib.md5(open(src, "rb").read()).hexdigest()[:10] + ".so")
    if not os.path.exists(so):
        tmp = so + ".%d" % os.getpid()
        subprocess.check_call(["gcc", "-O3", "-ffast-math", "-march=native", "-shared", "-fPIC", "-o", tmp, src, "-lm"])
        os.replace(tmp, so)
    return ctypes.CDLL(so)
_C = _load()
_D, _I, _L, _P = ctypes.c_double, ctypes.c_int, ctypes.c_long, ctypes.POINTER(ctypes.c_double)
def _p(a): return a.ctypes.data_as(_P)
def _arr(v, n): return np.ascontiguousarray(np.broadcast_to(np.asarray(v, float), (n,)), dtype=float).copy()

def svf(x, fc, q=0.8, mode="lp"):
    n = len(x); x = _arr(x, n); f = _arr(fc, n); qq = _arr(q, n); y = np.empty(n)
    _C.svf(_p(x), _p(f), _p(qq), _D(SR), _I({"lp": 0, "bp": 1, "hp": 2}[mode]), _p(y), _L(n)); return y
def blown(f0, p, g, ph, s):
    n = len(p); f0 = _arr(f0, n); p = _arr(p, n); g = _arr(g, len(g)); ph = _arr(ph, len(g)); y = np.empty(n)
    _C.blown(_p(f0), _p(p), _p(g), _p(ph), _I(len(g)), _D(s), _D(SR), _p(y), _L(n)); return y
def string(x, f0, loss, bright):
    n = len(x); x = _arr(x, n); f0 = _arr(f0, n); l = _arr(loss, n); b = _arr(bright, n); y = np.empty(n)
    _C.string_(_p(x), _p(f0), _p(l), _p(b), _D(SR), _p(y), _L(n)); return y
def vdelay(x, d):
    n = len(x); x = _arr(x, n); d = _arr(d, n); y = np.empty(n); _C.vdelay(_p(x), _p(d), _p(y), _L(n)); return y
def comp_gain(det, thr, ratio=3.0, att=0.005, rel=0.12, knee=6.0):
    n = len(det); d = _arr(det, n); g = np.empty(n)
    _C.comp(_p(d), _D(thr), _D(ratio), _D(knee), _D(att), _D(rel), _D(SR), _p(g), _L(n)); return g

# ---------------------------------------------------------------- small helpers
def db(x): return 10.0 ** (np.asarray(x) / 20.0)
def todb(x): return 20 * np.log10(np.abs(x) + 1e-12)
def t_(d): return np.arange(int(round(d * SR))) / SR
def hz(m): return 440.0 * 2 ** ((np.asarray(m, float) - 69) / 12)
def lerp(a, b, p): return a + (b - a) * p
def norm(x): return x / (np.abs(x).max() + 1e-12)
def st(x): return np.stack([x, x], 1) if x.ndim == 1 else x
def pan(x, p):
    """equal-power pan of a mono signal, p -1..1"""
    a = (p + 1) * np.pi / 4; return np.stack([x * np.cos(a), x * np.sin(a)], 1) * 1.0
def add(dst, src, at, g=1.0):
    """mix src into dst at a sample position (clipped to dst)"""
    i = int(round(at)); s = 0
    if i < 0: s = -i; i = 0
    n = min(len(src) - s, len(dst) - i)
    if n > 0: dst[i:i + n] += g * src[s:s + n]
def fade(x, a=0.0, r=0.01):
    x = x.copy(); na, nr = int(a * SR), min(len(x), int(r * SR))
    e = np.ones(len(x))
    if na: e[:na] = 0.5 - 0.5 * np.cos(np.pi * np.arange(na) / na)
    if nr: e[-nr:] *= 0.5 + 0.5 * np.cos(np.pi * np.arange(1, nr + 1) / nr)
    return x * (e if x.ndim == 1 else e[:, None])

# ---------------------------------------------------------------- static filters (causal biquads)
def rbj(kind, f0, Q=0.7071, gain=0.0):
    w = 2 * np.pi * min(f0, SR * .49) / SR; c, s = np.cos(w), np.sin(w); al = s / (2 * Q); A = 10 ** (gain / 40)
    if kind == "lp": b = [(1 - c) / 2, 1 - c, (1 - c) / 2]; a = [1 + al, -2 * c, 1 - al]
    elif kind == "hp": b = [(1 + c) / 2, -(1 + c), (1 + c) / 2]; a = [1 + al, -2 * c, 1 - al]
    elif kind == "bp": b = [al, 0, -al]; a = [1 + al, -2 * c, 1 - al]
    elif kind == "no": b = [1, -2 * c, 1]; a = [1 + al, -2 * c, 1 - al]
    elif kind == "pk": b = [1 + al * A, -2 * c, 1 - al * A]; a = [1 + al / A, -2 * c, 1 - al / A]
    elif kind == "ls":
        q = 2 * np.sqrt(A) * al
        b = [A * ((A + 1) - (A - 1) * c + q), 2 * A * ((A - 1) - (A + 1) * c), A * ((A + 1) - (A - 1) * c - q)]
        a = [(A + 1) + (A - 1) * c + q, -2 * ((A - 1) + (A + 1) * c), (A + 1) + (A - 1) * c - q]
    elif kind == "hs":
        q = 2 * np.sqrt(A) * al
        b = [A * ((A + 1) + (A - 1) * c + q), -2 * A * ((A - 1) + (A + 1) * c), A * ((A + 1) + (A - 1) * c - q)]
        a = [(A + 1) - (A - 1) * c + q, 2 * ((A - 1) - (A + 1) * c), (A + 1) - (A - 1) * c - q]
    b = np.array(b) / a[0]; a = np.array(a) / a[0]; return np.concatenate([b, a])
def filt(x, *specs):
    """filt(x, ('hp', 80), ('pk', 3000, 1.2, 4))"""
    return signal.sosfilt(np.array([rbj(*s) for s in specs]), x, axis=0)

# ---------------------------------------------------------------- sources
def noise(rng, d, slope=0.0):
    """slope in dB per octave: 0 white, -3 pink, -6 brown. RMS 0.25"""
    n = int(round(d * SR)); N = signal.fft.next_fast_len(max(n, 256)) if hasattr(signal, "fft") else max(n, 256)
    X = np.fft.rfft(rng.standard_normal(N)); f = np.fft.rfftfreq(N, 1 / SR); f[0] = f[1]
    y = np.fft.irfft(X * (np.maximum(f, 20) / 1000.0) ** (slope / 6.0206), N)[:n]
    return y / (np.sqrt(np.mean(y ** 2)) + 1e-12) * 0.25
def sweep(f, ph=0.0): return np.sin(ph + 2 * np.pi * np.cumsum(f) / SR)
def env(d, a, dec, hold=0.0):
    """linear attack, hold, exponential decay, and a fade over the last quarter so that no layer is ever cut off"""
    t = t_(d); e = np.minimum(t / max(a, 1e-5), 1.0) * np.exp(-np.maximum(t - a - hold, 0) / dec)
    return e * np.where(t > .75 * d, .5 + .5 * np.cos(np.pi * (t - .75 * d) / (.25 * d)), 1.0)
def fm(d, fc, ratio, idx, idx_dec):
    t = t_(d); return np.sin(2 * np.pi * fc * t + idx * np.exp(-t / idx_dec) * np.sin(2 * np.pi * fc * ratio * t))
def modes(rng, d, freqs, decs, amps, detune=0.0):
    """struck solid body: a set of decaying partials. detune > 0 splits every partial into a beating pair"""
    t = t_(d); y = np.zeros(len(t))
    for f, dd, a in zip(freqs, decs, amps):
        e = a * np.exp(-t / dd); ph = rng.uniform(0, 6.28)
        if detune: y += e * (np.sin(2 * np.pi * f * t + ph) + .7 * np.sin(2 * np.pi * f * (1 + detune) * t + ph + 1.3)) / 1.5
        else: y += e * np.sin(2 * np.pi * f * t + ph)
    return y
def saw(f, n, ph=0.0):
    f = np.broadcast_to(f, (n,)); dt = f / SR; p = (ph + np.cumsum(dt)) % 1.0; y = 2 * p - 1
    m = p < dt; q = p[m] / dt[m]; y[m] -= 2 * q - q * q - 1
    m = p > 1 - dt; q = (p[m] - 1) / dt[m]; y[m] -= q * q + 2 * q + 1
    return y
def drift(rng, n, rate=6.0, amt=1.0):
    """slow random movement, about rate Hz, standard deviation amt"""
    k = max(4, int(n / SR * rate) + 4); p = rng.standard_normal(k)
    return amt * np.interp(np.linspace(0, k - 1.001, n), np.arange(k), ndimage.gaussian_filter1d(p, .8, mode="nearest") * 1.5)

# ---------------------------------------------------------------- shaping
def upsample(x, os_): return signal.resample_poly(x, os_, 1, axis=0)
def sat(x, drive_db=6.0, bias=0.0, os_=4):
    """tanh drive, 4x oversampled. Full scale stays full scale"""
    g = db(drive_db); y = np.tanh(g * upsample(x, os_) + bias) - np.tanh(bias)
    return signal.resample_poly(y, 1, os_, axis=0)[:len(x)] / np.tanh(g)
def compress(x, thr, ratio=3.0, att=0.005, rel=0.12, makeup=0.0, side=None):
    det = np.abs(side if side is not None else x); det = det.max(1) if det.ndim > 1 else det
    g = comp_gain(det, thr, ratio, att, rel) * db(makeup); return x * (g[:, None] if x.ndim > 1 else g)
def limiter(x, ceil_db=-1.0, look=0.003, rel=0.08):
    c = db(ceil_db - 0.25); pk = np.abs(upsample(x, 4)); pk = pk.max(1) if pk.ndim > 1 else pk
    pk = pk[:len(x) * 4].reshape(-1, 4).max(1); g = np.minimum(1.0, c / np.maximum(pk, 1e-9)); L = int(look * SR) | 1
    sw = ndimage.minimum_filter1d(g, L, mode="constant", cval=1.0); y = np.empty(len(sw))
    sw = _arr(sw, len(sw)); _C.relsmooth(_p(sw), _D(np.exp(-1 / (rel * SR))), _p(y), _L(len(sw)))
    sm = np.minimum(ndimage.uniform_filter1d(y, L, mode="nearest"), 1.0)
    return x * (sm[:, None] if x.ndim > 1 else sm)

# ---------------------------------------------------------------- rooms
def make_ir(seed=1, d=0.6, rt_lo=0.5, rt_hi=0.18, pre=0.008, early=((.007, .5), (.013, .4), (.019, .33), (.029, .25)), lo=90, hi=11000):
    """made-up room: a few early walls, then noise whose top dies faster than its bottom. Different left and right"""
    rng = np.random.default_rng(seed); n = int(d * SR); t = np.arange(n) / SR; out = []
    for ch in range(2):
        y = np.zeros(n)
        for a, b, rt in ((lo, 450, rt_lo), (450, 2500, (rt_lo + rt_hi) / 2), (2500, hi, rt_hi)):
            y += filt(noise(rng, d), ("hp", a), ("lp", b)) * 10 ** (-3 * t / rt)
        k = int(pre * SR); y = np.concatenate([np.zeros(k), y * np.minimum(t / .012, 1)])[:n]
        for i, (dt, g) in enumerate(early): y[int((dt + 0.0011 * ch * (i + 1)) * SR)] += g
        out.append(y)
    ir = np.stack(out, 1); ir *= (np.linspace(1, 0, n) ** .5)[:, None]; return ir / np.sqrt((ir ** 2).sum(0).mean())
def convolve(x, ir):
    """stereo or mono in, stereo out, tail kept"""
    x = st(x); return signal.oaconvolve(x, ir, axes=0)

# ---------------------------------------------------------------- meters
def kweight(x):
    f0, G, Q = 1681.974450955533, 3.999843853973347, 0.7071752369554196; K = np.tan(np.pi * f0 / SR); Vh = 10 ** (G / 20); Vb = Vh ** 0.4996667741545416
    a0 = 1 + K / Q + K * K; s1 = [(Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0, 1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0]
    f0, Q = 38.13547087602444, 0.5003270373238773; K = np.tan(np.pi * f0 / SR); a0 = 1 + K / Q + K * K
    s2 = [1, -2, 1, 1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0]
    return signal.sosfilt(np.array([s1, s2]), x, axis=0)
def lufs(x, block=0.4):
    """(integrated, max momentary). A mono file counts as played on both speakers"""
    x = st(x); y = kweight(x); B = int(block * SR); y = np.concatenate([y, np.zeros((max(0, B - len(y)), 2))])
    c = np.concatenate([np.zeros((1, 2)), np.cumsum(y ** 2, 0)]); s = np.arange(0, len(y) - B + 1, max(1, B // 4))
    z = ((c[s + B] - c[s]) / B).sum(1); L = -0.691 + 10 * np.log10(z + 1e-15); g = L > -70
    if not g.any(): return -99.0, float(L.max())
    r = -0.691 + 10 * np.log10(z[g].mean()) - 10; g &= L > r
    return float(-0.691 + 10 * np.log10(z[g].mean())), float(L.max())
def truepeak(x): return float(todb(np.abs(upsample(x, 4)).max()))

# ---------------------------------------------------------------- files
def write_wav(path, x, seed=0):
    x = x[:, None] if x.ndim == 1 else x; rng = np.random.default_rng(seed)
    d = (rng.random(x.shape) - rng.random(x.shape)) / 32768
    y = np.clip(np.round((x + d) * 32767), -32768, 32767).astype("<i2")
    with wave.open(path, "wb") as w: w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes(y.tobytes())
def read_wav(path):
    with wave.open(path) as w: a = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, w.getnchannels()) / 32768.0; assert w.getframerate() == SR
    return a[:, 0] if a.shape[1] == 1 else a
