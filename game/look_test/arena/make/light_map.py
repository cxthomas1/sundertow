"""Packs the two bakes of deck.py: light_map.py <work folder> <out folder>  -> <name>_light.png: RGB = root of the warm light / 4, A = shade in the seams.
Empty places between the pieces are filled from the nearest piece: else the small sizes of the picture draw dotted dark lines along every edge."""
import sys, numpy as np; from PIL import Image; from scipy.ndimage import gaussian_filter, zoom, distance_transform_edt
def fill(a, m): i = distance_transform_edt(~m, return_distances=False, return_indices=True); return a[tuple(i)]
for n in ('deck', 'small'):
    L = lambda k: np.load('%s/%s_%s.npy' % (sys.argv[1], n, k)); ao = L('AO').astype(np.float32).mean(-1); g = L('GLOW').astype(np.float32)[..., 0]; ma, mg = L('MASKAO'), L('MASKGLOW'); print(n, 'covered', ma.mean(), mg.mean())
    ao = fill(ao, ma); g = zoom(gaussian_filter(fill(g, mg), .5), ao.shape[0] // g.shape[0], order=1); print(n, 'light', np.percentile(g, [50, 90, 99, 99.9]), 'shade', ao.mean())
    g = np.repeat(g[..., None], 3, -1); Image.fromarray((np.concatenate([np.sqrt(np.clip(g / 4, 0, 1)), np.clip(ao, 0, 1)[..., None]], -1) * 255 + .5).astype(np.uint8), 'RGBA').save('%s/%s_light.png' % (sys.argv[2], n))
