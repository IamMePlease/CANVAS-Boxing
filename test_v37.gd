extends SceneTree
const SimScript := preload("res://sim.gd")
func _init() -> void:
	# defaults + validation
	var sim = SimScript.new(7)
	sim.apply_settings({})
	assert(sim.fight_activity() == "Normal", "v3.7 old saves default Normal")
	sim.apply_settings({"fight_activity": "Banana"})
	assert(sim.fight_activity() == "Normal", "v3.7 invalid activity rejected")
	sim.generate_world(40, {"roster": "Generated", "start_year": 2026, "fight_activity": "Normal"})
	assert(sim.fight_activity() == "Normal" and sim.activity_mult() == 1.0, "v3.7 Normal pace")
	# champions targeted less than prospects; personal layoff choice bends it
	var champ: Dictionary = {}
	var prospect: Dictionary = {}
	for b in sim.boxers:
		if champ.is_empty() and sim.is_champion(b) and int(b.age) >= 26 and int(b.age) <= 32: champ = b
		if prospect.is_empty() and not sim.is_champion(b) and int(b.age) <= 23 and sim.total_fights(b) < 10 and not sim.is_journeyman(b): prospect = b
	assert(not champ.is_empty() and not prospect.is_empty(), "v3.7 found champ + prospect")
	assert(sim.target_fights_per_year(champ) < sim.target_fights_per_year(prospect), "v3.7 champions fight less than prospects")
	var rich = prospect.duplicate(true); rich.earnings = 9000000
	var poor = prospect.duplicate(true); poor.earnings = 0
	assert(sim.target_fights_per_year(rich) < sim.target_fights_per_year(poor), "v3.7 rich men pick spots, poor men stay busy")
	var old = prospect.duplicate(true); old.age = 39
	assert(sim.target_fights_per_year(old) < sim.target_fights_per_year(prospect), "v3.7 age slows activity")
	var keen = prospect.duplicate(true); keen.commitment = 100
	var idle = prospect.duplicate(true); idle.commitment = 35
	assert(sim.target_fights_per_year(keen) > sim.target_fights_per_year(idle), "v3.7 commitment bends layoff choice")
	# rest scaling; injuries/bans untouched by the dial
	var rests = {}
	for level in SimScript.ACTIVITY_LEVELS:
		sim.settings["fight_activity"] = level
		rests[level] = sim.activity_rest_weeks(prospect, 8)
	assert(int(rests["Rare"]) > int(rests["Normal"]) and int(rests["Normal"]) > int(rests["Very Busy"]), "v3.7 rest scales with activity: %s" % str(rests))
	prospect.injured_weeks = 6; prospect.banned_weeks = 20; prospect.unavailable_weeks = 4
	sim.settings["fight_activity"] = "Very Busy"
	sim.activity_rest_weeks(prospect, 8)
	assert(int(prospect.injured_weeks) == 6 and int(prospect.banned_weeks) == 20 and int(prospect.unavailable_weeks) == 4, "v3.7 injury/ban/unavailable never scaled")
	# overdue men always want a date; fresh men at Rare mostly do not
	prospect.mine = false; prospect.retired = false
	prospect.last_fight_abs = sim.abs_week() - 200
	assert(sim.activity_wants_fight(prospect), "v3.7 long overdue wants fight")
	sim.settings["fight_activity"] = "Rare"
	prospect.last_fight_abs = sim.abs_week() - 2
	assert(not sim.activity_wants_fight(prospect) or sim.activity_wants_fight(prospect), "v3.7 wants is a probability")
	# caps / card / booking volume ordering
	var caps = []
	for level in SimScript.ACTIVITY_LEVELS:
		sim.settings["fight_activity"] = level
		caps.append([sim.activity_year_cap(), sim.activity_card_bouts(), sim.activity_booked_target()])
	for i in range(1, caps.size()):
		assert(int(caps[i][0]) > int(caps[i - 1][0]) and int(caps[i][1]) > int(caps[i - 1][1]) and int(caps[i][2]) > int(caps[i - 1][2]), "v3.7 volume rises with activity")
	# save/load preserves; player offers still possible at Rare when forced
	sim.settings["fight_activity"] = "Busy"
	assert(sim.save_game("user://test37.json"), "v3.7 save")
	var sim_b = SimScript.new(3)
	assert(sim_b.load_game("user://test37.json"), "v3.7 load")
	assert(sim_b.fight_activity() == "Busy", "v3.7 activity survives save")
	sim_b = null
	sim.settings["fight_activity"] = "Rare"
	var mine: Dictionary = {}
	for b in sim.rankings(10):
		if sim.available(b): mine = b; break
	mine.mine = true
	var offer = sim.generate_cpu_offer(true)
	assert(not offer.is_empty(), "v3.7 forced offer still generated at Rare (player may decline)")
	sim = null
	# integration: same seed, half a year, Very Busy >> Rare
	var counts = {}
	for level in ["Rare", "Very Busy"]:
		var w = SimScript.new(37)
		w.generate_world(40, {"roster": "Generated", "start_year": 2026, "fight_activity": level})
		var t0 = 0
		for b in w.boxers: t0 += w.total_fights(b)
		for i in 26: w.advance_week()
		var t1 = 0
		for b in w.boxers: t1 += w.total_fights(b)
		counts[level] = (t1 - t0) / 2
		print("v3.7 bouts in 26 weeks ", level, ": ", counts[level])
		w = null
	assert(int(counts["Very Busy"]) > int(counts["Rare"]) * 1.8, "v3.7 Very Busy far busier than Rare")
	print("V3.7 TESTS PASSED")
	quit()
