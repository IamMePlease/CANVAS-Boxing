extends SceneTree
const SimScript := preload("res://sim.gd")

func _init() -> void:
	# --- Real + Journeymen world ---
	var sim = SimScript.new(11)
	sim.generate_world(40, {"roster": "Real + Journeymen", "start_year": 2023, "era": "2020-2026"})
	assert(sim.roster_mode() == "Real + Journeymen", "v3.6 roster setting accepted")
	assert(sim.is_real_world() and not sim.is_real_mode(), "v3.6 real-world but not all-real")
	var real_m = 0; var journey_m = 0; var real_f = 0; var journey_f = 0
	for b in sim.boxers:
		if bool(b.get("real", false)):
			if String(b.get("gender", "M")) == "F": real_f += 1
			else: real_m += 1
		if sim.is_generated_journeyman(b):
			assert(not bool(b.get("real", false)), "v3.6 journeyman is generated")
			assert(sim.overall(b) <= 65, "v3.6 journeyman capped overall")
			assert(int(b.potential) <= 62, "v3.6 journeyman capped potential")
			assert(int(b.losses) > int(b.wins), "v3.6 journeyman losing record")
			assert(sim.is_journeyman(b), "v3.6 journeyman reads as journeyman")
			assert(not sim.is_champion(b), "v3.6 journeyman never starts champion")
			assert(sim.tier_of(b) == "Club Journeyman", "v3.6 journeyman distinguished by tier")
			assert(float(b.get("boxrec_points", 0.0)) == 0.0, "v3.6 journeyman unrated")
			if String(b.get("gender", "M")) == "F": journey_f += 1
			else: journey_m += 1
	assert(real_m > 400, "v3.6 all real men present")
	assert(journey_m > 1200, "v3.6 deep journeyman pool men")
	assert(real_f > 100 and journey_f > 600, "v3.6 women real + journeymen")
	for d in 18:
		var jm = 0; var jf = 0
		for b in sim.boxers:
			if int(b.div) == d and not b.retired and sim.is_generated_journeyman(b):
				if String(b.get("gender", "M")) == "F": jf += 1
				else: jm += 1
		assert(jm >= 40, "v3.6 journeymen every men's division")
		assert(jf >= 20, "v3.6 journeymen every women's division")
		# champion of each division is a real man, not a journeyman
		for body in sim.bodies():
			var holder = sim.by_id(sim.champion_of(d, body))
			assert(holder.is_empty() or not sim.is_generated_journeyman(holder), "v3.6 no journeyman champion")
	# early real prospect: journeyman yes, champion no (10-fight rule)
	var prospect: Dictionary = {}
	for b in sim.rankings(10):
		if bool(b.get("real", false)) and sim.total_fights(b) < 8 and not sim.is_elite_amateur(b) and sim.available(b):
			prospect = b; break
	if prospect.is_empty():
		for b in sim.boxers:
			if bool(b.get("real", false)) and String(b.get("gender", "M")) == "M" and sim.total_fights(b) < 8 and not sim.is_elite_amateur(b):
				prospect = b; break
	assert(not prospect.is_empty(), "v3.6 found early real prospect")
	prospect.retired = false; prospect.injured_weeks = 0; prospect.rest_weeks = 0; prospect.banned_weeks = 0; prospect.booked_bout = -1
	var journey_opp: Dictionary = {}
	for b in sim.rankings(int(prospect.div)):
		if sim.is_generated_journeyman(b) and sim.available(b):
			journey_opp = b; break
	assert(not journey_opp.is_empty(), "v3.6 journeyman opponent exists")
	var chk_j = sim.challenge_check(prospect, journey_opp)
	assert(bool(chk_j.ok), "v3.6 prospect can fight journeyman: " + String(chk_j.get("reason", "")))
	var champ = sim.by_id(sim.champion_of(int(prospect.div), sim.bodies()[0]))
	if not champ.is_empty() and champ.id != prospect.id:
		champ.injured_weeks = 0; champ.rest_weeks = 0; champ.booked_bout = -1
		var chk_c = sim.challenge_check(prospect, champ)
		assert(not bool(chk_c.ok), "v3.6 prospect cannot title-shot before 10 fights")
	# journeyman cannot challenge champion even with 10+ fights
	journey_opp.booked_bout = -1
	if not champ.is_empty():
		var chk_jc = sim.challenge_check(journey_opp, champ)
		assert(not bool(chk_jc.ok), "v3.6 journeyman blocked from world title")
	# save/load preserves roster + flags
	assert(sim.save_game("user://test36.json"), "v3.6 save")
	var sim_b = SimScript.new(3)
	assert(sim_b.load_game("user://test36.json"), "v3.6 load")
	assert(sim_b.roster_mode() == "Real + Journeymen", "v3.6 roster survives save")
	var journey_loaded = 0
	for b in sim_b.boxers:
		if sim_b.is_generated_journeyman(b): journey_loaded += 1
	assert(journey_loaded == journey_m + journey_f, "v3.6 journeyman flags survive save")
	sim_b = null

	# --- Comebacks ---
	var sim2 = SimScript.new(23)
	sim2.generate_world(40, {"roster": "Real + Journeymen", "start_year": 2023, "era": "2020-2026"})
	# pick a real contender, retire him properly, age the layoff
	var man: Dictionary = {}
	for b in sim2.rankings(17):
		if bool(b.get("real", false)) and int(b.age) >= 30 and int(b.age) <= 38 and sim2.total_fights(b) >= 15:
			man = b; break
	assert(not man.is_empty(), "v3.6 comeback candidate")
	man.mine = true
	var ovr_before = sim2.overall(man)
	var chin_before = int(man.attrs.chin)
	var speed_before = int(man.attrs.speed)
	var pts_before = float(man.points)
	sim2._retire_boxer(man, "age")
	assert(man.retired and int(man.retirements) == 1, "v3.6 retirement recorded")
	assert(int(man.hof_eligible_abs) == sim2.abs_week() + 156, "v3.6 HOF clock set")
	# too soon: refused by eligibility
	var early = sim2.comeback_offer(man, true)
	assert(not bool(early.ok), "v3.6 comeback blocked inside six months")
	# two years away
	man.retired_abs = sim2.abs_week() - 104
	man.age += 2
	assert(bool(sim2.comeback_eligibility(man).ok), "v3.6 eligible after layoff")
	var money_before = sim2.money
	var back = sim2.comeback_offer(man, true)
	assert(bool(back.ok), "v3.6 comeback accepted (forced)")
	assert(not man.retired and int(man.comebacks) == 1, "v3.6 unretired, comeback counted")
	assert(bool(man.comeback_pending) and int(man.comeback_rust) == 2, "v3.6 pending + rust set")
	assert(sim2.overall(man) < ovr_before, "v3.6 decline applied")
	assert(int(man.attrs.chin) < chin_before and int(man.attrs.speed) < speed_before, "v3.6 chin/speed decline")
	assert(float(man.points) < pts_before, "v3.6 ranking points cut")
	assert(sim2.money < money_before, "v3.6 own comeback costs the gym")
	assert(int(man.hof_eligible_abs) == -1, "v3.6 HOF clock stopped while active")
	# first fight back must be journeyman class
	man.rest_weeks = 0; man.injured_weeks = 0; man.booked_bout = -1
	var contender: Dictionary = {}
	for b in sim2.rankings(int(man.div)):
		if b.id != man.id and not sim2.comeback_opponent_ok(man, b) and sim2.available(b):
			contender = b; break
	if not contender.is_empty():
		var chk_bad = sim2.challenge_check(man, contender)
		assert(not bool(chk_bad.ok), "v3.6 comeback vs contender blocked")
	var jopp = sim2.find_comeback_opponent(man)
	assert(not jopp.is_empty() and sim2.comeback_opponent_ok(man, jopp), "v3.6 comeback opponent is journeyman class")
	var chk_ok = sim2.challenge_check(man, jopp)
	assert(bool(chk_ok.ok), "v3.6 comeback vs journeyman allowed: " + String(chk_ok.get("reason", "")))
	# fight it: pending clears, rust decrements
	var bout = sim2.book_bout(man, jopp, 5, "Comeback Fight", 1.6)
	assert(not bout.is_empty(), "v3.6 comeback bout booked")
	var fight = sim2.new_fight(man, jopp, 8, [], {"fast": true})
	while not fight.done:
		sim2.fight_round(fight, "Outside", "Pressure")
	sim2.apply_result(fight, true)
	assert(not bool(man.comeback_pending), "v3.6 pending cleared after first fight back")
	assert(int(man.comeback_rust) == 1 or man.retired, "v3.6 rust burns off")
	# second retirement final-ish at 34+
	if not man.retired:
		sim2._retire_boxer(man, "age")
	assert(int(man.retirements) == 2, "v3.6 second retirement recorded")
	man.retired_abs = sim2.abs_week() - 104
	if int(man.age) >= 34:
		assert(not bool(sim2.comeback_eligibility(man).ok), "v3.6 second retirement final at 34+")
	# forced injury never returns
	var hurt: Dictionary = {}
	for b in sim2.rankings(10):
		if b.id != man.id:
			hurt = b; break
	sim2._retire_boxer(hurt, "life-changing injury")
	hurt.retired_abs = sim2.abs_week() - 260
	assert(not bool(sim2.comeback_eligibility(hurt).ok), "v3.6 life-changing injury final")
	# HOF: not before three years, eligible after
	var legend: Dictionary = {}
	for b in sim2.boxers:
		if bool(b.get("real", false)) and not b.retired and sim2.legacy_score(b) > 750.0:
			legend = b; break
	if not legend.is_empty():
		sim2._retire_boxer(legend, "age")
		assert(not sim2.hof_eligible(legend), "v3.6 HOF not eligible fresh retired")
		legend.retired_abs = sim2.abs_week() - 160
		legend.hof_eligible_abs = sim2.abs_week() - 4
		assert(sim2.hof_eligible(legend), "v3.6 HOF eligible after three years")
		# comeback stops eligibility again
		legend.age = mini(int(legend.age), 44)
		var lb = sim2.comeback_offer(legend, true)
		assert(bool(lb.ok) and not sim2.hof_eligible(legend), "v3.6 comeback stops HOF eligibility")
	# comeback offer inbox: own retired man
	var own2: Dictionary = {}
	for b in sim2.rankings(12):
		if not b.retired and int(b.age) <= 36 and b.id != man.id:
			own2 = b; break
	own2.mine = true
	sim2._retire_boxer(own2, "age")
	own2.retired_abs = sim2.abs_week() - 80
	sim2.offers.clear()
	var offer = sim2.generate_comeback_offer(true)
	assert(not offer.is_empty() and String(offer.kind) == "Comeback Fight", "v3.6 comeback offer generated")
	assert(sim2.accept_offer(int(offer.id)), "v3.6 comeback offer accepted")
	assert(not own2.retired and int(own2.comebacks) >= 1, "v3.6 offer unretired own man")
	assert(int(own2.booked_bout) != -1, "v3.6 comeback bout booked from offer")
	# spontaneous frequency bounded over a year of monthly checks
	var sim3 = SimScript.new(31)
	sim3.generate_world(40, {"roster": "Generated", "start_year": 2026})
	# retire a slice of veterans two years ago
	var retired_n = 0
	for b in sim3.boxers:
		if retired_n >= 120: break
		if int(b.age) >= 33 and int(b.appeal) > 45 and not b.mine:
			sim3._retire_boxer(b, "age")
			b.retired_abs = sim3.abs_week() - 104
			retired_n += 1
	var comebacks_before = 0
	for b in sim3.boxers: comebacks_before += int(b.get("comebacks", 0))
	for w in 52:
		sim3.week = w + 1
		sim3._comeback_month()
	var comebacks_after = 0
	for b in sim3.boxers: comebacks_after += int(b.get("comebacks", 0))
	print("v3.6 spontaneous comebacks in a year of monthly checks: ", comebacks_after - comebacks_before, " from ", retired_n, " retired veterans")
	assert(comebacks_after - comebacks_before <= 8, "v3.6 spontaneous comebacks are a trickle")
	print("V3.6 TESTS PASSED")
	quit()
