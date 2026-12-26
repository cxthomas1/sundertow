"""The ice road as real ice: some 200 000 pieces lie on the ring, lit by the low star, with their own shadows. Rendered once by Cycles from the eye of the game and laid on the ring as a picture.
/opt/blender/venv/bin/python3 ring_plate.py <work folder> [scale 1.0] [samples 48]      -> ring.exr with one light per layer; plates.py mixes them.
Picture frame in painted pixels: x -160..2080, y -90..1170."""
import bpy, sys, os, time, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from common import *
OUT = sys.argv[1]; K = float(sys.argv[2]) if len(sys.argv) > 2 else 1.; SPP = int(sys.argv[3]) if len(sys.argv) > 3 else 48; t0 = time.time(); rng = np.random.default_rng(8)
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; col = sc.collection
def obj(name, data, mat=None):
    o = bpy.data.objects.new(name, data); col.objects.link(o)
    if mat: data.materials.append(mat)
    return o
def nodes(m): m.use_nodes = True; return m.node_tree
# ---- ice: bright skin of frost, light goes through the thin edges, a hard glint on the flat faces
ice = bpy.data.materials.new('ice'); nt = nodes(ice); N = nt.nodes; L = nt.links; bs = N['Principled BSDF']; at = N.new('ShaderNodeAttribute'); at.attribute_type = 'INSTANCER'; at.attribute_name = 'tint'
ramp = N.new('ShaderNodeValToRGB'); ramp.color_ramp.elements[0].color = (*lin('#5f86c4'), 1); ramp.color_ramp.elements[1].color = (*lin('#e8f1fb'), 1); L.new(at.outputs['Fac'], ramp.inputs[0]); L.new(ramp.outputs[0], bs.inputs['Base Color'])
bs.inputs['Roughness'].default_value = .34; bs.inputs['IOR'].default_value = 1.31; tr = N.new('ShaderNodeBsdfTranslucent'); tr.inputs[0].default_value = (.52, .74, 1, 1); mx = N.new('ShaderNodeMixShader'); mx.inputs[0].default_value = .30; L.new(bs.outputs[0], mx.inputs[1]); L.new(tr.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], N['Material Output'].inputs['Surface'])
def stone(seed):       # a broken block: a ball cut by random planes, then slightly chipped
    r = np.random.default_rng(seed); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=1); o = bpy.context.object; v = np.array([p.co for p in o.data.vertices]); d = v / np.linalg.norm(v, axis=1, keepdims=True); R = np.full(len(d), 1.25)
    for _ in range(15): n = unit(r.normal(size=3)); h = r.uniform(.58, .98); c = d @ n; R = np.where(c > .05, np.minimum(R, h / np.maximum(c, .05)), R)
    R *= 1 + .02 * np.sin(d @ (r.normal(size=3) * 9) + 1) + .012 * np.sin(d @ (r.normal(size=3) * 21)); v = d * R[:, None] * r.uniform(.7, 1.05, 3); o.data.vertices.foreach_set('co', v.ravel()); m = o.modifiers.new('d', 'DECIMATE'); m.ratio = .18; bpy.ops.object.modifier_apply(modifier='d'); o.data.materials.append(ice); return o
