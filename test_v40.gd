extends SceneTree
const SimScript := preload("res://sim.gd")

func _local_count(sim, div: int, region: String, gender: String = "M") -> int:
	var n = 0
	for b in sim.boxers:
		if int(b.div) == div and not b.retired and String(b.get("region", "")) == region and String(b.get("gender", "M")) == gender:
			n += 1
	return n

func _init() -> void:
	var sim = SimScript.new(4002)
	sim.generate_world(40, {"roster": "Generated", "start_year": 2026})
	for d in SimScript.DIVISIONS.size():
		for region in SimScript.REGIONS:
			assert(_local_count(sim, d, region, "M") >= 6, "local men in every division-region")
			assert(_local_count(sim, d, region, "F") >= 4, "local women in every division-region")

	# Existing saves repair thin local scenes on load.
	var removed = 0
	for b in sim.boxers:
		if int(b.div) == 10 and String(b.get("region", "")) == "Greece & Balkans" and String(b.get("gender", "M")) == "M" and not b.mine:
			b.retired = true
			removed += 1
	assert(removed > 0, "removed local men for repair test")
	assert(sim.save_game("user://canvas_v40_test.json"), "save v4.0 test")
	var sim2 = SimScript.new(4003)
	assert(sim2.load_game("user://canvas_v40_test.json"), "load v4.0 test")
	assert(_local_count(sim2, 10, "Greece & Balkans", "M") >= 6, "local scene repaired on load")

	# Local-first offers: a National-circuit Greek gets a Greece & Balkans
	# opponent before a global name.
	var ranked = sim2.rankings(10)
	var mine = ranked[20]
	mine.mine = true
	mine.nation = "Greek"
	mine.region = "Greece & Balkans"
	mine.circuit = 1
	mine.booked_bout = -1; mine.rest_weeks = 0; mine.injured_weeks = 0; mine.banned_weeks = 0
	mine.wins = 12; mine.losses = 2; mine.draws = 0
	for b in sim2.boxers:
		if b.id != mine.id:
			b.mine = false
	sim2.offers.clear()
	var offer = sim2.generate_cpu_offer(true)
	assert(not offer.is_empty(), "local offer generated")
	var opp = sim2.by_id(int(offer.opp_id))
	print("local offer: ", mine.name, " vs ", opp.name, " ", opp.nation, " ", opp.region, " kind=", offer.kind)
	assert(String(opp.region) == "Greece & Balkans", "offer comes from local fighter first")
	assert(sim2.accept_offer(int(offer.id)), "local offer accepted")

	# Pure Real stays all-real. No generated fill, but a Regional fighter
	# may travel to neighbouring regions so a thin real scene cannot stall him.
	var real = SimScript.new(4004)
	real.generate_world(40, {"roster": "Real", "start_year": 2026})
	var generated = 0
	for b in real.boxers:
		if bool(b.get("generated_journeyman", false)): generated += 1
	assert(generated == 0, "Real mode has no generated local fill")
	var greek = real.make_boxer(10, 0.4, 22, "Greek")
	greek.circuit = 0; greek.wins = 8; greek.losses = 1; greek.draws = 0
	var neighbour = real.make_boxer(10, 0.4, 24, "Italian")
	neighbour.circuit = 1; neighbour.wins = 9; neighbour.losses = 3; neighbour.draws = 0
	assert(real.circuit_allows(greek, neighbour), "Real Regional fighter can travel to neighbouring scene")
	print("V4.0 TESTS PASSED")
	quit()
