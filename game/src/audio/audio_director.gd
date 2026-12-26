class_name AudioDirector
extends Node
## Everything heard. Reads the simulation, never writes to it. All mapping and levels: data/audio.json.
## Match: setup(sim) once, then on_events() and tick() after every MatchSim.tick(). Menus: play_ui() and play_music().

signal sounded(sound: String, take: int, x: float)      # every sound that really started (tests, captions)

const DATA := "res://data/audio.json"
const SFX := "res://assets/audio/sfx/%s_%d.wav"
const MUSIC := "res://assets/audio/music/%s.ogg"
const SLIDERS := ["Master", "Music", "SFX", "UI"]
const FRAME := 1.0 / 60.0

class Voice:
	var player: AudioStreamPlayer
	var sound := ""
	var prio := 0
	var born := 0

## Web only. false: the browser plays short sounds itself, at once. true: the engine mixes them, about a tenth of a second later, for iPhones on which the page crashes with the first way. The page decides (web/shell.js, ways)
static var mixed := false
static var _cfg := {}
static var _tracks := {}            # music name -> stream, loop points set
static var _takes := {}             # sound -> Array[AudioStream]
static var _page: JavaScriptObject = null       # the web page around the game: it brings the music that is not in the game's data
static var _came: JavaScriptObject = null
static var _coming := {}            # music name -> true while the page loads it
static var _info := {}              # sound -> merged group settings

var auto_music := true              # start the stage track so that its downbeat falls on GO
var missing := {}                   # sounds asked for that have no file
var unmapped := {}                  # event types nobody planned for
var _rng := RandomNumberGenerator.new()
var _sim: MatchSim
var _voices: Array[Voice] = []
var _ui: Array[AudioStreamPlayer] = []
var _music: Array[AudioStreamPlayer] = []       # two, for cross-fades
var _music_on := 0
var _music_name := ""
var _wait := {}                                 # music that was wanted before it was here: {track, from, since, asked}, times in ms
var _music_fade := [0.0, 0.0]                   # dB per second while a player fades, 0 = steady
var _now := 0
var _last_take := {}
var _last_start := {}
var _ui_last := {}
var _later: Array[Dictionary] = []
var _loops := {}                    # fighter index -> charge loop player
var _cues := {}                     # "fighter/move" -> [[frame, sound], ...]
var _move_seen := {}                # fighter index -> [move id, last frame played]
var _art_vy := {}
var _cinema_frame := -1
var _phase := ""
var _duck := {"db": 0.0, "lp": 0.0, "hold": 0.0, "rel": 0.001, "t": 999.0}
var _duck_db := 0.0
var _duck_lp := 0.0                 # 0 open .. 1 fully at the wanted cut-off
var _paused := false

# ------------------------------------------------------------------ set-up
func _init() -> void:
	name = "AudioDirector"; process_mode = Node.PROCESS_MODE_ALWAYS; _rng.randomize()
	if _cfg.is_empty(): _cfg = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	_build_buses()
	for i in int(_cfg.voices): var v := Voice.new(); v.player = _new_player("Moves"); _voices.append(v)
	for i in 6: _ui.append(_new_player("UI"))
	for i in 2: _music.append(_new_player("MusicDuck")); _music[i].playback_type = AudioServer.PLAYBACK_TYPE_STREAM

func _new_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); p.bus = bus; add_child(p)
	if mixed: p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	return p

## The page says how to play (web_link.gd) after the app has made its director, but before the director is in the tree.
func _enter_tree() -> void:
	if mixed: for v in _voices: v.player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	if mixed: for p in _ui: p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM

