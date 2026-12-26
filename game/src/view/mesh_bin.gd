class_name MeshBin
extends RefCounted
## Reads model.bin of a fighter or a prop, version 1 (32 bit numbers, as they were) and version 2 (compact). Layout and writer: art/sculpt/mesh_bin.mjs.
## The work is done by whole-array calls of the engine: only two short loops run in script, so it is also quick on a phone.
## Gives the toon shader what it expects: CUSTOM0 = local place and part, CUSTOM1 = occlusion, ink width, material, mirrored, CUSTOM2 = local normal.

const HALF := Mesh.ARRAY_CUSTOM_RGBA_HALF
const FULL := Mesh.ARRAY_CUSTOM_RGBA_FLOAT

## -> {mesh: ArrayMesh, tris: int}, or {} when the file is missing or broken. skin: with bones and weights (fighters)
static func load_mesh(path: String, skin: bool) -> Dictionary:
	var a := arrays(path, skin)
	if a.is_empty(): return {}
	var c := HALF if a[Mesh.ARRAY_CUSTOM1] is PackedByteArray else FULL
	var fl := (FULL << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (c << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (c << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl)
	return {"mesh": mesh, "tris": a[Mesh.ARRAY_INDEX].size() / 3}

## The arrays of the one surface, or [] when the file cannot be read.
static func arrays(path: String, skin: bool) -> Array:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null: push_error("MeshBin: no file " + path); return []
	var head := f.get_buffer(16)
	if head.size() < 16 or head.slice(0, 4).get_string_from_ascii() != "SCLP": push_error("MeshBin: not a mesh file: " + path); return []
	var version := head.decode_s32(4); var nv := head.decode_s32(8); var ni := head.decode_s32(12)
	var a: Array = _one(f, nv, ni, skin) if version == 1 else (_two(f, nv, ni, skin) if version == 2 else [])
	if a.is_empty(): push_error("MeshBin: cannot read version %d of %s" % [version, path])
	return a

static func _two(f: FileAccess, nv: int, ni: int, skin: bool) -> Array:
	if f.get_32() != 3: return []
	var size := f.get_32(); var b := f.get_buffer(f.get_length() - f.get_position()).decompress(size, FileAccess.COMPRESSION_BROTLI)
	if b.size() != size: return []
	var blocks := b.decode_s32(0); var bones := (b.decode_s32(4) & 1) != 0; var own := b.decode_s32(8); var scale := 65535.0 / b.decode_s32(12); var step := b.decode_float(16) * 65535.0
	var o := 32; var h := b.slice(o, o + blocks * 80).to_float32_array(); o += blocks * 80
	var l16 := _thirds(b, o, nv); o += nv * 6; var p16 := _thirds(b, o, own); o += own * 6
	var n := Transform3D(Basis.from_scale(Vector3(scale, scale, scale)), Vector3(-1, -1, -1)) * _thirds(b, o, nv); o += nv * 6
	var col := b.slice(o, o + nv * 8); o += nv * 8; var ix := b.slice(o, o + ni * 4).to_int32_array(); o += ni * 4
	var v := PackedVector3Array(); var loc := PackedVector3Array(); var nl := PackedVector3Array(); var part := PackedFloat32Array(); part.resize(blocks); var from := 0; var grid := Basis.from_scale(Vector3(step, step, step))
	for j in blocks:
		var k := j * 20; var first := int(h[k]); var count := int(h[k + 1]); var m := Transform3D(Vector3(h[k + 8], h[k + 9], h[k + 10]), Vector3(h[k + 11], h[k + 12], h[k + 13]), Vector3(h[k + 14], h[k + 15], h[k + 16]), Vector3(h[k + 17], h[k + 18], h[k + 19]))
		var l := Transform3D(grid, Vector3(h[k + 4], h[k + 5], h[k + 6])) * l16.slice(first, first + count); loc.append_array(l)
		if h[k + 3] > 0.5: v.append_array(Transform3D(grid, m.origin) * p16.slice(from, from + count)); from += count
		else: v.append_array(m * l)
		nl.append_array(Transform3D(Basis.from_scale(Vector3(h[k + 7], 1, 1))) * n.slice(first, first + count))
	var c0 := _fourths(loc, Image.FORMAT_RGBAF).to_float32_array()     # the fourth number is the part: it comes last, a block at a time
	for j in blocks:
		var p := h[j * 20 + 2]; var first := int(h[j * 20])
		for i in range(first * 4 + 3, (first + int(h[j * 20 + 1])) * 4, 4): c0[i] = p
	var at := 0
	for i in ni: at += ix[i]; ix[i] = at
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_CUSTOM0] = c0; a[Mesh.ARRAY_CUSTOM1] = col; a[Mesh.ARRAY_CUSTOM2] = _fourths(nl, Image.FORMAT_RGBAH); a[Mesh.ARRAY_INDEX] = ix
	if skin:
		if not bones: return []
		a[Mesh.ARRAY_BONES] = b.slice(o, o + nv * 16).to_int32_array(); o += nv * 16; a[Mesh.ARRAY_WEIGHTS] = b.slice(o, o + nv * 16).to_float32_array()
	return a

## Three 16 bit numbers per point -> vectors of 0..1. A picture is the engine's quickest way to change the number type of a whole array.
static func _thirds(b: PackedByteArray, at: int, count: int) -> PackedVector3Array:
	if count == 0: return PackedVector3Array()
	var im := Image.create_from_data(count, 1, false, Image.FORMAT_RGB16, b.slice(at, at + count * 6)); im.convert(Image.FORMAT_RGBF); return im.get_data().to_vector3_array()

## Vectors -> four numbers per point, the fourth is 1.
static func _fourths(v: PackedVector3Array, format: Image.Format) -> PackedByteArray:
	var im := Image.create_from_data(v.size(), 1, false, Image.FORMAT_RGBF, v.to_byte_array()); im.convert(format); return im.get_data()

static func _one(f: FileAccess, nv: int, ni: int, skin: bool) -> Array:
	var v := f.get_buffer(nv * 12).to_vector3_array(); var n := f.get_buffer(nv * 12).to_vector3_array(); var loc := f.get_buffer(nv * 16).to_float32_array(); var col := f.get_buffer(nv * 16).to_float32_array()
	var bi := f.get_buffer(nv * 16).to_int32_array(); var bw := f.get_buffer(nv * 16).to_float32_array(); var ix := f.get_buffer(ni * 4).to_int32_array(); var nl := PackedFloat32Array(); nl.resize(nv * 4)
	if ix.size() != ni: return []
	for i in nv: var w := n[i]; nl[i*4] = w.x * col[i*4+3]; nl[i*4+1] = w.y; nl[i*4+2] = w.z
	for i in range(0, ni, 3): var t := ix[i+1]; ix[i+1] = ix[i+2]; ix[i+2] = t     # Godot front faces wind clockwise
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_CUSTOM0] = loc; a[Mesh.ARRAY_CUSTOM1] = col; a[Mesh.ARRAY_CUSTOM2] = nl; a[Mesh.ARRAY_INDEX] = ix
	if skin: a[Mesh.ARRAY_BONES] = bi; a[Mesh.ARRAY_WEIGHTS] = bw
	return a
