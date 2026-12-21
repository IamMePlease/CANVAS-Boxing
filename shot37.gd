extends SceneTree
var outdir := "/home/hatch/workspace/your_files"
var prefix := "canvas37-"
func snap(name: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.save_png(outdir + "/" + prefix + name + ".png")
	print(prefix + name, " ", img.get_size())
func _init() -> void:
	root.size = Vector2i(540, 1200)
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await snap("title")
	scene.career_cfg.fight_activity = "Busy"
	scene.screen = "settings"; scene.refresh()
	await process_frame
	scene.scroll.scroll_vertical = 900
	await snap("settings-activity")
	scene._new_career(2, "Screenshot Gym")
	scene.screen = "gym"; scene.refresh()
	await process_frame
	scene.scroll.scroll_vertical = 500
	await snap("gym-activity")
	scene.screen = "howto"; scene.refresh()
	await snap("howto")
	quit()