## Master <- Music (slider) <- MusicDuck (level, side-chain, low-pass); Master <- SFX (slider) <- Calls, Hits, Moves <- pan steps; Master <- UI.
static func _build_buses() -> void:
	if AudioServer.get_bus_index("MusicDuck") >= 0: return
	var list := [["Music", "Master"], ["SFX", "Master"], ["UI", "Master"], ["MusicDuck", "Music"], ["Calls", "SFX"], ["Hits", "SFX"], ["Moves", "SFX"]]
	var steps: Array = _cfg.pan.steps
	for g in ["Hits", "Moves"]:
		for i in steps.size(): list.append(["%s_%d" % [g, i], g])
	for b: Array in list:
		var i := AudioServer.bus_count; AudioServer.add_bus(i); AudioServer.set_bus_name(i, b[0]); AudioServer.set_bus_send(i, b[1])
		if _cfg.bus_db.has(b[0]): AudioServer.set_bus_volume_db(i, _cfg.bus_db[b[0]])
	for g in ["Hits", "Moves"]:
		for i in steps.size(): var p := AudioEffectPanner.new(); p.pan = steps[i]; AudioServer.add_bus_effect(AudioServer.get_bus_index("%s_%d" % [g, i]), p)
	var duck := AudioServer.get_bus_index("MusicDuck")
	var lp := AudioEffectLowPassFilter.new(); lp.cutoff_hz = 20000.0; lp.resonance = 0.5; lp.db = AudioEffectFilter.FILTER_12DB; AudioServer.add_bus_effect(duck, lp); AudioServer.set_bus_effect_enabled(duck, 0, false)
	var c := AudioEffectCompressor.new(); c.threshold = -14.0; c.ratio = 2.0; c.attack_us = 2000.0; c.release_ms = 220.0; c.sidechain = "Hits"; AudioServer.add_bus_effect(duck, c)
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -1.4; lim.release = 0.08; AudioServer.add_bus_effect(0, lim)
	for s in SLIDERS: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(s), _slider_db(_cfg.slider[s]))

static func _slider_db(v: float) -> float: return linear_to_db(maxf(0.0001, v * v))      # squared: half way sounds about half as loud

## bus: "Master", "Music", "SFX" or "UI". v: 0..1
func set_volume(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0 or not bus in SLIDERS: push_warning("AudioDirector: no slider " + bus); return
	AudioServer.set_bus_volume_db(i, _slider_db(clampf(v, 0.0, 1.0))); AudioServer.set_bus_mute(i, v <= 0.001)

func get_volume(bus: String) -> float: return sqrt(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))))

## Loads every effect once, so that nothing is read from disk during a match. Safe to call again.
static func warm_up() -> void:
	if _cfg.is_empty(): _cfg = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	for f in ResourceLoader.list_directory("res://assets/audio/sfx"):
		if f.ends_with("_1.wav"): _get_takes(f.trim_suffix("_1.wav"))

static func _get_takes(sound: String) -> Array:
	if not _takes.has(sound):
		var a := []; var k := 1
		while ResourceLoader.exists(SFX % [sound, k]): a.append(load(SFX % [sound, k])); k += 1
		if sound == "charge_loop":
			for s: AudioStreamWAV in a: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = roundi(s.get_length() * s.mix_rate)
		_takes[sound] = a
	return _takes[sound]

static func _get_info(sound: String) -> Dictionary:
	if not _info.has(sound):
		var best := ""
		for k: String in _cfg.sounds:
			if sound.begins_with(k) and k.length() > best.length(): best = k
		var e: Variant = _cfg.sounds.get(best, "body"); var g: Dictionary = _cfg.groups[e[0] if e is Array else e].duplicate()
		if e is Array: g.merge(e[1], true)
		_info[sound] = g
	return _info[sound]

## Call when a match begins (again for every rematch).
func setup(sim: MatchSim) -> void:
	_sim = sim; _now = 0; _phase = ""; _paused = false; _cinema_frame = -1
	for d in [_last_start, _move_seen, _art_vy, _cues]: d.clear()
	_later.clear(); _stop_loops(); warm_up()
	if auto_music:
		if _music_name != "": stop_music(0.25)
		_get_music(_track_for(sim))

# ------------------------------------------------------------------ events
func on_events(sim: MatchSim, events: Array) -> void:
	for e: Dictionary in events:
		var t: String = e.type; var x := _event_x(sim, e)
		match t:
			"hit": _hit(e, x)
			"launch": var kb: float = e.get("kb", 90.0); var th: Array = _cfg.launch_kb; play("launch_%d" % (1 if kb < th[0] else (2 if kb < th[1] else 3)), x)
			"swing": _play_named(_swing_of(sim, e), x)
			"move": _move_seen[e.fighter] = [e.id, 0]
			"footstep": _step(sim.fighters[e.fighter], int(e.foot))
			"spawn", "despawn": _article_event(e, t, x)
			"fx":
				var map: Dictionary = _fighter_cfg(sim, e.get("fighter", -1)).get("fx", {}); var s: String = map.get(e.name, e.name)
				if s == "" or not _get_takes(s).is_empty(): _play_named(s, x)
				else: unmapped["fx:" + s] = true
			_:
				var own: Dictionary = _fighter_cfg(sim, e.get("fighter", -1)).get("events", {})
				if own.has(t): _play_rule(own[t], e, x)
				elif _cfg.events.has(t): _play_rule(_cfg.events[t], e, x)
				elif not t in _cfg.silent: unmapped[t] = true
		if _cfg.duck.has(t): duck(t)

