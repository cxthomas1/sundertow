"""Arena B, above the rings: everything that is far away (space, star, moons, planet, ring), ray by ray.
sky(w, h, ss) -> float array h x w x 3 (0..1, sRGB). The picture is measured in 1920 x 1080 px whatever the size. Seen by the match it stays put on the screen: it is far away."""
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates

def hx(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16)/255 for i in (0, 2, 4)], np.float32)
def unit(v): v = np.array(v, float); return v/np.linalg.norm(v)
def mix(a, b, t): t = np.asarray(t, np.float32); return a + (b-a)*(t[..., None] if np.ndim(t) else t)
def step(x, e, w): return np.clip((x-e)/w + .5, 0, 1)                      # hard edge, one pixel soft
_noise = {}
def noise(u, v, sx, sy, seed):
    """Wrapping noise 0..1 sampled at u, v (1 = one repeat). sx, sy = softness in 1/512 of a repeat along u and v."""
    k = (sx, sy, seed)
    if k not in _noise:
        a = gaussian_filter(np.random.default_rng(seed).standard_normal((512, 512)), (sy, sx), mode='wrap'); r = a.argsort(None).argsort().reshape(a.shape)/a.size; _noise[k] = r.astype(np.float32)
    return map_coordinates(_noise[k], [np.asarray(v)*512, np.asarray(u)*512], order=1, mode='grid-wrap')

# ---- where things are. Camera at 0, x right, y up, z forward. Planet radius = 1.
FOV = 34.0; F = 540/np.tan(np.radians(FOV/2))
def ray(px, py): return unit(((px-960)/F, (540-py)/F, 1))
P_AT = (1105, 640); P_R = 752                                              # the planet on the screen
PD = 1/np.sin(np.arctan(P_R/F)); C = ray(*P_AT)*PD
ROLL, LIFT = np.radians(11), np.radians(6.6)                               # the ring rises to the left; how far we look down on it
_n = np.array([0, np.cos(LIFT), -np.sin(LIFT)]); NRM = np.array([_n[0]*np.cos(ROLL)+_n[1]*np.sin(ROLL), -_n[0]*np.sin(ROLL)+_n[1]*np.cos(ROLL), _n[2]])
AX = unit(np.cross(NRM, (0, 0, 1))); AZ = np.cross(NRM, AX)                # the two directions inside the ring plane
STAR = (436, 250)                                                          # the rising star on the screen
SUN = unit((-.80, .30, .42))                                               # light that comes from it: from behind on the left
GLOW = unit((-.60, .47, -.64))                                             # the afterglow of the burst hypergiant behind our back: lights the face of the planet
RI, RO = 1.22, 3.4

# ---- colours
SPACE_HI, SPACE_LO, SPACE_WARM = hx('#0a0f3c'), hx('#171a66'), hx('#4a2f9a')
# bands from south to north: upper edge as sine of the latitude, colour in the light, colour in the shade
BANDS = [(-.60, '#b9a6e2', '#2c1b58'), (-.40, '#c6a5dc', '#332060'), (-.27, '#b7a8e4', '#2c1b58'), (-.08, '#dba6c4', '#372467'), (.10, '#cda2d2', '#332060'),
         (.20, '#e19f8d', '#3d2a6c'), (.34, '#df9ca6', '#302062'), (.41, '#aeb0e6', '#251b5c'), (.52, '#a3abe6', '#221957'), (.615, '#f6d6b6', '#463273'),
         (.70, '#93407c', '#22134c'), (.755, '#6f2c70', '#1b0f42'), (.83, '#a9558a', '#28174f'), (.89, '#5c2468', '#170d3c'), (1.1, '#42195a', '#120a33')]

