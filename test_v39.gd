extends SceneTree
const SimScript := preload("res://sim.gd")

func _init() -> void:
	var sim = SimScript.new(3901)
	sim.generate_world(10, {"roster": "Generated", "start_year": 2026})
	assert(SimScript.PLAN_PRESETS.size() == 8, "eight stock plans")
	var invalid = sim.normalize_fightplan({"name": "Broken", "range": "Orbit", "long_tempo": "Ludicrous"})
	assert(String(invalid.range) == "Adaptive", "invalid range normalised")
	assert(String(invalid.long_tempo) == "Medium", "invalid tempo normalised")
	assert(String(sim.normalize_fightplan("Pressure").name) == "Inside Pressure", "old tactic maps to plan")

	var ranked = sim.rankings(10)
	var a = ranked[0]
	var b = ranked[1]
	a.mine = true
	var f = sim.new_fight(a, b, 12)
	assert(int(f.ring_size) in [16, 18, 20, 22, 24], "ring size assigned")
	assert((f.judge_profiles as Array).size() == 3, "judge profiles assigned")
	assert(not bool(f.standing_count), "no standing count")
	var outside = sim.default_fightplan("Outside Technician")
	var pressure = sim.default_fightplan("Inside Pressure")
	var pair = sim._plan_pair_mods(f, a, b, outside, pressure)
	assert(float(pair[0].volume) < float(pair[1].volume), "pressure plan throws more")
	assert(float(pair[1].clinch_amount) > float(pair[0].clinch_amount), "pressure plan clinches more")
	assert(float(pair[0].range_control) + float(pair[1].range_control) > 0.99, "range control split")
	var line = sim.fight_round(f, outside, pressure)
	assert(line != "", "round line")
	assert(int(f.last_round.round) == 1, "round summary")
	assert((f.last_round.events as Array).size() >= 10, "ringside events")
	assert(int(f.last_round.thrown_a) > 0 and int(f.last_round.thrown_b) > 0, "punch stats in summary")
	assert((f.judges[0] as Array).size() == 1, "judge card updated")
	var advice = sim.corner_advice(f, 0)
	assert((advice.advice as Array).size() > 0, "corner advice")
	assert(String(advice.suggested) != "", "suggested plan")

	# AI adaptation: hurt men survive, men behind late chase rounds.
	f.hp_b = 25.0
	f.stam_b = 20.0
	assert(String(sim.ai_fightplan(f, b, a, 1).name) == "Survive and Steal", "hurt AI survives")
	f.hp_b = 80.0; f.stam_b = 80.0; f.round = 10; f.score_a = 95; f.score_b = 88
	assert(String(sim.ai_fightplan(f, b, a, 1).name) == "Need the Rounds", "behind AI chases")

	# Towel ends the bout as RTD.
	var towel_fight = sim.new_fight(a, b, 8)
	sim.fight_round(towel_fight, "Balanced", "Balanced")
	sim.throw_towel(towel_fight, 0)
	assert(bool(towel_fight.done) and String(towel_fight.method) == "RTD", "towel RTD")
	assert(int(towel_fight.winner) == int(b.id), "towel winner")

	# Saved plans survive a save/load, and an old save without the field
	# loads with an empty plan library instead of breaking.
	var custom = sim.default_fightplan("Counterpuncher")
	custom["name"] = "Greek Counter"
	custom["range"] = "Long"
	sim.saved_fightplans = [custom]
	assert(sim.save_game("user://canvas_v39_test.json"), "save v39")
	var sim2 = SimScript.new(3902)
	assert(sim2.load_game("user://canvas_v39_test.json"), "load v39")
	assert(sim2.saved_fightplans.size() == 1, "saved plan count")
	assert(String(sim2.saved_fightplans[0].name) == "Greek Counter", "saved plan name")
	var data = SimScript._read_save_data("user://canvas_v39_test.json")
	data.erase("saved_fightplans")
	data["version"] = "3.8h"
	var raw = var_to_bytes(data)
	var file = FileAccess.open("user://canvas_v38_compat_test.json", FileAccess.WRITE)
	file.store_buffer("CNV8".to_ascii_buffer())
	file.store_32(raw.size())
	file.store_buffer(raw.compress(FileAccess.COMPRESSION_ZSTD))
	file.close()
	var sim3 = SimScript.new(3903)
	assert(sim3.load_game("user://canvas_v38_compat_test.json"), "load old save")
	assert(sim3.saved_fightplans.is_empty(), "old save plan default")

	# Earnings breakdown matches the money actually paid.
	var sim4 = sim
	var x = sim4.rankings(10)[0]
	var y = sim4.rankings(10)[1]
	x.mine = true
	var draw = sim4.new_fight(x, y, 8)
	draw.done = true; draw.winner = -1; draw.method = "Majority Draw"; draw.round = 8
	var money_before = int(sim4.money)
	var res = sim4.apply_result(draw)
	assert(int(res.share_a) > 0 and int(res.share_b) > 0, "draw shares paid")
	assert(absi(int(res.share_a) - int(res.share_b)) <= 1, "draw shares equal")
	assert(int(sim4.money) - money_before == int(res.total_to_gym), "gym total matches cash")

	# Balance sample with adaptive CPU corners. Broad bounds only: this
	# catches a broken engine, not normal random variation.
	var stoppages = 0
	var decisions = 0
	var total = 240
	# Equal elite pool: the tiny test world's division has a 39-86 OVR
	# spread, which measures mismatches rather than the fight engine.
	var pool: Array = []
	for i in 24:
		var bench = sim4.make_boxer(10, 0.92, 28)
		bench.name = "Balance Bench %d" % i
		bench.div = 10
		sim4.boxers.append(bench)
		pool.append(bench)
	sim4._index_dirty = true
	assert(pool.size() >= 4, "balance pool")
	for i in total:
		var p = pool[i % pool.size()]
		var q = pool[(i + 1 + (i % 4)) % pool.size()]
		if p.id == q.id:
			q = pool[(i + 1) % pool.size()]
		var bout = sim4.new_fight(p, q, 12, [], {"fast": true})
		while not bool(bout.done):
			sim4.fight_round(bout, sim4.ai_fightplan(bout, p, q, 0), sim4.ai_fightplan(bout, q, p, 1))
		if String(bout.method) in ["KO", "TKO", "RTD"]:
			stoppages += 1
		else:
			decisions += 1
	var stoppage_rate = float(stoppages) / float(total)
	print("v3.9 balance: stoppages=", stoppages, "/", total, " rate=", snappedf(stoppage_rate, 0.001), " decisions=", decisions)
	assert(stoppage_rate > 0.05 and stoppage_rate < 0.55, "stoppage rate sane")
	print("V3.9 TESTS PASSED")
	quit()