func _event_x(sim: MatchSim, e: Dictionary) -> float:
	if e.get("at") is Vector2: return e.at.x
	for k in ["fighter", "victim", "a", "winner"]:
		var i: int = e.get(k, -1)
		if i >= 0 and i < sim.fighters.size(): return sim.fighters[i].pos.x
	return 0.0

func _hit(e: Dictionary, x: float) -> void:
	var fx: String = e.get("effect", "blunt"); fx = _cfg.alias.effect.get(fx, fx); var lv := clampi(int(e.get("level", 1)), 0, 3); var big: bool = e.get("big", false)
	var s := "hit_%s_%d" % [fx, lv]
	if _get_takes(s).is_empty(): missing[s] = true; s = "hit_blunt_%d" % lv
	play(s, x, _cfg.big_hit.vol if big else 0.0, _cfg.big_hit.pitch if big else 0.0)
	if lv == 3: duck("hit_3")

func _play_rule(rule: Variant, e: Dictionary, x: float) -> void:
	if rule is Array:
		for r in rule: _play_rule(r, e, x)
	elif rule is String: _play_named(rule, x)
	elif rule.has("key"): _play_named(rule[str(e.get(rule.key, false)).to_lower()], x)
	elif rule.get("delay", 0) > 0: _later.append({"at": _now + int(rule.delay), "play": rule.play, "x": x, "vol": rule.get("vol", 0.0)})
	else: _play_named(rule.play, x, rule.get("vol", 0.0))

func _fighter_cfg(sim: MatchSim, i: int) -> Dictionary:
	return _cfg.fighters.get(sim.fighters[i].id, {}) if i >= 0 and i < sim.fighters.size() else {}

func _swing_of(sim: MatchSim, e: Dictionary) -> String:
	var own: Dictionary = _fighter_cfg(sim, e.fighter).get("swing", {}); var id: String = e.get("id", "")
	return own[id] if own.has(id) else _cfg.swing.get(id, _cfg.swing.default)

func _article_event(e: Dictionary, t: String, x: float) -> void:
	var c: Dictionary = _cfg.articles.get(e.get("kind", ""), {}); var s: Variant = c.get(t, "")
	if s is Dictionary: s = s.get(e.get("reason", ""), "")
	_play_named(s, x)

# ------------------------------------------------------------------ every simulation tick
func tick(sim: MatchSim) -> void:
	_now += 1
	if sim.phase != _phase: _on_phase(sim, _phase, sim.phase); _phase = sim.phase
	if auto_music and _phase == "ready" and _music_name == "": _start_stage_music(sim)
	for i in range(_later.size() - 1, -1, -1):
		var q: Dictionary = _later[i]
		if _now >= q.at: _play_named(q.play, q.x, q.vol); _later.remove_at(i)
	for f: SimFighter in sim.fighters: _charge(f); _move_cues(sim, f)
	_articles(sim); _cinema(sim)

func _on_phase(_s: MatchSim, _from: String, to: String) -> void:
	match to:
		"ready": play("call_ready")
		"fight": play("call_go")
		"over": _stop_loops(); play("call_game"); stop_music(1.4)
		"done": _stop_loops()

func _start_stage_music(sim: MatchSim) -> void:
	var track := _track_for(sim); var m: Dictionary = _cfg.music[track]
	var lead := float(m.get("go_beat", 0)) * 60.0 / float(m.bpm); var left := sim.phase_left * FRAME
	if left <= lead: play_music(track, 0.0, maxf(0.0, lead - left))

func _track_for(sim: MatchSim) -> String: return _cfg.stage_music.get(sim.stage.id if sim.stage != null else "", _cfg.stage_music.default)

func _charge(f: SimFighter) -> void:
	var on: bool = f.charge > 0.0 and f.get("holding") == true and not f.dead; var p: AudioStreamPlayer = _loops.get(f.index)
	if on:
		if p == null: p = _new_player("Moves"); p.stream = _get_takes("charge_loop")[0]; _loops[f.index] = p
		if not p.playing: p.volume_db = -14.0; p.play()
		p.bus = _pan_bus("Moves", f.pos.x, 1.0); p.pitch_scale = 1.0 + 0.55 * f.charge * f.charge; p.volume_db = minf(p.volume_db + 3.0, -6.0 + 7.0 * f.charge)
	elif p != null and p.playing:
		p.volume_db -= 9.0
		if p.volume_db < -45.0: p.stop()

