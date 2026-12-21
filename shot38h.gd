extends SceneTree
var outdir := "/home/hatch/workspace/your_files"
var prefix := "canvas38h-"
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
	# Give the screenshot a champion-ish profile with footnotes and a request.
	var star = sim.rankings(14)[0]
	sim.add_footnote(star, "Won his first world title in a war.")
	sim.add_footnote(star, "Shared the Fight of the Year with his great rival.")
	scene.sel_boxer = int(star.id)
	scene.screen = "boxer"
	scene.boxer_tab = "Overview"
	scene.refresh()
	await process_frame
	scene.scroll.scroll_vertical = 650
	await snap("boxer-bio")
	scene.boxer_tab = "Attrs"
	scene.refresh()
	await snap("boxer-scouting")
	scene.boxer_tab = "Record"
	scene.refresh()
	await snap("boxer-record")
	var mine_b = sim.boxers[0]
	mine_b.mine = true
	sim._make_fighter_request()
	sim.credibility_add(3.2, "Real title fight booked")
	sim.credibility_add(-1.8, "Soft touch for a contender")
	scene.screen = "gym"
	scene.refresh()
	await process_frame
	scene.scroll.scroll_vertical = 700
	await snap("gym-credibility")
	scene.screen = "legacy"
	scene.refresh()
	await snap("legacy")
	quit()
