extends SceneTree
const SimScript := preload("res://sim.gd")

func symmetry_violations(sim) -> int:
	var bad := 0
	var counts := {}
	for b in sim.boxers:
		for h in b.history:
			var oid = int(h.get("opp_id", -1))
			if oid <= 0 or oid == int(b.id):
				continue
			if sim.by_id(oid).is_empty():
				bad += 1
				continue
			var sig = sim._row_signature(b, h)
			if not counts.has(sig):
				counts[sig] = {}
			counts[sig][int(b.id)] = int(counts[sig].get(int(b.id), 0)) + 1
	for sig in counts.keys():
		var sides: Dictionary = counts[sig]
		if sides.size() != 2:
			bad += 1
		else:
			var vals = sides.values()
			if int(vals[0]) != int(vals[1]):
				bad += 1
	return bad

func _init() -> void:
	# Generated world: seeded pairing + live weeks stay symmetric.
	var sim = SimScript.new(38)
	sim.generate_world(40, {"roster": "Generated", "start_year": 2026})
	var linked := 0
	var greyed := 0
	for b in sim.boxers:
		for h in b.history:
			if int(h.get("opp_id", -1)) > 0:
				linked += 1
			else:
				greyed += 1
	print("v3.8 generated seeded linked rows=", linked, " greyed=", greyed)
	assert(linked > 1000, "v3.8 seeded records paired between fighters")
	assert(symmetry_violations(sim) == 0, "v3.8 generated world symmetric at start")
	for i in 26:
		sim.advance_week()
	assert(symmetry_violations(sim) == 0, "v3.8 generated world symmetric after 26 weeks")

	# Real + Journeymen world.
	var sim2 = SimScript.new(39)
	sim2.generate_world(40, {"roster": "Real + Journeymen", "start_year": 2023, "era": "2020-2026"})
	assert(symmetry_violations(sim2) == 0, "v3.8 real+journeymen symmetric at start")
	for i in 13:
		sim2.advance_week()
	assert(symmetry_violations(sim2) == 0, "v3.8 real+journeymen symmetric after weeks")

	# Save repair: delete mirrors, save, load, mirrors return once.
	var sim3 = SimScript.new(40)
	sim3.generate_world(40, {"roster": "Generated", "start_year": 2026})
	var removed := 0
	for b in sim3.boxers:
		var kept: Array = []
		for h in b.history:
			if int(h.get("opp_id", -1)) > 0 and removed < 200 and int(b.id) % 3 == 0:
				removed += 1
				continue
			kept.append(h)
		b.history = kept
	assert(removed > 50, "v3.8 test removed mirrors")
	assert(symmetry_violations(sim3) > 0, "v3.8 broken save is asymmetric before repair")
	var path = "user://canvas_v38_test.json"
	assert(sim3.save_game(path), "v3.8 save")
	var sim4 = SimScript.new(41)
	assert(sim4.load_game(path), "v3.8 load")
	assert(symmetry_violations(sim4) == 0, "v3.8 load repairs missing mirrors")
	var again = sim4.repair_record_symmetry()
	assert(again == 0, "v3.8 repair idempotent, no duplicates")

	# Import seeded real fighter into a running career.
	var imp = sim4.import_real_fighter("Anderson Silva", "Seeded")
	if bool(imp.get("ok", false)):
		assert(symmetry_violations(sim4) == 0, "v3.8 imported fighter records symmetric")

	# --- v3.8 feature systems ---
	var fsim = SimScript.new(50)
	fsim.generate_world(40, {"roster": "Generated", "start_year": 2026})
	fsim.money = 5000000
	var some = fsim.boxers[100]
	assert(String(some.get("persona", "")) != "", "v3.8 persona assigned")
	assert(fsim.marketability(some) > 0, "v3.8 marketability")
	assert(fsim.organic_bio(some).length() > 80, "v3.8 organic bio")
	var band = fsim.attr_range(some, "power")
	assert(int(band[1]) >= int(band[0]), "v3.8 scout band")
	var lvl0 = fsim.scout_level(some)
	var scout_res = fsim.scout_fighter(some)
	assert(bool(scout_res.get("ok", false)) and fsim.scout_level(some) > lvl0, "v3.8 scouting narrows fog")
	var mine_b = fsim.boxers[0]
	mine_b.mine = true
	var hype_res = fsim.hype_fighter(mine_b)
	assert(bool(hype_res.get("ok", false)) and int(mine_b.heat) > 0, "v3.8 hype gamble")
	fsim._make_fighter_request()
	assert(not fsim.fighter_requests.is_empty(), "v3.8 fighter request arrives")
	var req = fsim.fighter_requests[0]
	fsim.respond_request(int(req.id), "promise")
	assert(fsim.fighter_requests.is_empty(), "v3.8 request answered")
	fsim.credibility_add(5.0, "test")
	assert(fsim.credibility > 50.0 and not fsim.credibility_ledger.is_empty(), "v3.8 credibility ledger")
	for i in 60:
		fsim.advance_week()
	assert(symmetry_violations(fsim) == 0, "v3.8 symmetric after 60 feature weeks")
	var retired_with_role = 0
	for b in fsim.boxers:
		if bool(b.retired) and String(b.get("alumni_role", "")) != "":
			retired_with_role += 1
	print("v3.8 alumni roles=", retired_with_role, " callouts=", fsim.callouts.size(), " era=", String(fsim.world_era.get("name", "")))
	assert(retired_with_role > 0, "v3.8 alumni second careers assigned")
	# save/load roundtrip keeps v3.8 state
	assert(fsim.save_game(path), "v3.8 feature save")
	var fsim2 = SimScript.new(51)
	assert(fsim2.load_game(path), "v3.8 feature load")
	assert(absf(fsim2.credibility - fsim.credibility) < 0.01, "v3.8 credibility survives save")
	assert(symmetry_violations(fsim2) == 0, "v3.8 symmetric after feature save/load")
	print("V3.8 SYMMETRY + FEATURE TESTS PASSED")
	quit()