def bands(sn, lon, px):
    """Colour of the clouds: flat bands, torn edges, rows of curls where two winds meet."""
    sn = sn.copy(); u = lon/(2*np.pi)
    # curls: turn the picture round a few centres
    rng = np.random.default_rng(12)
    for s0, count, rr, turn in ((.645, 21, .046, 3.4), (.755, 16, .044, -3.4), (.86, 11, .045, 3.0), (.37, 9, .022, 1.5)):
        for i in range(count):
            l0 = (i + rng.uniform(-.22, .22))*2*np.pi/count; q = rr*rng.uniform(.75, 1.2); wide = 1.75
            dl = (lon-l0+np.pi) % (2*np.pi) - np.pi; ds = sn-s0; d2 = (dl/wide)**2 + ds**2; m = d2 < (3*q)**2
            if m.any(): a = turn*np.exp(-d2[m]/(q*q)); sn[m] = s0 + ds[m]*np.cos(a) + dl[m]/wide*np.sin(a)
    t = sn + .030*(noise(u*3, sn*.9, 16, 7, 1)-.5) + .012*(noise(u*7, sn*2, 12, 4, 2)-.5)
    day = np.empty(sn.shape+(3,), np.float32); shade = day.copy(); day[:] = hx(BANDS[0][1]); shade[:] = hx(BANDS[0][2])
    for (e, _, _), (_, d, s) in zip(BANDS[:-1], BANDS[1:]):
        k = step(t, e, px*1.3); day = mix(day, hx(d), k); shade = mix(shade, hx(s), k)
        # a thin light thread along the edge
        w = .0042; th = np.clip(1-np.abs(t-e-w)/(w*.8), 0, 1)*step(noise(u*4, sn, 14, 3, 5), .42, .2); day = mix(day, hx('#fff0e2'), th*.75)
    st = noise(u*1.6, sn*1.5, 44, 3.4, 3); day = mix(day, day*np.array([.968, .945, .975], np.float32), step(st, .68, .03)); day = mix(day, np.minimum(day*1.03, 1), step(-st, -.24, .03))
    return day, shade, t

LANES = None
def lanes():
    """The ring from inside to outside: 4096 steps of colour and cover (how much of what is behind it is hidden)."""
    global LANES
    if LANES is not None: return LANES
    rng = np.random.default_rng(5); n = 4096; r = np.linspace(RI, RO, n); col = np.zeros((n, 3), np.float32); cov = np.zeros(n, np.float32)
    zones = [(1.22, 1.335, .34, ['#b9bff0', '#cfc4ee'], .040), (1.335, 1.355, .04, ['#2a2c7c'], .03), (1.355, 1.62, 1, ['#d5eefb', '#b6dff5', '#ecf9ff', '#9fd3f0', '#f3e6ee'], .050), (1.62, 1.86, 1, ['#eefaff', '#c4e6f8', '#dff2fd', '#a9d8f2'], .075),
             (1.86, 1.935, .10, ['#23256f'], .04), (1.935, 2.22, 1, ['#bfe4f7', '#8fcdee', '#d9f1fc', '#a5d6f0'], .070), (2.22, 2.245, .06, ['#23256f'], .03), (2.245, 3.4, 1, ['#d3effb', '#a8daf2', '#eefaff', '#86c6ea', '#c2e6f7'], .110)]
    for a, b, c, cols, wid in zones:
        x = a; j = 0
        while x < b:
            y = min(b, x + wid*rng.uniform(.25, 1.6)); m = (r >= x) & (r < y); col[m] = hx(cols[(j + rng.integers(0, 2)) % len(cols)]); cov[m] = c if c < .2 else np.clip(c*rng.uniform(.82, 1.1), 0, 1); x = y; j += 1
    # hairlines
    for _ in range(18):
        a = rng.uniform(1.42, 3.3); m = (r > a) & (r < a+rng.uniform(.0015, .0045)); col[m] = hx('#5a86cf') if rng.random() < .6 else hx('#ffffff'); cov[m] = np.maximum(cov[m], .8)
    col = gaussian_filter(col, (.8, 0)); cov = gaussian_filter(cov, .8); LANES = (col, cov); return LANES

