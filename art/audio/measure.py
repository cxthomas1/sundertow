"""Meters and pictures, because nobody here can hear.
python3 measure.py sfx [prefix ...]          table and gates for every effect
python3 measure.py sheet out.png name_1 ...  waveform and spectrogram of effects, side by side, same scales
python3 measure.py music file.ogg out.png    loudness by section, spectrogram, balance"""
import glob, os, sys, subprocess
import numpy as np
from PIL import Image, ImageDraw
from dsp import *
from scipy import signal

SFX = os.path.join(ROOT, "game", "assets", "audio", "sfx"); MUS = os.path.join(ROOT, "game", "assets", "audio", "music")
# main part must be over before the freeze ends: light 7 f, medium 11 f, heavy 15 f, KO power 19 f
STOP = {"_0": 117, "_1": 183, "_2": 250, "_3": 317}

def stats(x):
    m = x if x.ndim == 1 else x.mean(1); e = np.sqrt(ndimage.uniform_filter1d(m ** 2, 88, mode="constant") + 1e-14); k = e.max(); ms = 1000 / SR
    S = np.abs(np.fft.rfft(m * 1.0, max(len(m), 8192))) ** 2; f = np.fft.rfftfreq(max(len(m), 8192), 1 / SR); T = S.sum(); tv = filt(x, ("hp", 180), ("hp", 180))
    band = lambda a, b: 10 * np.log10(S[(f >= a) & (f < b)].sum() / T + 1e-12)
    return dict(ms=len(m) * ms, peak=np.abs(m).argmax() * ms, att=np.nonzero(e >= k * .5)[0][0] * ms, d10=np.nonzero(e >= k * db(-10))[0][-1] * ms, d20=np.nonzero(e >= k * db(-20))[0][-1] * ms, crest=float(todb(np.abs(m).max() / np.sqrt((m[:int(.1 * SR)] ** 2).mean()))),
                cent=float((S * f).sum() / T), lo=band(0, 150), mid=band(150, 2000), hi=band(2000, 2e4), M=lufs(x)[1], tv=lufs(x)[1] - lufs(tv)[1], tp=truepeak(x), end=float(todb(np.abs(m[-20:]).max())))

def ffm(path):
    o = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr.split("Summary:")[-1]
    g = lambda k: float(o.split(k)[1].split()[0]); return g("I:"), g("LRA:"), float(o.split("Peak:")[1].split()[0])

def table(prefixes):
    names = sorted({os.path.basename(p).rsplit("_", 1)[0] for p in glob.glob(SFX + "/*.wav")}); bad = []
    print("%-18s n   ms  peak  -6dB  -10  -20 crest  centr  <150  mid   >2k   LUFS sprd TVloss  TP" % "name")
    for nm in names:
        if prefixes and not any(nm.startswith(p) for p in prefixes): continue
        xs = [read_wav(p) for p in sorted(glob.glob(SFX + "/" + nm + "_[0-9].wav"))]; s = [stats(x) for x in xs]; q = {k: float(np.mean([a[k] for a in s])) for k in s[0]}; sp = max(a["M"] for a in s) - min(a["M"] for a in s); w = max(a["att"] for a in s); note = []
        hit = nm.startswith("hit_") or nm in ("block", "parry", "clash", "ko_ping", "ko_boom", "final_hit", "ult_hit", "tech")
        if hit and w > 5: note.append("SLOW START %.1f" % w)
        if nm.startswith("hit_") and max(a["d10"] for a in s) > STOP[nm[-2:]]: note.append("LONGER THAN FREEZE")
        if hit and q["tv"] > 4.5: note.append("BASS ONLY")
        if max(a["tp"] for a in s) > -.95: note.append("PEAK")
        if sp > 1: note.append("UNEVEN TAKES")
        if nm != "charge_loop" and max(a["end"] for a in s) > -50: note.append("CUT TAIL")
        if len(xs) > 1 and max(np.abs(np.corrcoef(xs[0][:3000], xs[1][:3000])[0, 1]) if len(xs[1]) >= 3000 and len(xs[0]) >= 3000 else 0, 0) > .98: note.append("TAKES ALIKE")
        print("%-18s %d %5.0f %5.1f %5.1f %4.0f %4.0f %5.1f %6.0f %5.1f %5.1f %5.1f %6.1f %4.1f %5.1f %5.1f  %s" % (nm, len(xs), q["ms"], q["peak"], q["att"], q["d10"], q["d20"], q["crest"], q["cent"], q["lo"], q["mid"], q["hi"], q["M"], sp, q["tv"], q["tp"], " ".join(note)))
        if note: bad.append(nm)
    print(len(bad), "with notes:", " ".join(bad))

