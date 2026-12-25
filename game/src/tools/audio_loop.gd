extends SceneTree
## Records what the engine really plays around a loop jump. godot --headless --path game -s res://src/tools/audio_loop.gd -- battle out/audio/loop_battle.wav
var dir: AudioDirector
var rec := AudioEffectRecord.new()
var t := 0
var track := "battle"
var out := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); track = a[0]; out = a[1]; dir = AudioDirector.new(); root.add_child(dir)
	for s in ["Music"]: dir.set_volume(s, 1.0)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), rec)
func _physics_process(_d: float) -> bool:
	t += 1
	if t == 5: rec.set_recording_active(true); var m: Dictionary = AudioDirector._cfg.music[track]; dir.play_music(track, 0.0, float(m.end_beat) * 60.0 / float(m.bpm) - 2.0)
	if t < 5 + 60 * 5: return false
	rec.set_recording_active(false); rec.get_recording().save_to_wav(ProjectSettings.globalize_path("res://").path_join("../" + out)); print(track, " now at %.3f s" % dir.music_position()); return true
