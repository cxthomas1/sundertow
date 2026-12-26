extends Node3D
## The finished look test: Skip, High Five and Humph together on the Ice Road, lit as one picture. The same script draws the pictures (take.gd) and runs in the browser (web.gd).
## Use:  var s = load("res://look_test/scene.gd").new(); viewport.add_child(s); s.show_view("match")
## Views and places are plain numbers below, in game units (1 u = 0.1 Godot units).
const DIR := "res://look_test/"
const Q := preload("res://look_test/quality.gd")
const Display := preload("res://look_test/display.gd")
# at = middle of the picture, h = height of the picture, who = [figure, pose, x, y, turn in degrees]
const VIEWS := {
	"match": {"at": Vector2(-17.0, 12.8), "h": 86.0, "who": [["skip", "kick", -31.0, 3.0, 0.0], ["high_five", "strike", 0.5, 0.0, 0.0], ["humph", "hover", 13.0, 19.0, 0.0]]},      # the usual height of the picture in the real game, at the same place as out/world/game_arena_b_hud_1080.png
	"near": {"at": Vector2(-15.0, 9.8), "h": 78.0, "who": [["skip", "kick", -31.0, 3.0, 0.0], ["high_five", "strike", 0.5, 0.0, 0.0], ["humph", "hover", 13.0, 19.0, 0.0]]},      # the closest the real camera ever comes
	"far": {"at": Vector2(0.0, 26.0), "h": 188.0, "who": [["skip", "kick", -31.0, 3.0, 0.0], ["high_five", "strike", 0.5, 0.0, 0.0], ["humph", "hover", 72.0, 40.0, 0.0]]},      # the widest
	"phone": {"at": Vector2(-15.5, 11.2), "h": 71.7, "who": [["skip", "kick", -31.0, 3.0, 0.0], ["high_five", "strike", 0.5, 0.0, 0.0], ["humph", "hover", 13.0, 19.0, 0.0]]},      # on a phone everything is 1.2 times as large (game/data/camera.json, touch_size): 86 / 1.2
	"phone_far": {"at": Vector2(0.0, 24.0), "h": 156.7, "who": [["skip", "kick", -31.0, 3.0, 0.0], ["high_five", "strike", 0.5, 0.0, 0.0], ["humph", "hover", 60.0, 36.0, 0.0]]},      # 188 / 1.2
	"close": {"at": Vector2(0.0, 10.5), "h": 36.0, "near": true, "who": [["skip", "stand", -17.0, 0.0, 0.0], ["high_five", "ready", 1.5, 0.0, 0.0], ["humph", "hover", 19.0, 2.2, 0.0]]},
	"hit": {"at": Vector2(-6.2, 11.4), "h": 32.0, "roll": -0.05, "near": true, "who": [["skip", "kick", -11.4, 3.6, 0.0], ["humph", "hit", -3.3, 6.5, 0.0, -2.2]], "blow": {"at": Vector2(-2.2, 14.1), "dir": Vector2(1.0, 0.32), "t": 0.085, "way": [Vector2(-9.0, 3.4), Vector2(-5.6, 5.0), Vector2(-3.4, 8.6), Vector2(-2.6, 13.2)], "wide": 3.6}},
	"skip": {"at": Vector2(-1.0, 8.6), "h": 19.5, "near": true, "who": [["skip", "stand", 0.0, 0.0, 0.0]]},
	"skip_kick": {"at": Vector2(0.0, 10.5), "h": 24.0, "near": true, "who": [["skip", "kick", 0.0, 2.2, 0.0]]},
	"skip_face": {"at": Vector2(-0.3, 15.0), "h": 4.3, "near": true, "who": [["skip", "stand", 0.0, 0.0, -10.0]]},
	"high_five": {"at": Vector2(0.5, 10.0), "h": 24.0, "near": true, "who": [["high_five", "ready", 0.0, 0.0, 0.0]]},
	"humph": {"at": Vector2(0.2, 7.7), "h": 17.5, "near": true, "who": [["humph", "hover", 0.0, 0.0, 0.0]]},
}
const MIDDLE := {"skip/kick": 0.5, "high_five/strike": 0.5}; const WIDE := {"skip": 4.8, "high_five": 6.6, "humph": 4.0}      # where the weight of the body lies and how wide it is, for the soft spot below
const FEET := {"high_five/strike": [[-5.0, 2.8], [5.5, 2.4]], "high_five/ready": [[-3.5, 2.6], [3.5, 2.6]], "humph/hover": [[-1.2, 1.6], [1.6, 1.6]]}      # where a sole touches or nearly touches, with half its width
var road: Node3D; var hit: Node3D; var figures := {}; var o := {}

