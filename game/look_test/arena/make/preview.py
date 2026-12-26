"""Clay look at glb files: preview.py <png> <w> <x> <y> <height in u> <samples> <glb>[@x,y] ..."""
import bpy, sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from common import *; from mathutils import Vector
out, w, x, y, h, spp = sys.argv[1], int(sys.argv[2]), *map(float, sys.argv[3:6]), int(sys.argv[6]); bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
for f in sys.argv[7:]:
    f, *at = f.split('@'); bpy.ops.import_scene.gltf(filepath=f)
    if at: a, b = map(float, at[0].split(',')); [setattr(o, 'location', (a * .1, 0, b * .1)) for o in bpy.context.selected_objects if o.parent is None]
C2 = {'ceramic': (.8, .8, .82), 'graphite': (.09, .09, .12), 'steel': (.6, .55, .5), 'seal': (.02, .02, .03)}
for m in bpy.data.materials:
    k = m.name.split('.')[0]
    if k in C2: b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*C2[k], 1); b.inputs['Roughness'].default_value = .35; b.inputs['Metallic'].default_value = 1. if k == 'steel' else 0
l = bpy.data.lights.new('k', 'SUN'); l.energy = 3; l.angle = .05; o = bpy.data.objects.new('k', l); sc.collection.objects.link(o); o.rotation_euler = Vector((-.5, -.75, .8)).to_track_quat('Z', 'Y').to_euler()
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (.45, .5, .8, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = .7
c = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', c); sc.collection.objects.link(co); sc.camera = co; c.sensor_width = 36; c.angle = 2 * math.atan(16 / 9 * math.tan(math.radians(10))); co.location = (x * .1, -h * .1 / (2 * math.tan(math.radians(10))), y * .1); co.rotation_euler = (math.pi / 2, 0, 0)
R = sc.render; R.engine = 'CYCLES'; R.resolution_x = w; R.resolution_y = w * 9 // 16; sc.cycles.samples = spp; sc.cycles.max_bounces = 3; sc.cycles.device = 'CPU'; R.filepath = out; sc.view_settings.view_transform = 'AgX'; bpy.ops.render.render(write_still=True)
