#!/usr/bin/env python3
"""What makes Smash Ultimate's combat work, measured over the whole cast, and where our own fighters fall outside it.
usage: python3 smash_study.py <SSBU-Calculator checkout> [our fighter json dir ...]
Data: https://github.com/rubendal/SSBU-Calculator (MIT), community measurements of Ultimate. Nothing of it is copied into the game.
Formulas: docs/research/03-mechanics.md sections 1 and 2."""
import json, glob, math, sys, os, statistics as st
from collections import defaultdict
SRC = sys.argv[1]; OURS = sys.argv[2:]
SLOT = {'Jab 1':'jab1','Jab':'jab1','Dash Attack':'dash_attack','Forward Tilt':'f_tilt','Up Tilt':'u_tilt','Down Tilt':'d_tilt','Forward Smash':'f_smash','Up Smash':'u_smash','Down Smash':'d_smash','Neutral Air':'n_air','Forward Air':'f_air','Back Air':'b_air','Up Air':'u_air','Down Air':'d_air','Grab':'grab','Dash Grab':'dash_grab'}
ORDER = ['jab1','dash_attack','f_tilt','u_tilt','d_tilt','f_smash','u_smash','d_smash','n_air','f_air','b_air','u_air','d_air']
fl = lambda v: float(v) if v not in (None, '', '-') else 0.0

def kb(p, d, w, kbg, bkb): p += d; return ((((p/10 + p*d/20) * 200/(w+100) * 1.4) + 18) * kbg/100) + bkb
def angle(a, k, ground=True): return (0 if k < 60 else min(38, 38*(k-60)/28)) if (a == 361 and ground) else (38 if a == 361 else a)
def steps(k):
    last = math.floor(.4*k) - 1; top = 1 + 5*max(0, min(1, (last-30)/50)) if k >= 80 else 1; f = last; out = []
    while f > 0: m = max(1, top*max(0, min(1, (f-.3*last)/(.7*last)))); out.append(m); f -= m
    return out
def hitstun(k): return len(steps(k)) if k >= 80 else max(0, math.floor(.4*k) - 1)
def ko(p, d, w, kbg, bkb, a, x0=0.0, g=.095, fall=1.6, blast=(240, 200, -140)):
    """does the launch cross a blast line during hitstun, no DI"""
    k = kb(p, d, w, kbg, bkb); an = angle(a, k); r = math.radians(an); v = .03*k; x, y, vy = x0, 0.0, 0.0
    if 70 <= an <= 110: g = .000336*w + .042; fall = 1.8
    for m in steps(k):
        n = m
        while n > 0: t = min(1, n); x += v*math.cos(r)*t; y += v*math.sin(r)*t; v = max(0, v - .051*t); n -= t
        vy = max(-fall, vy - g); y = max(y + vy, 0 if abs(x) < 80 else -1e9)
        if abs(x) > blast[0] or y > blast[1] or y < blast[2]: return True
    return False
def ko_pct(h, w=100, x0=0.0):
    for p in range(0, 301, 2):
        if ko(p, h['d'], w, h['kbg'], h['bkb'], h['a'], x0): return p
    return None
def hitlag(d, m=1.0): return min(30, math.floor((d*.65 + 6)*m))
def shield_adv(d, hit, faf, kind, land=None): # attacker's frame advantage on a normal block
    t = .725 if kind == 'smash' else .33 if kind == 'air' else 1; s = math.floor(.8*d*t + 2); return s - ((land if land is not None else faf - hit))

par = {}
for f in glob.glob(SRC + '/Data/*/data.json'):
    d = json.load(open(f)); par[d['InternalName']] = d
