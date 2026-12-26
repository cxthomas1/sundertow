class_name CompactJson
extends RefCounted
## JSON that people can read: small lists and dictionaries stay on one line. Numbers without a fraction are written without one.

const WIDE := 150

static func text(v: Variant) -> String: return _t(v, 0) + "\n"
static func _t(v: Variant, deep: int) -> String:
	var one := _one(v)
	if deep > 0 and one.length() <= WIDE and (deep > 1 or one.length() < 100): return one
	var pad := " ".repeat(deep + 1); var rows := PackedStringArray()
	if v is Dictionary:
		for k: String in v: rows.append("%s%s: %s" % [pad, JSON.stringify(k), _t(v[k], deep + 1)])
		return "{\n%s\n%s}" % [",\n".join(rows), " ".repeat(deep)]
	if v is Array:
		for x: Variant in v: rows.append(pad + _t(x, deep + 1))
		return "[\n%s\n%s]" % [",\n".join(rows), " ".repeat(deep)]
	return one
static func _one(v: Variant) -> String:
	var rows := PackedStringArray()
	if v is Dictionary:
		for k: String in v: rows.append("%s: %s" % [JSON.stringify(k), _one(v[k])])
		return "{%s}" % ", ".join(rows)
	if v is Array:
		for x: Variant in v: rows.append(_one(x))
		return "[%s]" % ", ".join(rows)
	if v is float and v == floorf(v) and absf(v) < 1e9: return str(int(v))
	if v is float: return str(snappedf(v, 0.00001))
	return JSON.stringify(v)