func _stop_loops() -> void:
	for p: AudioStreamPlayer in _loops.values(): p.stop()

func _move_cues(sim: MatchSim, f: SimFighter) -> void:
	if f.move.is_empty() or f.state != "attack" or f.hitlag > 0: return
	var id: String = f.move.id; var seen: Array = _move_seen.get(f.index, ["", 0])
	if seen[0] != id: seen = [id, 0]
	if f.move_frame > seen[1]:
		for c: Array in _get_cues(sim, f, id):
			if c[0] > seen[1] and c[0] <= f.move_frame: _play_named(c[1], f.pos.x)
		_move_seen[f.index] = [id, f.move_frame]

## Cue marks are read from the move data, so a move can be retimed without touching the sound.
func _get_cues(sim: MatchSim, f: SimFighter, id: String) -> Array:
	var key := f.id + "/" + id
	if not _cues.has(key):
		var out := []
		for c: Array in _fighter_cfg(sim, f.index).get("cues", {}).get(id, []):
			var n := _mark(f.move, c[0])
			if n > 0: out.append([n, c[1]])
		_cues[key] = out
	return _cues[key]

static func _mark(m: Dictionary, w: Variant) -> int:
	if w is float or w is int: return int(w)
	var a: PackedStringArray = String(w).split(":"); var k := a[0]; var v := a[1] if a.size() > 1 else ""
	match k:
		"motion": var l: Array = m.get("motion", []); return int(l[int(v)].frames[0]) if int(v) < l.size() else 0
		"hit": var l: Array = m.get("hitboxes", []); return int(l[int(v)].frames[0]) if int(v) < l.size() else 0
		"spawn", "recall", "fetch": return int(m.get(k, {}).get("frame", 0))
		"zip": return int(m.get("zip", {}).get("frames", [0])[0])
		"release": return int(m.get("throw", {}).get("release", 0))
	return 0

func _cinema(sim: MatchSim) -> void:
	var c: Dictionary = sim.cinema
	if c.is_empty(): _cinema_frame = -1; return
	var f: SimFighter = sim.fighters[c.owner]; var n := int(c.get("frame", 0))
	if n == _cinema_frame: return
	for q: Array in _fighter_cfg(sim, c.owner).get("cues", {}).get("ultimate", []):
		if q[0] is String and q[0].begins_with("cinema:"):
			var at := int(f.data.moves.get("ultimate", {}).get("ultimate", {}).get(q[0].substr(7), -1))
			if at > _cinema_frame and at <= n: _play_named(q[1], f.pos.x)
	_cinema_frame = n

func _step(f: SimFighter, foot: int) -> void:
	var c: Dictionary = _cfg.fighters.get(f.id, {}); var own: Array = c.get("step_sounds", _cfg.step_sounds_default)
	if c.has("part") and f.vars.get(c.part, true) == false: own = c.step_off_sounds
	play(own[foot % 2], f.pos.x, -3.0 if f.state == "walk" else 0.0)

func _articles(sim: MatchSim) -> void:
	for a: SimArticle in sim.articles:
		var c: Dictionary = _cfg.articles.get(a.kind, {}); var was: float = _art_vy.get(a.id, 0.0)
		if c.get("bounce", "") != "" and a.hitlag <= 0 and was < -0.45 and a.vel.y > -0.05: play(c.bounce, a.pos.x, clampf(-was * 2.0 - 3.0, -4.0, 3.0))
		_art_vy[a.id] = a.vel.y

# ------------------------------------------------------------------ voices
func _play_named(s: Variant, x: float, vol := 0.0) -> void:
	if s is String and s != "": play(s, x, vol)

