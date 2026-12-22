extends SceneTree
const SimScript := preload("res://sim.gd")
func _init() -> void:
	var sim = SimScript.new(4201)
	sim.generate_world(20, {"roster": "Real + Journeymen", "start_year": 2026, "ratings": "BoxRec"})
	# Thin/unrated division: a winless low-rated man never sits at #1
	# above winners just because everyone has zero BoxRec points.
	var ranked = sim.rankings(9)
	print("top5: ", ranked.slice(0, 5).map(func(b): return "%s %d-%d OVR%d pts%.0f" % [b.name, b.wins, b.losses, sim.overall(b), sim.boxrec_points(b)]))
	assert(not (int(ranked[0].wins) == 0 and int(ranked[0].losses) > 0), "winless man not ranked first")
	for b in ranked.slice(0, 5):
		if int(b.losses) > int(b.wins):
			assert(sim.tier_of(b) in ["Journeyman", "Club Journeyman", "Club Fighter"], "losing record not elite contender")
			assert(sim.circuit_of(b) <= 1, "losing low-rated man not world circuit")

	# Tier labels need proof, not just a thin division rank.
	var fake = ranked[ranked.size() - 1]
	fake.belts = []; fake.regional_belts = []
	var saved = [fake.wins, fake.losses, fake.draws, fake.circuit]
	fake.wins = 0; fake.losses = 3; fake.draws = 0; fake.circuit = 3
	sim._rank_cache.clear(); sim._rank_of_cache.clear(); sim._rank_cache_week = -999
	assert(sim.tier_of(fake) != "Elite Contender", "0-3 is not elite contender")
	assert(sim.proven_circuit_cap(fake) <= 1, "0-3 circuit capped")
	fake.wins = saved[0]; fake.losses = saved[1]; fake.draws = saved[2]; fake.circuit = saved[3]

	# GOAT: a 5-0 early undisputed champion is promising, not an all-time
	# great yet. A proven 30-0 elite-slayer still beats him clearly.
	var early = sim.make_boxer(15, 0.9, 28)
	early.wins = 5; early.losses = 0; early.draws = 0; early.kos = 5
	early.history = []
	for i in 5:
		early.history.append({"result": "W", "method": "KO", "opp_name": "Club %d" % i, "opp_w": 8, "opp_l": 6, "opp_d": 0, "opp_ovr": 62, "opp_champion": i == 4, "title": i == 4, "purse": 100000, "scores": "KO", "referee": "Ref"})
	early.title_history = {"WBA Cruiserweight": {"times": 1, "defences": 0}, "WBC Cruiserweight": {"times": 1, "defences": 0}, "IBF Cruiserweight": {"times": 1, "defences": 0}, "WBO Cruiserweight": {"times": 1, "defences": 0}}
	early.undisputed_divs = ["Cruiserweight"]
	var great = sim.make_boxer(10, 0.95, 32)
	great.wins = 30; great.losses = 0; great.draws = 0; great.kos = 18
	great.history = []
	for i in 30:
		great.history.append({"result": "W", "method": "Unanimous Decision", "opp_name": "Elite %d" % i, "opp_w": 28, "opp_l": 2, "opp_d": 0, "opp_ovr": 88, "opp_champion": i >= 24, "title": i >= 20, "purse": 1000000, "scores": "118-110", "referee": "Ref"})
	great.title_history = {"WBA Welterweight": {"times": 1, "defences": 8}, "WBC Welterweight": {"times": 1, "defences": 8}}
	great.undisputed_divs = ["Welterweight"]
	var early_bd = sim.goat_breakdown(early)
	var great_bd = sim.goat_breakdown(great)
	print("early GOAT ", early_bd)
	print("great GOAT ", great_bd)
	assert(float(early_bd.total) < 300.0, "5-0 undisputed not inflated GOAT")
	assert(float(great_bd.total) > float(early_bd.total) * 2.5, "proven elite career clearly ahead")
	print("V4.2 TESTS PASSED")
	quit()