func show_view(id: String, opt := {}) -> void:
	Q.on = opt.get("light", Q.on)      # the light version for phones
	o = opt; var q := id.split(":"); var v: Dictionary = VIEWS[id] if q.size() < 7 else {"at": Vector2(float(q[4]), float(q[5])), "h": float(q[6]), "near": float(q[6]) < 40.0, "who": [[q[1], q[2], 0.0, 0.0, float(q[3])]]}      # name:figure:pose:turn:x:y:height for a free look
	road = load(DIR + "arena/ice_road.gd").new(); add_child(road); road.setup(opt.get("road", {"mirror": not Q.on}))
	for w: Array in v.who: put(w[0], w[1], Vector2(w[2], w[3]), w[4], w[5] if w.size() > 5 else 0.0)
	road.view(v.at, v.h, v.get("roll", 0.0)); road.advance(1.5)
	if v.get("near", false): road.depth(1.8)
	if opt.get("display", false): show_display(v)
	if v.has("blow"): hit = load(DIR + "hit/hit.gd").new(); hit.setup(road, v.blow.at, v.blow.dir); road.add_child(hit); hit.band(PackedVector2Array(v.blow.way), v.blow.wide); hit.at_time(opt.get("t", v.blow.t))

## The display of the fight over the picture: damage, cores (lives), markers above the heads
const HEADS := {"skip/kick": Vector2(-2.6, 17.4), "skip/stand": Vector2(0, 17.6), "high_five/strike": Vector2(-1.4, 20.6), "high_five/ready": Vector2(0, 21.5), "humph/hover": Vector2(-0.6, 16.6), "humph/hit": Vector2(3.4, 14.5)}
const STATE := {"skip": [34, 3], "high_five": [72, 2], "humph": [118, 2]}
func show_display(v: Dictionary) -> void:
	var d := Display.new(); d.cam = road.cam; d.big = o.get("big", 1.0); d.touch = o.get("touch", false)
	for w: Array in v.who: var h: Vector2 = HEADS.get(w[0] + "/" + w[1], Vector2(0, 18)); d.list.append([w[0], STATE[w[0]][0], STATE[w[0]][1], Vector3(w[2] + h.x, w[3] + h.y, 0) * 0.1])
	add_child(d)

func put(who: String, pose: String, at: Vector2, turn: float, back := 0.0) -> Node3D:
	var n: Node3D; var feet := []
	match who:
		"skip": n = load(DIR + "skip/skip.gd").new(pose)
		"high_five":
			n = load(DIR + "high_five/high_five.gd").new(); n.pose = pose; n.sky = load(DIR + "arena/tex/sky_light.hdr"); n.rim_dir = road.RIM_DIR; n.rim_col = road.RIM_COLOR
		"humph": n = load(DIR + "humph/humph.gd").new(); n.pose = pose
	n.position = Vector3(at.x, at.y, back) * 0.1; n.rotation_degrees.y = turn
	if who == "skip" and pose == "stand": feet = n.soles()
	elif at.y <= 0.0: for f: Array in FEET.get(who + "/" + pose, []): feet.append(Vector3(at.x + f[0], at.y, f[1]))
	road.enter(n, feet, Vector3(at.x + MIDDLE.get(who + "/" + pose, 0.0), at.y, 0.0), WIDE.get(who, 4.6))
	if who == "high_five": for k: Array in [["coat_gain", 2.0], ["rim", 0.6], ["level", 0.82], ["depth", 0.8]]: n.mats["hull"].set_shader_parameter(k[0], k[1])
	figures[who] = n
	var own: Color = Display.WHO[who][3]; road.ring(at.x + MIDDLE.get(who + "/" + pose, 0.0), at.y, WIDE.get(who, 4.6) * 1.15, own)      # a thin ring on the deck and a trace of the same colour in the cold edge: so one finds one's own fighter
	for m: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		var q: Material = m.material_override
		while q is ShaderMaterial: (q as ShaderMaterial).set_shader_parameter("edge_col", Color(0.56, 0.83, 1.0).lerp(own, 0.40)); q = q.next_pass
	if who == "skip": n.look_to(Vector3(0.12, 0.02, 1.0) if pose == "stand" else Vector3(0.85, 0.06, 0.60))      # calm: she looks at you. In a kick: at the one she is going to hit
	return n
