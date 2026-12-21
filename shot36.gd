extends SceneTree
var outdir := "/home/hatch/workspace/your_files"
var prefix := "canvas36-"
func snap(name: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.save_png(outdir + "/" + prefix + name + ".png")
	print(prefix + name, " ", img.get_size())
func _init() -> void:
	var args = OS.get_cmdline_user_args()
	if args.size() > 0: outdir = args[0]
	if args.size() > 1: prefix = args[1]
	DirAccess.make_dir_recursive_absolute(outdir)
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await snap("title")
	scene.career_cfg.roster = "Real + Journeymen"
	scene.career_cfg.start_year = 2023
	scene.screen = "settings"; scene.refresh()
	await snap("settings-roster")
	scene._new_career(2, "Screenshot Gym")
	scene.sel_div = 10; scene.ranks_page = 3
	scene.screen = "ranks"; scene.refresh()
	await snap("rankings-journeymen")
	# retired legend comeback panel
	var man: Dictionary = {}
	for b in scene.sim.rankings(17):
		if bool(b.get("real", false)) and int(b.age) >= 30 and int(b.age) <= 38:
			man = b; break
	man.mine = true
	scene.sim._retire_boxer(man, "age")
	man.retired_abs = scene.sim.abs_week() - 104
	man.age += 2
	scene.open_boxer(int(man.id))
	scene.boxer_tab = "Career"; scene.refresh()
	await process_frame
	scene.scroll.scroll_vertical = 1400
	await snap("comeback-panel")
	scene.screen = "legacy"; scene.refresh()
	await snap("legacy")
	quit()
