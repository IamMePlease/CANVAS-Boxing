extends SceneTree
## Screenshot every main screen. Usage:
## godot --path . --script shot.gd --resolution 720x1280 -- /tmp/shots720
## (outdir passed after -- ; defaults to your_files)

var outdir := "/home/hatch/workspace/your_files"

func snap(path: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.save_png(path)
	print(path, " ", img.get_size())

func go(scene: Node, scr: String, name: String) -> void:
	scene.screen = scr
	scene.refresh()
	await snap(outdir + "/canvas-" + name + ".png")

func _init() -> void:
	var args = OS.get_cmdline_user_args()
	if args.size() > 0:
		outdir = args[0]
	DirAccess.make_dir_recursive_absolute(outdir)
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await snap(outdir + "/canvas-greeting.png")
	scene.pending_new_slot = 2
	scene.pending_career_name = "Screenshot Gym"
	scene.career_cfg.roster = "Real"
	scene.career_cfg.era = "1970-1979"
	scene.career_cfg.start_year = 1974
	scene.career_cfg.ratings = "BoxRec"
	await go(scene, "settings", "settings-real")
	scene._new_career(2, "Screenshot Gym")
	scene.sel_div = 17
	await go(scene, "ranks", "ranks-1974-heavy")
	scene.scroll.scroll_vertical = 900
	await snap(outdir + "/canvas-ranks-1974-heavy.png")
	# v1.9 BoxRec record table: a real man's record, one row expanded
	var ali = scene.sim.rankings(17)[0]
	scene.sel_boxer = ali.id
	scene.expanded_bout = "%d:0" % int(ali.id)
	await go(scene, "boxer", "record-boxrec")
	scene.scroll.scroll_vertical = 2600
	await snap(outdir + "/canvas-record-boxrec.png")
	scene.expanded_bout = ""
	await go(scene, "recruit", "free-agents")
	scene.career_cfg.roster = "Generated"
	scene.career_cfg.start_year = 2026
	scene._new_career(2, "Screenshot Gym")
	var rec = scene.sim.recruits()
	if not rec.is_empty():
		rec[0].mine = true
	for i in 6:
		scene.sim.advance_week()
	await go(scene, "stable", "stable")
	# hotfix 1.8h: auto-advance bar running at 2x
	scene.auto_speed = 1
	scene.auto_on = true
	scene.auto_msg = ""
	await go(scene, "stable", "auto")
	scene.auto_on = false
	scene.auto_msg = "📨 New eliminator offer for your man. Auto paused."
	await go(scene, "stable", "auto-paused")
	scene.auto_msg = ""
	await go(scene, "cards", "cards")
	scene.sel_div = 17
	await go(scene, "ranks", "ranks")
	scene.sel_scope = "Regional"
	scene.sel_region = "Greece & Balkans"
	scene.sel_div = 10
	await go(scene, "ranks", "regional")
	scene.scroll.scroll_vertical = 1000
	await snap(outdir + "/canvas-regional.png")
	scene.sel_scope = "World"
	await go(scene, "recruit", "recruit")
	await go(scene, "create", "create")
	scene.scroll.scroll_vertical = 1100
	await snap(outdir + "/canvas-create-sliders.png")
	scene.sim.add_custom_belt("Athens Crown", 17, "#e8b830")
	scene.sim.add_custom_venue("Panathenaic Arena", "Athens", "Greek", 5, 45000)
	scene.sim.generate_cpu_offer(true)
	scene.sim.generate_cpu_offer(true)
	await go(scene, "promoters", "offers")
	await go(scene, "promoters", "promoters")
	await go(scene, "editor", "editor")
	await go(scene, "news", "news")
	await go(scene, "legacy", "legacy")
	var ranked = scene.sim.rankings(17)
	# amateur profile: pick an elite amateur if one exists
	var elite = ranked[0]
	for b in scene.sim.boxers:
		if scene.sim.is_elite_amateur(b):
			elite = b
			break
	elite.mine = true
	scene.sel_boxer = elite.id
	await go(scene, "boxer", "amateur")
	scene.sel_boxer = ranked[0].id
	await go(scene, "boxer", "record")
	scene.scroll.scroll_vertical = 1250
	await snap(outdir + "/canvas-attrs.png")
	# corner screen mid-fight, several rounds in so tables have rows
	scene._start_fight(ranked[2].id, ranked[0].id)
	for i in 6:
		if not scene.fight.done:
			scene.sim.fight_round(scene.fight, "Pressure", "Counter")
	# keep fighting until a knockdown count is on screen
	var guard = 0
	while scene.fight.get("last_count", {}).is_empty() and guard < 40:
		guard += 1
		if scene.fight.done:
			scene._start_fight(ranked[3].id, ranked[1].id)
		scene.sim.fight_round(scene.fight, "All-Out Pace", "Pressure")
	if not scene.fight.get("last_count", {}).is_empty():
		scene.count_round_seen = int(scene.fight.last_count.round)
		scene.count_step = 5
	scene.refresh()
	await snap(outdir + "/canvas-count.png")
	scene.count_step = 99
	scene.refresh()
	await snap(outdir + "/canvas-corner.png")
	scene.scroll.scroll_vertical = 1050
	await snap(outdir + "/canvas-scorecards.png")
	quit()