st = bpy.data.collections.new('stones'); 
for i in range(7): o = stone(40 + i); col.objects.unlink(o); st.objects.link(o)
# ---- where they lie: even over the plane, many small and few large ones, more where a lane is thick, never smaller than a pixel
n = 5200000; p = rng.uniform([-2.35, .60], [2.35, 2.75], (n, 2)); fx = unit([1, -NRM[0] / NRM[1], 0]); fz = np.cross(NRM, fx); fz = fz if fz[2] < 0 else -fz; foot = NRM * (NRM @ C)       # the point of the plane under the eye
P = foot + p[:, :1] * fx + p[:, 1:] * fz; r = np.linalg.norm(P - C, axis=1); dist = np.linalg.norm(P, axis=1); sx = 960 + F * P[:, 0] / -P[:, 2]; sy = 540 - F * P[:, 1] / -P[:, 2]
smin = np.maximum(.55 * dist / F, .0009); smax = .0100; q = 2.97; u = rng.random(n); s = (smin ** (1 - q) + u * (smax ** (1 - q) - smin ** (1 - q))) ** (1 / (1 - q)); cov, tint = lanes(r)
mean = np.pi * ((1 - q) / (3 - q) * (smax ** (3 - q) - smin ** (3 - q)) / (smax ** (1 - q) - smin ** (1 - q))); dens = .80 * np.clip(cov * 1.35 - .22, 0, 1.2) ** 1.7 / mean * (4.7 * 2.15) / n       # how likely each point becomes a piece, so that lanes are covered as told
clump = np.zeros(n)
for f in (6, 14, 31): a = rng.normal(size=(3, 2)) * f; clump += sum(np.sin(p @ a[i] + i) for i in range(3)) / 4.2
ok = (rng.random(n) < dens * np.exp(.50 * clump)) & (sx > -260) & (sx < 2180) & (sy > 200) & (sy < 1300); P, s, tint, sxk = P[ok], s[ok], tint[ok], sx[ok]
P = P + NRM * (rng.normal(size=len(P)) * np.minimum(.0016 + s * .9, .010))[:, None]; print('pieces', len(P), round(time.time() - t0, 1), flush=True)
me = bpy.data.meshes.new('pts'); me.vertices.add(len(P)); me.vertices.foreach_set('co', P.astype(np.float32).ravel())
for name, val in (('size', s), ('tint', np.clip(tint * .75 + rng.uniform(-.25, .35, len(P)), 0, 1)), ('kind', rng.integers(0, 7, len(P)))): a = me.attributes.new(name, 'INT' if name == 'kind' else 'FLOAT', 'POINT'); a.data.foreach_set('value', val.astype(np.int32 if name == 'kind' else np.float32))
a = me.attributes.new('turn', 'FLOAT_VECTOR', 'POINT'); a.data.foreach_set('vector', rng.uniform(0, 6.28, (len(P), 3)).astype(np.float32).ravel())
po = obj('pts', me); g = bpy.data.node_groups.new('g', 'GeometryNodeTree'); g.interface.new_socket('Geometry', in_out='INPUT', socket_type='NodeSocketGeometry'); g.interface.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry'); gn = g.nodes; gi = gn.new('NodeGroupInput'); go = gn.new('NodeGroupOutput'); ip = gn.new('GeometryNodeInstanceOnPoints'); ci = gn.new('GeometryNodeCollectionInfo'); ci.inputs[0].default_value = st; ci.inputs['Separate Children'].default_value = True; ci.inputs['Reset Children'].default_value = True
def attr(name, t): x = gn.new('GeometryNodeInputNamedAttribute'); x.data_type = t; x.inputs[0].default_value = name; return x.outputs['Attribute']
g.links.new(gi.outputs[0], ip.inputs['Points']); g.links.new(ci.outputs[0], ip.inputs['Instance']); ip.inputs['Pick Instance'].default_value = True; g.links.new(attr('kind', 'INT'), ip.inputs['Instance Index']); g.links.new(attr('turn', 'FLOAT_VECTOR'), ip.inputs['Rotation']); g.links.new(attr('size', 'FLOAT'), ip.inputs['Scale']); g.links.new(ip.outputs[0], go.inputs[0]); po.modifiers.new('g', 'NODES').node_group = g
# ---- fine ice between them: a thin sheet with the lanes painted in, half clear
w = 4096; img = bpy.data.images.new('lanes', w, 1, float_buffer=True, is_data=True); x = np.linspace(RI, RO, w); c0, t1 = lanes(x); buf = np.ones((w, 4), np.float32); buf[:, 0] = c0; buf[:, 1] = t1; img.pixels.foreach_set(buf.ravel())
def sheet(name, dy, r0, r1, seg=256):
    v = []; f = []; rows = np.linspace(r0, r1, 6)
    for a in np.linspace(0, 2 * np.pi, seg, endpoint=False): v += [C + NRM * dy + rr * (AX * np.cos(a) + AZ * np.sin(a)) for rr in rows]
    for i in range(seg):
        for k in range(5): a, b = i * 6 + k, ((i + 1) % seg) * 6 + k; f.append((a, b, b + 1, a + 1))
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(q) for q in v], [], f); return m
sm = bpy.data.materials.new('sheet'); nt = nodes(sm); N = nt.nodes; L = nt.links; geo = N.new('ShaderNodeNewGeometry'); ds = N.new('ShaderNodeVectorMath'); ds.operation = 'DISTANCE'; ds.inputs[1].default_value = tuple(C); L.new(geo.outputs['Position'], ds.inputs[0]); mr = N.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = RI; mr.inputs['From Max'].default_value = RO; L.new(ds.outputs['Value'], mr.inputs['Value']); cx = N.new('ShaderNodeCombineXYZ'); cx.inputs[1].default_value = .5; L.new(mr.outputs[0], cx.inputs[0]); tx = N.new('ShaderNodeTexImage'); tx.image = img; tx.extension = 'EXTEND'; L.new(cx.outputs[0], tx.inputs[0]); sp = N.new('ShaderNodeSeparateColor'); L.new(tx.outputs[0], sp.inputs[0])
rp = N.new('ShaderNodeValToRGB'); rp.color_ramp.elements[0].color = (*lin('#34539c'), 1); rp.color_ramp.elements[1].color = (*lin('#b9cdf0'), 1); L.new(sp.outputs[1], rp.inputs[0]); ns = N.new('ShaderNodeTexNoise'); ns.inputs['Scale'].default_value = 260; ns.inputs['Detail'].default_value = 5; L.new(geo.outputs['Position'], ns.inputs['Vector']); mm = N.new('ShaderNodeMath'); mm.operation = 'MULTIPLY'; m2 = N.new('ShaderNodeMath'); m2.operation = 'MULTIPLY'; m2.inputs[1].default_value = 1.7; L.new(ns.outputs[0], m2.inputs[0]); L.new(m2.outputs[0], mm.inputs[0]); L.new(sp.outputs[0], mm.inputs[1])
df = N.new('ShaderNodeBsdfDiffuse'); L.new(rp.outputs[0], df.inputs[0]); tl = N.new('ShaderNodeBsdfTranslucent'); L.new(rp.outputs[0], tl.inputs[0]); m3 = N.new('ShaderNodeMixShader'); m3.inputs[0].default_value = .5; L.new(df.outputs[0], m3.inputs[1]); L.new(tl.outputs[0], m3.inputs[2]); tp = N.new('ShaderNodeBsdfTransparent'); m4 = N.new('ShaderNodeMixShader'); L.new(mm.outputs[0], m4.inputs[0]); L.new(tp.outputs[0], m4.inputs[1]); L.new(m3.outputs[0], m4.inputs[2]); L.new(m4.outputs[0], N['Material Output'].inputs['Surface'])
obj('sheet', sheet('sheet', -.004, RI, RO), sm)
# ---- the planet: not in the picture, but it hides what is behind it, throws its shadow and shines on the ice
bpy.ops.mesh.primitive_uv_sphere_add(segments=128, ring_count=64, radius=.998, location=tuple(C)); pl = bpy.context.object; bpy.ops.object.shade_smooth(); pl.is_holdout = True; pm = bpy.data.materials.new('pl'); nt = nodes(pm); N = nt.nodes; em = N.new('ShaderNodeEmission'); em.inputs[0].default_value = (.95, .62, .60, 1); em.inputs[1].default_value = .55; nt.links.new(em.outputs[0], N['Material Output'].inputs['Surface']); pl.data.materials.append(pm); pl.lightgroup = 'planet'
# ---- light
def sun(name, d, e, c, ang): l = bpy.data.lights.new(name, 'SUN'); l.energy = e; l.color = c; l.angle = ang; o = obj(name, l); from mathutils import Vector; o.rotation_euler = Vector(tuple(d)).to_track_quat('Z', 'Y').to_euler(); o.lightgroup = name; return o
for k in ('key', 'star', 'planet', 'space'): bpy.context.view_layer.lightgroups.add(name=k)
flat = lambda d, up: unit((np.asarray(d) - NRM * (np.asarray(d) @ NRM)) / np.linalg.norm(np.asarray(d) - NRM * (np.asarray(d) @ NRM)) + NRM * np.tan(up * D))
sun('key', flat([-.86, .3, .05], 15), 3.4, (1, .93, .84), .02); sun('star', flat(STAR, 7.5), 4.0, (1, .74, .42), .03)
wo = bpy.data.worlds.new('w'); sc.world = wo; wo.use_nodes = True; wo.node_tree.nodes['Background'].inputs[0].default_value = (.20, .30, .72, 1); wo.node_tree.nodes['Background'].inputs[1].default_value = .42; wo.lightgroup = 'space'
ca = bpy.data.cameras.new('c'); co = obj('c', ca); sc.camera = co; ca.sensor_width = 36; ca.lens = 36 * F / 2240; ca.clip_start = .01
R = sc.render; R.engine = 'CYCLES'; R.resolution_x = int(2240 * K); R.resolution_y = int(1260 * K); R.film_transparent = True; cy = sc.cycles; cy.device = 'CPU'; cy.samples = SPP; cy.max_bounces = 4; cy.diffuse_bounces = 2; cy.glossy_bounces = 2; cy.transmission_bounces = 2; cy.transparent_max_bounces = 8; cy.use_denoising = False; cy.sample_clamp_indirect = 4; R.threads_mode = 'FIXED'; R.threads = 4; R.use_persistent_data = False
R.image_settings.media_type = 'MULTI_LAYER_IMAGE'; R.image_settings.file_format = 'OPEN_EXR_MULTILAYER'; R.image_settings.color_depth = '16'; R.image_settings.exr_codec = 'ZIP'; R.filepath = OUT + '/ring.exr'; t0 = time.time(); bpy.ops.render.render(write_still=True); print('render', round(time.time() - t0, 1))