import re
js = open(SRC + '/js/character.js', encoding='utf-8-sig').read(); lst = lambda n: json.loads(re.search(r'var ' + n + r'\s*=\s*(\[.*?\]);', js, re.S).group(1))
link = dict(zip(lst('ultHitboxesFilenames'), lst('gameNames'))) # the calculator's own table: hitbox file -> parameter file
rows = defaultdict(list); chars = {}
for f in sorted(glob.glob(SRC + '/Data/ulthitboxes/*.json')):
    d = json.load(open(f))
    if not (isinstance(d, dict) and 'moves' in d): continue
    P = par.get(link.get(os.path.basename(f)[:-5], ''))
    if not P or not P.get('Params'): print('no parameters for', os.path.basename(f), file=sys.stderr); continue
    W = P['Params']; chars[d['name']] = W; lag = {'n_air':'NairLandingLag','f_air':'FairLandingLag','b_air':'BairLandingLag','u_air':'UairLandingLag','d_air':'DairLandingLag'}
    for m in d['moves']:
        s = SLOT.get(m['name']); hb = [h for h in m.get('hitboxes', []) if h.get('frames') and fl(h.get('damage')) > 0]
        if not s or not hb or not m.get('faf'): continue
        first = min(min(h['frames']) for h in hb); act = sorted({q for h in hb for q in h['frames']})
        b = max(hb, key=lambda h: fl(h['damage'])*(fl(h['kbg'])/100 + .2) if fl(h.get('fkb')) == 0 else 0)
        e = max(hb, key=lambda h: (fl(h['damage']) if min(h['frames']) == first else -1))
        mk = lambda h: {'d': fl(h['damage']), 'a': fl(h['angle']), 'bkb': fl(h['bkb']), 'kbg': fl(h['kbg']), 'fkb': fl(h.get('fkb')), 'f': min(h['frames'])}
        rows[s].append({'c': d['name'], 'w': W['Weight'], 'start': first, 'faf': int(m['faf']), 'active': len(act), 'best': mk(b), 'early': mk(e), 'land': W.get(lag.get(s, ''), None), 'sdi': fl(b.get('sdi') or 1), 'hl': fl(b.get('hitlag') or 1)})
q = lambda v, p: (sorted(v)[min(len(v)-1, int(round(p*(len(v)-1))))] if v else None)
band = lambda v: f"{q(v,.1):g} / {q(v,.5):g} / {q(v,.9):g}" if v else '-'
print(f"fighters: {len(chars)}\n\n## A. Every move slot across the cast (10% / middle / 90%)\n| Slot | n | First hit | Total | First hit as share of total | Damage | Active | Landing lag | Block advantage |\n|---|---|---|---|---|---|---|---|---|")
REF = {}
for s in ORDER:
    R = rows[s]; kind = 'smash' if 'smash' in s else 'air' if 'air' in s else ''
    adv = [shield_adv(r['best']['d'], r['best']['f'], r['faf'], kind, r['land'] if kind == 'air' else None) for r in R]
    REF[s] = {'start': [r['start'] for r in R], 'faf': [r['faf'] for r in R], 'd': [r['best']['d'] for r in R], 'adv': adv, 'land': [r['land'] for r in R if r['land'] is not None]}
    print(f"| {s} | {len(R)} | {band(REF[s]['start'])} | {band(REF[s]['faf'])} | {q([r['start']/r['faf'] for r in R],.5):.0%} | {band(REF[s]['d'])} | {band([r['active'] for r in R])} | {band(REF[s]['land']) if kind=='air' else '-'} | {band(adv)} |")
print("\n## B. Heavy against light (middle values)\n| Slot | Light (under 88): first / total / damage | Middle | Heavy (105 up) |\n|---|---|---|---|")
for s in ORDER:
    g = [[r for r in rows[s] if lo <= r['w'] < hi] for lo, hi in ((0, 88), (88, 105), (105, 999))]
    print(f"| {s} | " + ' | '.join(f"{st.median(r['start'] for r in G):g} / {st.median(r['faf'] for r in G):g} / {st.median(r['best']['d'] for r in G):.1f}" for G in g) + ' |')
print("\n## C. When moves KO weight 100, no DI (centre / 10 u inside the ledge)\n| Slot | Centre 10/50/90% | Edge 10/50/90% | Never from centre under 200% |\n|---|---|---|---|")
KO = {}
for s in ORDER:
    c = [ko_pct(r['best']) for r in rows[s] if r['best']['fkb'] == 0]; e = [ko_pct(r['best'], x0=70) for r in rows[s] if r['best']['fkb'] == 0]; KO[s] = ([v or 301 for v in c], [v or 301 for v in e])
    print(f"| {s} | {band(KO[s][0])} | {band(KO[s][1])} | {sum(1 for v in KO[s][0] if v > 200)/len(c):.0%} |")
