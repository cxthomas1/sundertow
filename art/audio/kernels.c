// Sample loops that are too slow in Python. Built on first use by dsp.py.
#include <math.h>
#include <string.h>
#define TAU 6.283185307179586

// Time-varying state-variable filter. mode 0 low, 1 band, 2 high.
void svf(const double *x, const double *fc, const double *q, double sr, int mode, double *y, long n) {
    double s1 = 0, s2 = 0;
    for (long i = 0; i < n; i++) {
        double f = fc[i]; if (f > sr * .45) f = sr * .45; if (f < 5) f = 5;
        double g = tan(M_PI * f / sr), k = 1 / q[i], a1 = 1 / (1 + g * (g + k)), a2 = g * a1, a3 = g * a2;
        double v3 = x[i] - s2, v1 = a1 * s1 + a2 * v3, v2 = s2 + a2 * s1 + a3 * v3;
        s1 = 2 * v1 - s1; s2 = 2 * v2 - s2;
        y[i] = mode == 0 ? v2 : mode == 1 ? v1 * k : x[i] - k * v1 - v2;
    }
}

// Wind tone: harmonics k with ceiling amplitude g[k], which fall away as pressure p drops: a_k = g_k * p^(1 + s*k).
// That power law is what makes a brass note open up when it is blown harder.
void blown(const double *f0, const double *p, const double *g, const double *ph, int K, double s, double sr, double *y, long n) {
    double phi = 0;
    for (long i = 0; i < n; i++) {
        phi += TAU * f0[i] / sr; if (phi > TAU) phi -= TAU;
        double pr = p[i]; if (pr <= 1e-6) { y[i] = 0; continue; }
        double q = pow(pr, s), a = pr, c = cos(phi), c2 = 2 * c, sk = sin(phi), sm = 0, ck = c, cm = 1, o = 0;
        double lim = sr * .42 / f0[i];
        for (int k = 0; k < K && k + 1 < lim; k++) {
            o += a * g[k] * (sk * cos(ph[k]) + ck * sin(ph[k]));
            double t = c2 * sk - sm; sm = sk; sk = t; t = c2 * ck - cm; cm = ck; ck = t; a *= q;
        }
        y[i] = o;
    }
}

// Plucked string: excitation x into a tuned delay with a one-pole loss filter. f0 may glide.
void string_(const double *x, const double *f0, const double *loss, const double *bright, double sr, double *y, long n) {
    static double d[8192]; memset(d, 0, sizeof d); int w = 0; double lp = 0;
    for (long i = 0; i < n; i++) {
        double b = bright[i], D = sr / f0[i] - (1 - b) / b * 1.0; if (D < 2) D = 2; if (D > 8000) D = 8000;
        double r = w - D; while (r < 0) r += 8192;
        int a = (int)r; double fr = r - a;
        // 4-point Lagrange: keeps the top of the string alive
        double ym = d[(a + 8191) & 8191], y0 = d[a & 8191], y1 = d[(a + 1) & 8191], y2 = d[(a + 2) & 8191];
        double v = y0 + fr * (.5 * (y1 - ym) + fr * (ym - 2.5 * y0 + 2 * y1 - .5 * y2 + fr * (1.5 * (y0 - y1) + .5 * (y2 - ym))));
        lp += b * (v - lp); double o = x[i] + lp * loss[i];
        d[w] = o; w = (w + 1) & 8191; y[i] = o;
    }
}

// Read x at a moving delay (samples). Used for the rotary speaker.
void vdelay(const double *x, const double *del, double *y, long n) {
    for (long i = 0; i < n; i++) {
        double r = i - del[i]; long a = (long)floor(r); double fr = r - a;
        double v0 = a >= 0 && a < n ? x[a] : 0, v1 = a + 1 >= 0 && a + 1 < n ? x[a + 1] : 0; y[i] = v0 + fr * (v1 - v0);
    }
}

// Compressor gain curve from a detector signal (linear, >= 0). Soft knee.
void comp(const double *det, double thr, double ratio, double knee, double att, double rel, double sr, double *g, long n) {
    double ca = exp(-1 / (att * sr)), cr = exp(-1 / (rel * sr)), s = 0;
    for (long i = 0; i < n; i++) {
        double L = 20 * log10(det[i] + 1e-9), o = L - thr, r;
        if (o <= -knee / 2) r = 0; else if (o >= knee / 2) r = o * (1 - 1 / ratio);
        else r = (1 - 1 / ratio) * (o + knee / 2) * (o + knee / 2) / (2 * knee);
        s = r > s ? ca * s + (1 - ca) * r : cr * s + (1 - cr) * r; g[i] = pow(10, -s / 20);
    }
}

// Release smoothing for the look-ahead limiter.
void relsmooth(const double *g, double k, double *y, long n) {
    double s = 1; for (long i = 0; i < n; i++) { double r = 1 - (1 - s) * k; s = g[i] < r ? g[i] : r; y[i] = s; }
}
