extends SceneTree
var outdir := "/home/hatch/workspace/your_files"
var prefix := "canvas35-"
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
	scene.screen = "transfer"; scene.refresh()
	await snap("transfer")
	scene._new_career(2, "Screenshot Gym")
	var champ = scene.sim.rankings(17)[0]
	# give champion an embedded icon (generated crest, no photo) for the shot
	var img = Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for y in 256:
		for x in 256:
			var d = Vector2(x - 128, y - 128).length()
			img.set_pixel(x, y, Color(0.91, 0.71, 0.24) if d < 110 else Color(0.35, 0.05, 0.08))
	champ["icon_data"] = Marshalls.raw_to_base64(img.save_png_to_buffer())
	champ.mine = true
	scene.open_boxer(int(champ.id))
	await snap("boxer-icon")
	scene.boxer_tab = "Career"; scene.refresh()
	await snap("boxer-career-icon")
	scene.screen = "stable"; scene.refresh()
	await snap("stable")
	scene.screen = "create"; scene.refresh()
	await snap("create")
	quit()
