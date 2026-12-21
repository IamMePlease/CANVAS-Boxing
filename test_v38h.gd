extends SceneTree
const SimScript := preload("res://sim.gd")

func mk(sim, name: String, wins: int, losses: int, kos: int) -> Dictionary:
	var b = sim.make_boxer(10, 0.9, 30)
	b.name = name
	b.wins = wins; b.losses = losses; b.draws = 0; b.kos = kos
	b.history = []
	b.title_history = {}
	b.undisputed_divs = []
	b.awards = 0; b.tournament_wins = 0; b.earnings = 0; b.legacy_bonus = 0.0
	sim.boxers.append(b)
	return b

func row(opp_name: String, ovr: int, ow: int, ol: int, result: String, champ: bool = false, method: String = "Unanimous Decision") -> Dictionary:
	return {"opp_id": -1, "opp_name": opp_name, "opp_nation": "American",
		"opp_w": ow, "opp_l": ol, "opp_d": 0, "result": result, "method": method,
		"round": 12, "rounds_total": 12, "week": 1, "year": 2026, "title": champ,
		"div": "Welterweight", "venue": "", "belts": [], "purse": 0, "scores": "",
		"referee": "", "opp_ovr": ovr, "opp_champion": champ,
		"opp_former_champion": false, "opp_title_wins": 2 if champ else 0,
		"opp_journeyman": ovr < 60}

func _init() -> void:
	var sim = SimScript.new(388)
	sim.generate_world(10, {"roster": "Generated", "start_year": 2026})

	# 30-0 elite-slayer: every win over 82-92 rated men, 8 reigning
	# champions, undisputed in one division, 10 defences.
	var slayer = mk(sim, "Elite Slayer", 30, 0, 18)
	for i in 30:
		var ovr = 92 - (i % 11) # 92..82
		slayer.history.append(row("Elite %d" % i, ovr, 24, 1, "W", i < 8,
			"KO" if i % 2 == 0 else "Unanimous Decision"))
	slayer.title_history = {"WBX Welterweight": {"times": 3, "defences": 10}}
	slayer.undisputed_divs = ["Welterweight"]

	# 70-5 journeyman farmer: huge record, all club opposition, no titles.
	var farmer = mk(sim, "Journeyman Farmer", 70, 5, 40)
	for i in 70:
		farmer.history.append(row("Club %d" % i, 48 + (i % 10), 8, 14, "W",
			false, "KO" if i % 2 == 0 else "Unanimous Decision"))
	for i in 5:
		farmer.history.append(row("Club Loss %d" % i, 52, 10, 12, "L"))

	# Long great career: 55-4, mixed quality, champion in two divisions,
	# 15 defences, losses only to elite men.
	var great = mk(sim, "Long Great", 55, 4, 30)
	for i in 55:
		var ovr = 90 - (i % 28) # 90..63, plenty of quality, some filler
		great.history.append(row("Opp %d" % i, ovr, 22, 3, "W", i < 6,
			"KO" if i % 3 == 0 else "Unanimous Decision"))
	for i in 4:
		great.history.append(row("Elite Loss %d" % i, 90, 28, 0, "L"))
	great.title_history = {"WBX Welterweight": {"times": 2, "defences": 9},
		"WBZ Light Middleweight": {"times": 1, "defences": 6}}
	great.undisputed_divs = ["Welterweight"]

	# 60-0 pure club unbeaten: padded zero must not buy GOAT status.
	var padded = mk(sim, "Padded Zero", 60, 0, 45)
	for i in 60:
		padded.history.append(row("Club %d" % i, 50, 6, 16, "W", false, "KO"))

	var s_slayer = sim.legacy_score(slayer)
	var s_farmer = sim.legacy_score(farmer)
	var s_great = sim.legacy_score(great)
	var s_padded = sim.legacy_score(padded)
	print("v3.8h GOAT scores: slayer30-0=", int(s_slayer), " great55-4=", int(s_great),
		" farmer70-5=", int(s_farmer), " padded60-0=", int(s_padded))
	print("slayer reasons: ", sim.goat_breakdown(slayer).reasons)
	print("farmer reasons: ", sim.goat_breakdown(farmer).reasons)
	assert(s_slayer > s_farmer * 2.0, "30-0 elite-slayer crushes 70-5 journeyman farmer")
	assert(s_slayer > s_padded * 2.0, "padded 60-0 cannot buy GOAT status")
	assert(s_great > s_farmer * 2.0, "long great career crushes farmer")
	assert(absf(s_great - s_slayer) < s_slayer * 0.45, "long great career stays competitive with 30-0 slayer")
	assert(int(sim.goat_breakdown(slayer).champion_wins) == 8, "champion wins counted")
	assert(int(sim.goat_breakdown(slayer).elite_wins) >= 25, "elite wins counted")
	assert(float(sim.goat_breakdown(farmer).quality) < float(sim.goat_breakdown(slayer).quality) * 0.25,
		"journeyman farming pays almost nothing")
	# Loss quality: losing to a journeyman hurts much more than to elite.
	var bd_farmer = sim.goat_breakdown(farmer)
	var bd_great = sim.goat_breakdown(great)
	assert(float(bd_farmer.loss_penalty) > float(bd_great.loss_penalty) * 3.0,
		"club losses punished, elite losses cheap")

	# GOAT ranking puts quality men on top of this synthetic set.
	var goat = sim.goat_ranking()
	var names: Array = []
	for b in goat.slice(0, 12): names.append(String(b.name))
	print("v3.8h goat top12: ", names)
	assert(names.find("Elite Slayer") >= 0 and names.find("Elite Slayer") < 3, "slayer near top of GOAT list")
	assert(names.find("Journeyman Farmer") == -1, "farmer nowhere near GOAT top 12")

	# Fight-night snapshot: live bout rows carry opp_ovr / champion flags.
	var sim2 = SimScript.new(389)
	sim2.generate_world(10, {"roster": "Generated", "start_year": 2026})
	for i in 8:
		sim2.advance_week()
	var snap_rows := 0
	var champ_rows := 0
	for b in sim2.boxers:
		for h in b.history:
			if int(h.get("opp_ovr", 0)) > 0: snap_rows += 1
			if bool(h.get("opp_champion", false)): champ_rows += 1
	print("v3.8h snapshot rows=", snap_rows, " champion-flag rows=", champ_rows)
	assert(snap_rows > 100, "live rows snapshot opponent rating")
	# World GOAT list is sane and breakdown reasons exist.
	var g2 = sim2.goat_ranking()
	assert(g2.size() == sim2.boxers.size(), "goat ranking covers world")
	var top_bd = sim2.goat_breakdown(g2[0])
	print("v3.8h world GOAT: ", g2[0].name, " ", g2[0].wins, "-", g2[0].losses,
		" legacy=", int(top_bd.total), " reasons=", top_bd.reasons)
	assert((top_bd.reasons as Array).size() > 0, "breakdown reasons present")
	assert(sim2.legacy_score(g2[0]) >= sim2.legacy_score(g2[9]), "goat sorted descending")
	print("V3.8H TESTS PASSED")
	quit()