RAMP = np.array([(12, 8, 24), (40, 20, 90), (120, 30, 110), (210, 60, 70), (250, 160, 50), (255, 245, 200)], float)
def paint(S, lo=-75, hi=0):
    v = np.clip((S - lo) / (hi - lo), 0, 1) * (len(RAMP) - 1); i = np.minimum(v.astype(int), len(RAMP) - 2); f = (v - i)[..., None]; return (RAMP[i] * (1 - f) + RAMP[i + 1] * f).astype(np.uint8)
def spec(m, w, h, fmin=40, fmax=18000, nfft=2048, ref=None, sec=None):
    sec = sec or len(m) / SR; f, t, Z = signal.stft(np.concatenate([m, np.zeros(nfft)]), SR, nperseg=nfft, noverlap=nfft - max(32, int(sec * SR / w / 1.0) if sec * SR / w < nfft else nfft // 2), window="hann"); A = todb(np.abs(Z)); A -= (A.max() if ref is None else ref)
    ys = fmin * (fmax / fmin) ** np.linspace(1, 0, h); yi = np.clip(np.searchsorted(f, ys), 0, len(f) - 1); xi = np.searchsorted(t, np.linspace(0, sec, w)); ok = xi < len(t); xi = np.minimum(xi, len(t) - 1); I = A[yi][:, xi]; I[:, ~ok] = -200; return paint(I)
def sheet(out, names, sec=.5):
    w, h, wh = 300, 220, 70; cols = min(6, len(names)); rows = -(-len(names) // cols); im = Image.new("RGB", (cols * (w + 8), rows * (h + wh + 26)), (28, 26, 34)); d = ImageDraw.Draw(im)
    for i, nm in enumerate(names):
        x0, y0 = (i % cols) * (w + 8), (i // cols) * (h + wh + 26); p = os.path.join(SFX, nm + ".wav"); m = read_wav(p); s = stats(m); d.text((x0 + 4, y0 + 4), "%s  %.0f ms  %.1f LUFS  c %.0f" % (nm, s["ms"], s["M"], s["cent"]), fill=(240, 235, 220))
        im.paste(Image.fromarray(spec(m, w, h, nfft=1024, sec=sec)), (x0, y0 + 20)); q = np.concatenate([m, np.zeros(max(0, int(sec * SR) - len(m)))])[:int(sec * SR)] / max(1e-6, np.abs(m).max()); b = np.array_split(q, w)
        for j, c in enumerate(b): d.line((x0 + j, y0 + 20 + h + wh / 2 - c.max() * wh / 2.1, x0 + j, y0 + 20 + h + wh / 2 - c.min() * wh / 2.1), fill=(255, 201, 40))
        for f in (100, 1000, 10000): yy = y0 + 20 + h * (1 - np.log(f / 40) / np.log(18000 / 40)); d.line((x0, yy, x0 + 6, yy), fill=(255, 255, 255)); d.text((x0 + 8, yy - 6), str(f), fill=(200, 200, 200))
    im.save(out); print(out)

def load_any(path):
    a = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], capture_output=True).stdout; return np.frombuffer(a, "<f4").reshape(-1, 2).astype(float)
def music(path, out, sections=(), loop_from=None, spb=None):
    """sections: [(name, first sample)]. Prints level and band balance per section, writes a spectrogram with section lines"""
    x = load_any(path); I, LRA, TP = ffm(path); w, h = 1500, 420; print("%s  %.1f s  ffmpeg ebur128: I %.1f LUFS, LRA %.1f LU, true peak %.1f dBTP" % (os.path.basename(path), len(x) / SR, I, LRA, TP))
    im = Image.new("RGB", (w, h + 150), (28, 26, 34)); d = ImageDraw.Draw(im); m = x.mean(1); im.paste(Image.fromarray(spec(m, w, h, 30, 18000, 4096)), (0, 20)); env_ = [np.abs(c).max() for c in np.array_split(m, w)]
    for j, c in enumerate(env_): d.line((j, h + 85 - c * 55, j, h + 85 + c * 55), fill=(255, 201, 40))
    B = int(.4 * SR); st_ = np.arange(0, len(x) - 3 * SR, SR // 2); L = [lufs(x[a:a + 3 * SR], 2.9)[1] for a in st_]
    for a, l in zip(st_, L): px = (a + 1.5 * SR) / len(x) * w; d.ellipse((px - 1, h + 140 - (l + 30) * 5 - 1, px + 1, h + 140 - (l + 30) * 5 + 1), fill=(143, 224, 255))
    for f in (100, 1000, 10000): yy = 20 + h * (1 - np.log(f / 30) / np.log(18000 / 30)); d.line((0, yy, 8, yy), fill=(255, 255, 255)); d.text((10, yy - 6), str(f), fill=(230, 230, 230))
    for i, (nm, a) in enumerate(sections):
        b = sections[i + 1][1] if i + 1 < len(sections) else len(x); px = a / len(x) * w; d.line((px, 0, px, h + 150), fill=(255, 255, 255)); d.text((px + 3, 4), nm, fill=(255, 255, 255)); y = x[a:b]; mm = y.mean(1); s = (y[:, 0] - y[:, 1]) / 2
        P = np.abs(np.fft.rfft(mm)) ** 2; f = np.fft.rfftfreq(len(mm), 1 / SR); T = P.sum(); bd = [10 * np.log10(P[(f >= lo) & (f < hi)].sum() / T + 1e-12) for lo, hi in ((20, 120), (120, 500), (500, 2000), (2000, 6000), (6000, 18000))]
        print("  %-8s %6.1f s  %6.1f LUFS  crest %4.1f  sub %5.1f low %5.1f mid %5.1f pres %5.1f air %5.1f  side/mid %5.1f dB" % (nm, a / SR, lufs(y)[0], todb(np.abs(y).max() / np.sqrt((y ** 2).mean())), *bd, 10 * np.log10((s ** 2).mean() / (mm ** 2).mean() + 1e-12)))
    im.save(out); print(out)
    if loop_from is not None:
        j = np.concatenate([x[-4:], x[loop_from:loop_from + 4]])[:, 0]; dd = np.abs(np.diff(x[:, 0])); k = int(.05 * SR); print("  seam: step %.5f, usual step mean %.5f, 99.9%% %.5f; RMS 50 ms before end %.1f dB, after the jump %.1f dB, before the jump target %.1f dB" % (np.abs(np.diff(j)).max(), dd.mean(), np.quantile(dd, .999), todb(np.sqrt((x[-k:] ** 2).mean())), todb(np.sqrt((x[loop_from:loop_from + k] ** 2).mean())), todb(np.sqrt((x[max(0, loop_from - k):loop_from] ** 2).mean() + 1e-12))))

def seam(path, loop_s, end_s):
    """how well the end of the loop matches the place it jumps to: the next 0.5 s after both points should be the same sound"""
    x = load_any(path); a, b = int(round(loop_s * SR)), int(round(end_s * SR)); m = int(.35 * SR); m = min(m, len(x) - b - 500); u, v = x[a:a + m], x[b:b + m]; p, q = x[a - m:a], x[b - m:b]
    jump = np.abs(x[a] - x[b - 1]).max(); usual = np.abs(np.diff(x[b - 4410:b], axis=0)).max(); d = todb(np.sqrt(((u - v) ** 2).mean())) - todb(np.sqrt((u ** 2).mean())); e = todb(np.sqrt(((p - q) ** 2).mean())) - todb(np.sqrt((p ** 2).mean()))
    print("  loop seam: difference after the jump %.1f dB, before it %.1f dB under the music; sample step %.4f, largest usual step there %.4f" % (d, e, jump, usual))

if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "sfx": table(a[1:])
    elif a[0] == "sheet": sheet(a[1], [x for x in a[2:] if not x.startswith("sec=")], next((float(x[4:]) for x in a if x.startswith("sec=")), .5))
    elif a[0] == "music": music(a[1], a[2])
