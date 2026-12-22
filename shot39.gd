extends SceneTree
var outdir := "/home/hatch/workspace/your_files"
var prefix := "canvas39-"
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
	scene._new_career(2, "Screenshot Gym")
	var sim = scene.sim
	sim.money = 5000000
	var ranked = sim.rankings(14)
	var mine = ranked[2]
	var opp = ranked[0]
	mine.mine = true
	scene._start_fight(int(mine.id), int(opp.id))
	await snap("tape")
	scene.fight_stage = "rules"
	scene.refresh()
	await snap("rules")
	scene.fight_stage = "corner"
	scene.refresh()
	await snap("corner")
	await process_frame
	scene.scroll.scroll_vertical = 1500
	await snap("fightplan")
	scene._begin_round()
	scene.playback_t = 0.46
	scene.playback_paused = true
	scene.refresh()
	await snap("ringside")
	scene._finish_playback()
	await snap("corner-after-round")
	scene._sim_to_finish()
	if scene.fight_result.is_empty():
		scene.fight_result = sim.apply_result(scene.fight)
	scene.fight_stage = "earnings"
	scene.refresh()
	await snap("earnings")
	quit()