print("\n## D. Frames left after a hit at 0 / 30 / 60 / 100% on weight 100 (hitstun minus the attacker's remaining frames)\n| Slot | 0% | 30% | 60% | 100% | Share that can combo at 30% (+6 or more) |\n|---|---|---|---|---|---|")
for s in ORDER:
    o = []
    for p in (0, 30, 60, 100): o.append([hitstun(kb(p, r['early']['d'], 100, r['early']['kbg'], r['early']['bkb'])) - ((r['land'] + 2) if r['land'] is not None and 'air' in s else r['faf'] - r['start']) for r in rows[s] if r['early']['fkb'] == 0])
    print(f"| {s} | " + ' | '.join(f"{q(v,.5):+g}" for v in o) + f" | {sum(1 for v in o[1] if v >= 6)/max(1,len(o[1])):.0%} |")
print("\n## E. Launch angles\n| Slot | default (361) | 0-34 | 35-55 | 56-79 | 80-100 (up) | 101-180 | 181-359 (down) |\n|---|---|---|---|---|---|---|---|")
for s in ORDER:
    A = [r['best']['a'] for r in rows[s]]; n = len(A); f = lambda t: f"{sum(map(t, A))/n:.0%}"
    print(f"| {s} | {f(lambda a:a==361)} | {f(lambda a:a<35)} | {f(lambda a:35<=a<=55)} | {f(lambda a:55<a<80)} | {f(lambda a:80<=a<=100)} | {f(lambda a:100<a<=180)} | {f(lambda a:180<a<360)} |")
P = list(chars.values()); cor = lambda a, b: st.correlation([p[a] for p in P], [p[b] for p in P])
print("\n## F. Bodies\n| Value | 10 / 50 / 90% | Link with weight |\n|---|---|---|")
for k in ['Weight','WalkSpeed','DashInitialSpeed','RunSpeed','AirSpeed','AerialAddAcceleration','Gravity','FallSpeed','FastFallSpeed','JumpHeight','HopHeight','AirJumpHeight','GroundFriction']: print(f"| {k} | {q([p[k] for p in P],.1):g} / {q([p[k] for p in P],.5):g} / {q([p[k] for p in P],.9):g} | {cor('Weight', k):+.2f} |")
for d in OURS:
    M = json.load(open(d + '/moves.json')); F = json.load(open(d + '/fighter.json')); w = F['weight']
    print(f"\n## G. {F.get('name', d)} against the cast\n| Move | First hit | Total | Damage | Block advantage | KO centre / edge (W100) | Frames left after a hit 0/30/60% | Outside the cast's 10-90% range |\n|---|---|---|---|---|---|---|---|")
    for s in ORDER:
        if s not in M: continue
        m = M[s]; H = m['hitboxes']; first = min(h['frames'][0] for h in H); b = max(H, key=lambda h: h['damage']*(h['kbg']/100 + .2)); h = {'d': b['damage'], 'a': b['angle'], 'bkb': b['bkb'], 'kbg': b['kbg']}; e = min(H, key=lambda h: h['frames'][0]); kind = 'smash' if 'smash' in s else 'air' if 'air' in s else ''
        adv = shield_adv(h['d'], b['frames'][0], m['total'], kind, m.get('landing_lag') if kind == 'air' else None); c, ed = ko_pct(h), ko_pct(h, x0=70)
        left = [hitstun(kb(p, e['damage'], 100, e['kbg'], e['bkb'])) - ((m['landing_lag'] + 2) if kind == 'air' else m['total'] - first) for p in (0, 30, 60)]; out = []
        for nm, v, R in (('first hit', first, REF[s]['start']), ('total', m['total'], REF[s]['faf']), ('damage', h['d'], REF[s]['d']), ('block', adv, REF[s]['adv']), ('KO edge', ed or 301, KO[s][1])):
            if v < q(R, .1): out.append(nm + ' low')
            elif v > q(R, .9): out.append(nm + ' high')
        print(f"| {s} | {first} | {m['total']} | {h['d']:g} | {adv:+d} | {c or '-'} / {ed or '-'} | {left[0]:+d} / {left[1]:+d} / {left[2]:+d} | {', '.join(out) or 'fits'} |")
