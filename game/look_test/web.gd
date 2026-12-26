extends Node3D
## The look test in the browser: the same scene, no recorded picture. The page can ask for a view: window.VIEW = "hit". window.DONE is 1 when it stands. The hit plays slowly in a loop when window.PLAY = 1.
var s: Node3D; var now := ""; var n := 0; var t := 0.0
func _ready() -> void: RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true); _show("match")
func _js(k: String) -> bool: return OS.has_feature("web") and JavaScriptBridge.eval("window.%s?1:0" % k, true) == 1      # LIGHT: the light version, HUD: with the display
func _show(id: String) -> void:
	if s != null: s.queue_free()
	now = id; n = 0; t = 0.0; s = load("res://look_test/scene.gd").new(); add_child(s); s.show_view(id, {"light": _js("LIGHT") or not ResourceLoader.exists("res://look_test/skip/tex/head_a.png"), "display": _js("HUD"), "touch": _js("innerHeight<500")})
func _process(dt: float) -> void:
	n += 1; var w: Variant = JavaScriptBridge.eval("window.VIEW||''", true) if OS.has_feature("web") else ""
	if w is String and w != "" and w != now and s.VIEWS.has(w): _show(w); return
	if s.hit != null and OS.has_feature("web") and JavaScriptBridge.eval("window.PLAY||0", true) == 1: t += minf(dt, 1.0 / 60.0); s.hit.at_time(fmod(t, 0.7))
	if n == 4 and OS.has_feature("web"): JavaScriptBridge.eval("window.DONE='%s';window.INFO='%d draws, %d triangles, %d MB textures, %s'" % [now, get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0), RenderingServer.get_video_adapter_name()])
