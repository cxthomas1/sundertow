extends SceneTree
## Draws the program's icon with the same kit as everything else: art/shot.sh res://src/ui/icon.gd -- <png>. Not part of the exported game.
func _initialize() -> void:
	await process_frame
	var vp := SubViewport.new(); vp.size = Vector2i(256, 256); vp.transparent_bg = true; vp.msaa_2d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp); var p := HudPart.new(); vp.add_child(p); UiKit.pixel = 1.0
	p.fn = func(ci: CanvasItem) -> void:
		var r := UiKit.plate(Rect2(12, 12, 232, 232), [46, 46, 46, 46]); UiKit.enamel(ci, r, UiKit.TOMATO, {"edge": 11.0, "lit": false})
		for q: PackedVector2Array in UiKit.clip(UiKit._ccw(r), UiKit._ccw(UiParts.p2([0, 141, 256, 114, 256, 256, 0, 256]))): UiKit.fill(ci, q, UiKit.TOMATO2)      # the saw cut
		UiKit.bolt(ci, Vector2(128, 128), 84.0, -0.105, 11.0)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]); print("ok"); quit()