## One sound now. "name#2" asks for take 2. x is a place on stage in u. vol in dB, pitch in semitones, both on top of the data file.
func play(sound: String, x := 0.0, vol := 0.0, pitch := 0.0) -> void:
	if not is_inside_tree(): return
	var want := -1; var h := sound.find("#")
	if h >= 0: want = int(sound.substr(h + 1)) - 1; sound = sound.left(h)
	var takes := _get_takes(sound)
	if takes.is_empty(): missing[sound] = true; return
	var g := _get_info(sound)
	if _now - int(_last_start.get(sound, -9999)) < int(g.gap): return          # same thing on the same tick: once is enough
	var v := _get_voice(sound, int(g.prio), int(g.max))
	if v == null: return
	var k := want if want >= 0 and want < takes.size() else _pick(sound, takes.size())
	if g.has("seq"): k = posmod(int(_last_take.get(sound, -1)) + 1, takes.size()) if _now - int(_last_start.get(sound, -9999)) <= int(g.seq) else 0; _last_take[sound] = k
	_last_start[sound] = _now
	v.sound = sound; v.prio = int(g.prio); v.born = _now
	var p := v.player; p.stream = takes[k]; p.bus = _pan_bus(g.bus, x, g.pan) if g.bus in ["Hits", "Moves"] else String(g.bus)
	p.volume_db = vol + _rng.randf_range(-g.vol, g.vol) * 0.5; p.pitch_scale = pow(2.0, (pitch + _rng.randf_range(-g.pitch, g.pitch)) / 12.0); p.play()
	sounded.emit(sound, k + 1, x)

func _pick(sound: String, n: int) -> int:
	if n < 2: return 0
	var last: int = _last_take.get(sound, -1); var k := _rng.randi_range(0, n - 2 if last >= 0 else n - 1)
	if last >= 0 and k >= last: k += 1
	_last_take[sound] = k; return k

func _get_voice(sound: String, prio: int, cap: int) -> Voice:
	var free: Voice = null; var weak: Voice = null; var old: Voice = null; var same := 0
	for v in _voices:
		if not v.player.playing: free = v if free == null else free; continue
		if v.sound == sound: same += 1; old = v if old == null or v.born < old.born else old
		if weak == null or v.prio < weak.prio or (v.prio == weak.prio and v.born < weak.born): weak = v
	if same >= cap: return old
	if free != null: return free
	return weak if weak.prio <= prio else null

static func _pan_bus(group: String, x: float, amount: float) -> String:
	var n: int = _cfg.pan.steps.size(); var q := clampf(x / float(_cfg.pan.width), -1.0, 1.0) * amount
	return "%s_%d" % [group, roundi((q * 0.5 + 0.5) * (n - 1))]

func voices_playing() -> int:
	var n := 0
	for v in _voices: n += int(v.player.playing)
	return n

# ------------------------------------------------------------------ menus
## Short names from the "ui" table: move, confirm, back, error, slide, lock, pause, start, tick, ready, go, game. Any sound file name works too.
func play_ui(sound: String) -> void:
	if not is_inside_tree(): return
	var s: String = _cfg.ui.get(sound, sound); var takes := _get_takes(s)
	if takes.is_empty(): missing[s] = true; return
	var ms := Time.get_ticks_msec()
	if ms - int(_ui_last.get(s, -9999)) < int(_cfg.ui_gap_ms): return
	_ui_last[s] = ms; var p := _ui[0]
	for q in _ui:
		if not q.playing: p = q; break
	var k := _pick(s, takes.size()); p.stream = takes[k]; p.play(); sounded.emit(s, k + 1, 0.0)

## Pause menu open: music steps back behind a door. Loops stop.
func set_paused(on: bool) -> void:
	_paused = on
	if on: _stop_loops()

# ------------------------------------------------------------------ music
## Names from the "music" table: battle, menu, results, victory, theme. Asking for the track that already plays does nothing.
func play_music(track: String, fade := 0.4, from := 0.0) -> void:
	if not is_inside_tree() or (_music_name == track and (_music[_music_on].playing or not _wait.is_empty())): return
	var s := _get_music(track)
	if s == null and _coming.has(track): stop_music(fade); _music_name = track; var ms := Time.get_ticks_msec(); _wait = {"track": track, "from": from, "since": ms, "asked": ms}; return
	if s == null: missing["music:" + track] = true; return
	var cut := fade <= 0.0 or not _music[_music_on].playing
	stop_music(fade); _music_on = 1 - _music_on; _music_name = track
	var p := _music[_music_on]; p.stream = s; p.volume_db = 0.0 if cut else -30.0; _music_fade[_music_on] = 0.0 if cut else 30.0 / fade; p.play(from)

static func _get_music(track: String) -> AudioStreamOggVorbis:
	var m: Dictionary = _cfg.music.get(track, {}); var path: String = MUSIC % m.get("file", track)
	if not _tracks.has(track):
		if not ResourceLoader.exists(path): _ask_page(track); return null
		_keep(track, load(path))
	return _tracks[track]