def sky(w=1920, h=1080, ss=2, parts=None):
    W, H = w*ss, h*ss; k = 1080/H; x0 = 960-W*k/2; out = np.empty((h, w, 3), np.float32); rows = 120*ss
    for y0 in range(0, H, rows):
        y1 = min(H, y0+rows); py, px = np.mgrid[y0:y1, 0:W].astype(np.float32); a = _strip((px+.5)*k+x0, (py+.5)*k, k, parts)
        out[y0//ss:y1//ss] = a.reshape((y1-y0)//ss, ss, w, ss, 3).mean((1, 3))
    return out

def _strip(px, py, k, parts):
    dx, dy = (px-960)/F, (540-py)/F; L = np.sqrt(dx*dx+dy*dy+1); D = np.stack([dx/L, dy/L, 1/L], -1); wpx = k/F       # one pixel as an angle
    # ---- space
    sd = np.hypot(px-STAR[0], py-STAR[1]); img = mix(SPACE_HI, SPACE_LO, np.clip((py-0)/700, 0, 1)); img = mix(img, SPACE_WARM, .85*np.exp(-sd/330))
    img = _stars(img, px, py)
    img = _moon(img, px, py, k, (1846, 86), 26, 7, (-.92, .1, -.12)); img = _moon(img, px, py, k, (158, 150), 78, 3, (.78, -.36, -.22))
    # ---- light round the star: flat discs, drawn
    img = mix(img, hx('#d879b8'), .62*np.exp(-(sd/150)**1.3)); img = mix(img, hx('#ffb98c'), .8*np.exp(-(sd/78)**2)); img = mix(img, hx('#ffe6b8'), .85*np.exp(-np.maximum(sd-34, 0)/13))
    # ---- planet
    b = D@C; miss2 = PD*PD-b*b; hit = miss2 < 1; edge = np.sqrt(np.maximum(miss2, 0))-1                               # edge: height of the ray over the clouds
    ang = np.arctan2(-(py-P_AT[1]), px-P_AT[0]); sa = np.arctan2(-(STAR[1]-P_AT[1]), STAR[0]-P_AT[0]); near = np.exp(-(np.angle(np.exp(1j*(ang-sa)))/.62)**2).astype(np.float32)   # 1 on the edge next to the star
    air = mix(hx('#58b8ff'), hx('#ffd2a0'), near*.9); img = mix(img, air, np.clip(np.exp(-np.maximum(edge, 0)/(.018+.030*near))*(.36+.55*near), 0, 1)); img = mix(img, mix(hx('#bfeaff'), hx('#fff6e0'), near), np.clip(1-(edge-.0030-.0045*near)/(k/P_R*1.5), 0, 1)*(edge > 0)*(.85+.15*near))
    img = mix(img, hx('#ffffff'), step(-sd, -34, 2*k))
    m = hit; T = np.where(hit, b-np.sqrt(np.maximum(1-miss2, 0)), 1e9)
    if m.any():
        N = D[m]*T[m][:, None]-C; mu = -(N*D[m]).sum(-1); sn = (N@NRM).astype(np.float32); lon = np.arctan2(N@AZ, N@AX).astype(np.float32); u = lon/(2*np.pi)
        pw = wpx*PD/np.maximum(np.sqrt(1-sn*sn)*.6+.4, .3)
        day, shade, t = bands(sn, lon, pw); wob = .055*(noise(u*1.5, sn*.8, 30, 16, 8)-.5)
        g = N@GLOW; col = day; col = mix(col, col*np.array([.90, .80, .945], np.float32), 0*g); col = mix(col, hx('#b0607f'), step(-(g+wob), -.052, .008)); col = mix(col, shade, step(-(g+wob), -.020, .008)); col = mix(col, shade*np.array([.62, .60, .74], np.float32), step(-(g+wob), .10, .008))
        s = N@SUN; col = mix(col, mix(col, hx('#ffdcb0'), .42), step(s+wob*.5, .43, .010)); col = mix(col, hx('#fff0d4'), step(s+wob*.4, .67, .010)*.75)       # the morning side
        rim = np.clip(1-mu/.20, 0, 1)**2; ne = near[m]; lit = np.clip(g*1.6+.5, .25, 1); col = mix(col, mix(hx('#8fdcff'), hx('#fff3d8'), ne), rim*.80*np.maximum(lit, ne)); img[m] = col
    # ---- ring
    dn = D@NRM; Cn = C@NRM; t = np.where(np.abs(dn) > 1e-5, Cn/np.where(np.abs(dn) > 1e-5, dn, 1), -1); q = D*t[..., None]-C; r = np.sqrt((q*q).sum(-1)); m = (t > 0) & (t < T) & (r > RI) & (r < RO)
    if m.any():
        Q = q[m]; R = r[m]; th = np.arctan2(Q@AZ, Q@AX); far = t[m]; grain = far*wpx/np.maximum(np.abs(dn[m]), 1e-3)     # how much ring one pixel covers, along the view
        col, cov = lanes(); i = (R-RI)/(RO-RI)*4095; lod = np.clip(grain/(RO-RI)*4096, 1, 60)
        c = np.zeros(R.shape+(3,), np.float32); a = np.zeros(R.shape, np.float32)
        for o in (-.4, -.2, 0, .2, .4): ii = np.clip(i+o*lod, 0, 4095).astype(int); c += col[ii]/5; a += cov[ii]/5
        # clumps: long flat dashes along the lanes, near ones only
        n1 = noise(th*3, R*3.1, 24, 3.2, 21); n2 = noise(th*4.6, R*4.3, 18, 2.6, 22); close = np.clip(1.5-far/2.4, 0, 1)
        c = mix(c, c*np.array([.80, .90, .985], np.float32), step(n1, .84, .03)*close*.8); c = mix(c, hx('#ffffff'), step(n2, .92, .03)*close*.6)
        # shadow of the planet, thrown by the star
        s = Q@SUN; perp = np.sqrt(np.maximum((Q*Q).sum(-1)-s*s, 0)); sh = step(1-perp, 0, .010)*(s < 0); lum = c.mean(-1); dark = mix(hx('#232463'), hx('#4a4aa6'), np.clip((lum-.45)*1.9, 0, 1)); c = mix(c, dark, sh)
        a = np.where(sh > .5, np.maximum(a, .9*(a > .2)), a)
        # the road of light: ice that throws the star at us
        V = -D[m]; Hh = V+unit(ray(*STAR)); Hh /= np.linalg.norm(Hh, axis=-1, keepdims=True); off = np.arctan2(Hh@unit(np.cross(NRM, ray(*STAR))), Hh@NRM); rough = noise(R*6.3, R*0+.37, .1, 2.2, 33); g1 = noise(th*5, R*7.7, 20, 2.0, 31); wide = .05+.13*rough; k1 = 1-np.abs(off)/wide+(g1-.5)*1.5
        sp = np.clip((k1-.42)/np.clip((far-1.1)*.9, .05, 1.4)+.5, 0, 1)*(1-sh); road = np.exp(-(off/.30)**2)*(1-sh); c = mix(c, hx('#ffd9b0'), road*.42); c = mix(c, hx('#fff6dc'), sp); a = np.where(a > .2, np.maximum(a, sp*.96), a)
        # far away it sinks into the light of the air
        c = mix(c, hx('#b9b6ee'), np.clip((far-PD)*.35, 0, .35)*(1-road))
        img[m] = mix(img[m], c, np.clip(a, 0, 1))
    return img

def ring_point(r, th, up=0.0):
    """Screen place and size (px per planet radius) of a point of the ring; None when it is behind us or behind the planet."""
    p = C+(AX*np.cos(th)+AZ*np.sin(th))*r+NRM*up
    if p[2] < .12: return None
    d = np.linalg.norm(p); D = p/d; b = D@C; miss = PD*PD-b*b
    if miss < 1 and d > b-np.sqrt(1-miss): return None
    q = p-C; s = q@SUN; return 960+F*p[0]/p[2], 540-F*p[1]/p[2], F/p[2], bool(s < 0 and q@q-s*s < 1)

def _stars(img, px, py):
    rng = np.random.default_rng(3)
    for i in range(260):
        x, y = rng.uniform(-240, 2160), rng.uniform(0, 620); b = rng.random()**5; r = .75+1.5*b; m = (np.abs(px-x) < 5) & (np.abs(py-y) < 5)
        if m.any(): d = np.hypot(px[m]-x, py[m]-y); img[m] = mix(img[m], hx(('#ffffff', '#ffe2c8', '#bcdcff')[i % 3]), np.clip(r+.5-d, 0, 1)*(.35+.65*b))
    return img

def _moon(img, px, py, k, at, r, seed, light):
    x, y = (px-at[0])/r, -(py-at[1])/r; d2 = x*x+y*y; m = d2 < 1.06
    if not m.any(): return img
    x, y = x[m], y[m]; z = -np.sqrt(np.maximum(1-d2[m], 0)); N = np.stack([x, y, z], -1); rng = np.random.default_rng(seed); light = unit(light); w = 1.5*k/r; e = step(-np.sqrt(d2[m]), -1, w)
    tone = N@light; col = mix(hx('#d9d3ee'), hx('#b7b1dc'), step(noise(x*.2+seed, y*.2, 24, 24, 41), .60, .02))
    for i in range(int(16 if r > 50 else 5)):
        c = unit(rng.normal(size=3)*np.array([1, 1, .8])-np.array([0, 0, .9])); q = rng.uniform(.05, .20)*(1 if i > 2 else 1.5); d = np.arccos(np.clip(N@c, -1, 1)); lean = (N-c)@light/q
        col = mix(col, hx('#8f88c4'), step(-d, -q, w*1.5)); col = mix(col, hx('#f4effc'), step(-d, -q, w*1.5)*step(-lean, .32, .05)); tone = np.where(d < q, tone+.0*lean, tone)
    col = mix(col, hx('#6a5fb4'), step(-tone, -.06, .03)); col = mix(col, hx('#29266f'), step(-tone, .05, .03)); col = mix(col, hx('#fff2dc'), step(tone, .74, .03)*.6); col = mix(col, hx('#7f8fe6'), step(np.sqrt(d2[m]), .965, w*1.5)*(tone < .1)*.8); img[m] = mix(img[m], col, e); return img

if __name__ == '__main__':
    import sys; from PIL import Image
    w = int(sys.argv[1]) if len(sys.argv) > 1 else 960; ss = int(sys.argv[2]) if len(sys.argv) > 2 else 1; o = sys.argv[3] if len(sys.argv) > 3 else 'out/world/_sky.png'
    a = sky(w, w*9//16, ss); Image.fromarray((np.clip(a, 0, 1)*255+.5).astype(np.uint8)).save(o)
