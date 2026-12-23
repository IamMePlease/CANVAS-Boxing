extends SceneTree
const SimScript := preload("res://sim.gd")

func _init() -> void:
	var sim = SimScript.new(4301)
	sim.generate_world(20, {"roster": "Real + Journeymen", "start_year": 2026, "ratings": "BoxRec"})

	# Identical careers. One man simply earned far more money,
	# through appeal, heat and marketability. Money is not legacy,
	# so their GOAT scores must match.
	var poor = sim.make_boxer(10, 0.95, 30)
	poor.wins = 20; poor.losses = 0; poor.draws = 0; poor.kos = 10
	poor.earnings = 0
	poor.history = []
	for i in 20:
		poor.history.append({"result": "W", "method": "Unanimous Decision", "opp_name": "Club %d" % i, "opp_id": 920000 + i, "opp_w": 10, "opp_l": 8, "opp_d": 0, "opp_ovr": 60, "purse": 50000, "scores": "100-90", "referee": "Ref"})

	var rich = poor.duplicate(true)
	rich.earnings = 16000000

	var a = sim.goat_breakdown(poor)
	var b = sim.goat_breakdown(rich)
	print("poor honours ", a.honours, " total ", a.total)
	print("rich honours ", b.honours, " total ", b.total)
	assert(absf(float(b.total) - float(a.total)) < 0.01, "earnings alone must not move GOAT score")
	print("V4.3 EARNINGS TESTS PASSED")
	quit()