static func _keep(track: String, s: AudioStreamOggVorbis) -> void:
	var m: Dictionary = _cfg.music.get(track, {}); s.loop = m.get("end_beat", 0) > 0
	if s.loop: s.bpm = m.bpm; s.beat_count = int(m.end_beat); s.loop_offset = float(m.loop_beat) * 60.0 / float(m.bpm)
	_tracks[track] = s

## On the web most music is not in the game's data (web/slim.py takes it out): the page loads it on the side, while the game already runs, and hands it over (web/shell.js).
static func _ask_page(track: String) -> void:
	if not OS.has_feature("web") or _coming.has(track) or not _cfg.music.has(track): return
	if _page == null: _page = JavaScriptBridge.get_interface("Shell"); _came = JavaScriptBridge.create_callback(_music_came)
	if _page != null and _page.music(_cfg.music[track].get("file", track), _came): _coming[track] = true

static func _music_came(a: Array) -> void:
	for track: String in _coming.keys():
		if _cfg.music[track].get("file", track) != String(a[0]): continue
		_coming.erase(track)
		if a[1] == null: continue
		var s := AudioStreamOggVorbis.load_from_buffer(JavaScriptBridge.js_buffer_to_packed_byte_array(a[1]))
		if s != null: _keep(track, s)

## The wanted music is here at last: it goes on where it would be by now, so that its downbeat still falls on GO.
func _start_late() -> void:
	var track: String = _wait.track; var s: AudioStreamOggVorbis = _tracks.get(track); var ms := Time.get_ticks_msec()
	if s == null:
		if ms - int(_wait.asked) > 4000: _wait.asked = ms; _ask_page(track)          # the way was cut: try again
		return
	var at: float = float(_wait.from) + (ms - int(_wait.since)) / 1000.0; _wait = {}
	if s.loop: var end := s.beat_count * 60.0 / s.bpm; at = at if at < end else s.loop_offset + fmod(at - end, end - s.loop_offset)
	elif at > s.get_length() - 1.0: return
	play_music(track, 0.5, at)

func stop_music(fade := 0.8) -> void:
	_music_name = ""; _wait = {}; var p := _music[_music_on]
	if fade <= 0.0: p.stop()
	elif p.playing: _music_fade[_music_on] = -48.0 / fade

func music_name() -> String: return _music_name
func music_position() -> float: return _music[_music_on].get_playback_position() + AudioServer.get_time_since_last_mix()

## Push the music down for a moment. what: a name from the "duck" table. A weaker request never lifts a stronger one.
func duck(what: String) -> void:
	var d: Dictionary = _cfg.duck.get(what, {})
	if d.is_empty() or d.db > _duck_target(): return
	_duck = {"db": d.db, "lp": float(d.lowpass), "hold": d.hold * FRAME, "rel": maxf(0.01, d.release * FRAME), "t": 0.0}

func _duck_target() -> float: return _duck.db * (1.0 - smoothstep(0.0, 1.0, clampf((_duck.t - _duck.hold) / _duck.rel, 0.0, 1.0)))

func _process(delta: float) -> void:
	_duck.t += delta
	if not _wait.is_empty(): _start_late()
	for i in 2:
		if _music_fade[i] == 0.0: continue
		var p := _music[i]; p.volume_db = minf(0.0, p.volume_db + _music_fade[i] * delta)
		if p.volume_db >= 0.0: _music_fade[i] = 0.0
		elif _music_fade[i] < 0.0 and p.volume_db < -46.0: p.stop(); _music_fade[i] = 0.0
	var want := _duck_target(); var cut: float = _duck.lp
	if _paused: want = minf(want, _cfg.duck.pause.db); cut = _cfg.duck.pause.lowpass
	_duck_db = move_toward(_duck_db, want, delta * 300.0) if want < _duck_db else want
	var open := want > -0.05 and _duck_db > -0.05; var bus := AudioServer.get_bus_index("MusicDuck")
	_duck_lp = move_toward(_duck_lp, 0.0 if open or cut <= 0.0 else clampf(want / minf(-0.1, _duck.db if not _paused else want), 0.0, 1.0), delta * 14.0)
	AudioServer.set_bus_volume_db(bus, float(_cfg.bus_db.MusicDuck) + _duck_db)
	if AudioServer.is_bus_effect_enabled(bus, 0) != (_duck_lp > 0.001): AudioServer.set_bus_effect_enabled(bus, 0, _duck_lp > 0.001)
	if _duck_lp > 0.001: (AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter).cutoff_hz = 18000.0 * pow(maxf(200.0, cut) / 18000.0, _duck_lp)
