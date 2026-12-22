extends SceneTree
const SimScript := preload("res://sim.gd")

func _elite_win(name: String, oid: int) -> Dictionary:
	return {"result": "W", "method": "Unanimous Decision", "opp_name": name, "opp_id": oid,
		"opp_w": 30, "opp_l": 2, "opp_d": 0, "opp_ovr": 90, "opp_champion": true,
		"title": true, "purse": 1000000, "scores": "118-110", "referee": "Ref"}

func _init() -> void:
	var sim = SimScript.new(4202)
	sim.generate_world(20, {"roster": "Real + Journeymen", "start_year": 2026, "ratings": "BoxRec"})

	# Same record, same quality of opposition. One man beat two
	# different elite champions, the other beat the same elite
	# champion twice. The two-scalp career must score clearly more.
	var two_scalps = sim.make_boxer(10, 0.95, 30)
	two_scalps.wins = 20; two_scalps.losses = 0; two_scalps.draws = 0; two_scalps.kos = 10
	two_scalps.history = [_elite_win("Holyfield A", 900001), _elite_win("Holyfield B", 900002)]
	for i in 18:
		two_scalps.history.append({"result": "W", "method": "Unanimous Decision", "opp_name": "Club %d" % i, "opp_id": 910000 + i, "opp_w": 10, "opp_l": 8, "opp_d": 0, "opp_ovr": 60, "purse": 50000, "scores": "100-90", "referee": "Ref"})

	var rivalry = sim.make_boxer(10, 0.95, 30)
	rivalry.wins = 20; rivalry.losses = 0; rivalry.draws = 0; rivalry.kos = 10
	rivalry.history = [_elite_win("Holyfield A", 900001), _elite_win("Holyfield A", 900001)]
	for i in 18:
		rivalry.history.append({"result": "W", "method": "Unanimous Decision", "opp_name": "Club %d" % i, "opp_id": 910000 + i, "opp_w": 10, "opp_l": 8, "opp_d": 0, "opp_ovr": 60, "purse": 50000, "scores": "100-90", "referee": "Ref"})

	var a = sim.goat_breakdown(two_scalps)
	var b = sim.goat_breakdown(rivalry)
	print("two scalps quality ", a.quality, " total ", a.total)
	print("same man twice quality ", b.quality, " total ", b.total)
	assert(float(b.quality) < float(a.quality) * 0.85, "rematch win discounted, not a second full scalp")
	assert(float(b.total) < float(a.total), "rivalry career scores below two-scalp career")
	# Display counts still report the actual wins.
	assert(int(b.champion_wins) == 2 and int(b.elite_wins) == 2, "win counts unchanged")
	print("V4.2H RIVALRY TESTS PASSED")
	quit()
