extends SceneTree
## Headless verification for CANVAS systems.

func _init() -> void:
	var SimScript = load("res://sim.gd")
	var sim = SimScript.new(12345)
	sim.generate_world(40)
	assert(sim.boxers.filter(func(x): return String(x.get("gender", "M")) == "M").size() >= 2000, "rich divisions: 2000+ men across 18 divisions")
	assert(sim.NATIONS.size() >= 30, "30+ nations")
	var total_names = 0
	for n in sim.NATIONS:
		var pool: Dictionary = sim.NAME_POOL[n]
		total_names += pool.first.size() + pool.last.size()
		assert(sim.flag_of(n) != "", "flag for " + n)
	print("nations=", sim.NATIONS.size(), " name pool entries=", total_names)
	assert(total_names >= 900, "massive name pool")
	# Greek names are Greek, Japanese names Japanese (spot check pool membership)
	var greek_first: Array = sim.NAME_POOL["Greek"].first
	assert(greek_first.has("Nikos"), "Greek pool")
	var jap_last: Array = sim.NAME_POOL["Japanese"].last
	assert(jap_last.has("Tanaka"), "Japanese pool")
	# brothers exist, share surname/nation, positive opinion
	var brothers = 0
	for b in sim.boxers:
		if int(b.brother_id) != -1:
			brothers += 1
			var bro = sim.by_id(int(b.brother_id))
			assert(not bro.is_empty(), "brother exists")
			assert(String(b.name).split(" ")[-1] == String(bro.name).split(" ")[-1], "shared surname")
			assert(b.nation == bro.nation, "shared nation")
			assert(sim.opinion_of(b, bro.id) == 2, "brother opinion positive")
	print("brothers=", brothers)
	assert(brothers >= 10, "brother pairs generated")
	# records/history seeded
	var with_history = 0
	for b in sim.boxers:
		if b.history.size() > 0: with_history += 1
	print("with_history=", with_history)
	assert(with_history > 150, "seeded bout history")
	# personality present
	for b in sim.boxers:
		for k in Sim.PERSONALITY:
			assert(b.personality.has(k), "personality key")
	# diet moves weight and division
	var subject: Dictionary = sim.rankings(4)[20]
	subject.mine = true
	subject.diet = "Bulk Up"
	var w0 = float(subject.weight_kg)
	for i in 70:
		sim.advance_week()
	print("bulk weight ", w0, " -> ", subject.weight_kg, " div=", subject.div)
	assert(float(subject.weight_kg) > w0 + 3.0, "bulk diet gains weight")
	subject.diet = "Strict Weight Cut"
	var w1 = float(subject.weight_kg)
	for i in 70:
		sim.advance_week()
	print("cut weight ", w1, " -> ", subject.weight_kg, " div=", subject.div)
	assert(float(subject.weight_kg) < w1 - 5.0, "cut diet loses weight")
	# PED: forced user eventually caught by repeated tests, banned, title stripped
	var champ: Dictionary = sim.rankings(7)[0]
	sim._award_belt(champ, "WCB", 7)
	champ.ped_using = true
	var caught = false
	for i in 40:
		if sim.ped_test(champ, true):
			caught = true
			break
		champ.ped_using = true
	print("ped caught=", caught, " banned=", champ.banned_weeks)
	assert(caught, "PED user caught")
	assert(int(champ.banned_weeks) >= 26, "ban length")
	assert(not sim.is_champion(champ), "title stripped")
	# PED post-fight NC conversion
	var a: Dictionary = sim.rankings(3)[5]
	var c: Dictionary = sim.rankings(3)[6]
	a.ped_using = true
	var nc_seen = false
	for trial in 30:
		a.ped_using = true
		a.banned_weeks = 0
		var f = sim.new_fight(a, c, 8)
		while not f.done:
			sim.fight_round(f, "Balanced", "Balanced")
		var res = sim.apply_result(f)
		if bool(res.ped_nc):
			nc_seen = true
			assert(String(res.method) == "NC", "converted to NC")
			break
		a.rest_weeks = 0; c.rest_weeks = 0
	print("ped NC conversion=", nc_seen)
	assert(nc_seen, "PED NC conversion happens")
	# DQ/NC rates uncommon over many fights
	var methods = {}
	var total = 0
	for trial in 600:
		var d = trial % 8
		var pool = sim.rankings(d)
		var x: Dictionary = pool[sim.rng.randi() % mini(20, pool.size())]
		var y: Dictionary = pool[sim.rng.randi() % mini(20, pool.size())]
		if x.id == y.id: continue
		var f2 = sim.new_fight(x, y, 10)
		while not f2.done:
			sim.fight_round(f2, Sim.TACTICS[sim.rng.randi() % Sim.TACTICS.size()], Sim.TACTICS[sim.rng.randi() % Sim.TACTICS.size()])
		methods[f2.method] = int(methods.get(f2.method, 0)) + 1
		total += 1
	print("methods over ", total, " fights: ", methods)
	var dq_rate = float(methods.get("DQ", 0)) / float(total)
	var nc_rate = float(methods.get("NC", 0)) / float(total)
	assert(dq_rate < 0.05, "DQ uncommon")
	assert(nc_rate < 0.05, "NC uncommon")
	# opinions form after a real fight
	var p: Dictionary = sim.rankings(2)[10]
	var q: Dictionary = sim.rankings(2)[11]
	var f3 = sim.new_fight(p, q, 8)
	while not f3.done:
		sim.fight_round(f3, "Pressure", "Counter")
	sim.apply_result(f3)
	print("opinions p->q=", sim.opinion_of(p, q.id), " q->p=", sim.opinion_of(q, p.id))
	assert(p.opinions.has(str(q.id)), "opinion recorded")
	assert(p.history.size() > 0, "history recorded")
	# long sim: bans, retirements, brothers, no crash
	for i in 104:
		sim.advance_week()
	var retired = 0
	var banned_now = 0
	for b in sim.boxers:
		if b.retired: retired += 1
		if int(b.banned_weeks) > 0: banned_now += 1
	print("after 104w: retired=", retired, " banned_now=", banned_now, " money=", sim.money, " news=", sim.news.size())
	# save slots: three independent slots
	sim.save_name = "Test Career"
	assert(sim.save_game("user://canvas_slot1.json"), "save slot1")
	var sim2 = SimScript.new(999)
	sim2.generate_world(40)
	sim2.save_name = "Other Career"
	sim2.money = 123456
	assert(sim2.save_game("user://canvas_slot2.json"), "save slot2")
	var sum1 = Sim.slot_summary("user://canvas_slot1.json")
	var sum2 = Sim.slot_summary("user://canvas_slot2.json")
	print("slot1=", sum1)
	print("slot2=", sum2)
	assert(String(sum1.save_name) == "Test Career", "slot1 name")
	assert(String(sum2.save_name) == "Other Career", "slot2 name")
	assert(int(sum2.money) == 123456, "slot2 money independent")
	var sim3 = SimScript.new()
	assert(sim3.load_game("user://canvas_slot1.json"), "load slot1")
	assert(sim3.boxers.size() == sim.boxers.size(), "loaded boxer count")
	var lb: Dictionary = sim3.boxers[0]
	assert(lb.has("personality") and lb.has("history") and lb.has("opinions") and lb.has("diet"), "loaded new fields")
	for i in 10:
		sim3.advance_week()

	# --- v1.2 systems ---
	var simv = SimScript.new(777)
	simv.generate_world(40)
	# four bodies + regional belts crowned in every division
	for d in Sim.DIVISIONS.size():
		for belt in Sim.BODIES + Sim.REGIONAL_BELTS:
			assert(simv.champion_of(d, belt) != -1, "belt crowned " + belt)
		var rbody = simv.rankings(d, "GBA")
		assert(rbody.size() == int(Sim.DIV_POOL[d]), "body rankings")
	print("belts crowned in all divisions")
	# physicals and extended attributes
	for b in simv.boxers:
		assert(float(b.height_cm) > 140.0 and float(b.reach_cm) > 140.0, "height/reach")
		assert(String(b.dominant_hand) in ["Left", "Right"], "dominant hand")
		for k in Sim.EXT_ATTRS:
			assert(b.attrs.has(k), "ext attr " + k)
	# unification: give one man all four belts, then he defends and can lose them
	var uni: Dictionary = simv.rankings(7)[0]
	for belt in Sim.BODIES:
		var holder = simv.by_id(simv.champion_of(7, belt))
		if holder.id != uni.id:
			simv._remove_belt(holder, belt, 7)
		simv._award_belt(uni, belt, 7)
	assert(simv.is_undisputed(uni), "undisputed when holding all four")
	assert(simv.accolades_of(uni).size() >= 4, "accolades listed")
	print("undisputed: ", uni.name, " accolades=", simv.accolades_of(uni))
	# punch stats sum and scorecards over a 12-round title fight
	var chal: Dictionary = simv.rankings(7)[3]
	var tf = simv.new_fight(uni, chal, 12)
	assert(tf.stakes.size() == 4, "all four belts at stake")
	while not tf.done:
		simv.fight_round(tf, "Pressure", "Counter")
	var tot_a = simv.punch_totals(tf.stats_a)
	var sum_landed = 0
	var sum_thrown = 0
	for pk in Sim.PUNCHES:
		sum_landed += int(tf.stats_a[pk][0]); sum_thrown += int(tf.stats_a[pk][1])
		assert(int(tf.stats_a[pk][0]) <= int(tf.stats_a[pk][1]), "landed <= thrown")
	assert(tot_a[0] == sum_landed and tot_a[1] == sum_thrown, "punch totals sum")
	assert(tot_a[1] > (100 if int(tf.round) >= 6 else 15), "real punch volume for rounds fought")
	assert(tf.judges[0].size() == int(tf.round), "judge cards per round")
	var jtot = simv.judge_totals(tf)
	assert(jtot.size() == 3, "three judges")
	print("title fight method=", tf.method, " punches A=", tot_a, " judges=", jtot)
	var resv = simv.apply_result(tf)
	if int(resv.winner) == int(uni.id):
		var defs = 0
		for key in uni.title_history.keys():
			defs += int(uni.title_history[key].defences)
		assert(defs >= 4, "defences counted per belt")
		print("defences counted=", defs)
	# three years: cards weekly, tournaments complete, awards, HOF
	var start_year = simv.year
	for i in 156:
		simv.advance_week()
	print("after 3y: year=", simv.year, " cards kept=", simv.cards.size(),
		" tournaments done counter=", simv.tournament_counter)
	assert(simv.year >= start_year + 3, "three years simulated")
	assert(simv.cards.size() >= 10, "weekly cards recorded")
	var card_bouts = 0
	for card in simv.cards:
		card_bouts += card.bouts.size()
		assert(String(card.venue) != "" and int(card.stars) >= 1, "venue and stars")
	print("card bouts in kept cards=", card_bouts)
	assert(card_bouts >= 60, "dense cards")
	var award_winners = 0
	var tourney_winners = 0
	var undisputed_seen = 0
	for b in simv.boxers:
		if int(b.awards) > 0: award_winners += 1
		if int(b.tournament_wins) > 0: tourney_winners += 1
		if not b.undisputed_divs.is_empty(): undisputed_seen += 1
	print("award winners=", award_winners, " tournament winners=", tourney_winners, " undisputed ever=", undisputed_seen)
	assert(award_winners >= 3, "yearly awards given")
	assert(tourney_winners >= 1, "tournaments complete")
	var hof = simv.hall_of_fame()
	var goat = simv.goat_ranking()
	var rec = simv.legacy_records()
	print("hof=", hof.size(), " goat top=", goat[0].name, " legacy=", simv.legacy_score(goat[0]),
		" most wins=", rec.most_wins.name, int(rec.most_wins.wins),
		" oldest champ=", rec.oldest_champion)
	assert(hof.size() > 20, "hall of fame populated")
	assert(simv.legacy_score(goat[0]) >= simv.legacy_score(goat[1]), "goat sorted")
	assert(not rec.most_earnings.is_empty(), "earnings record")
	# belts still consistent after 3 years
	for d in Sim.DIVISIONS.size():
		for belt in Sim.BODIES:
			var holder2 = simv.by_id(simv.champion_of(d, belt))
			assert(not holder2.is_empty() and not holder2.retired, "active champion " + belt)
			assert(holder2.belts.has(belt), "belt list agrees")
	# save/load v1.2 roundtrip
	assert(simv.save_game("user://canvas_slot3.json"), "save v1.2")
	var simv2 = SimScript.new()
	assert(simv2.load_game("user://canvas_slot3.json"), "load v1.2")
	assert(simv2.cards.size() == simv.cards.size(), "cards saved")
	assert(simv2.champion_of(7, "WCB") == simv.champion_of(7, "WCB"), "champions saved")
	for i in 8:
		simv2.advance_week()
	print("V1.2 TESTS PASSED")
	# --- hotfix 1.3h: names always match nationality ---
	var simn = SimScript.new(777)
	for i in 2000:
		var nb = simn.make_boxer(i % 8, randf(), 18 + (i % 22))
		assert(simn.name_matches_nation(String(nb.name), String(nb.nation)),
			"name/nation mismatch: %s is %s" % [nb.name, nb.nation])
		for h in nb.history:
			assert(h.has("opp_nation"), "seeded opponent has nation")
			assert(simn.name_matches_nation(String(h.opp_name), String(h.opp_nation)),
				"seeded opponent mismatch: %s is %s" % [h.opp_name, h.opp_nation])
	simn.generate_world(40)
	var bro_pairs = 0
	for b in simn.boxers:
		assert(simn.name_matches_nation(String(b.name), String(b.nation)),
			"world mismatch: %s is %s" % [b.name, b.nation])
		if int(b.brother_id) != -1 and int(b.id) < int(b.brother_id):
			bro_pairs += 1
			var bro = simn.by_id(int(b.brother_id))
			assert(b.nation == bro.nation, "brothers same nation")
			assert(simn.surname_of(String(b.name)) == simn.surname_of(String(bro.name)), "brothers same surname")
			assert(simn.name_matches_nation(String(bro.name), String(bro.nation)), "brother name matches nation")
	assert(bro_pairs >= 10, "brother pairs exist")
	# newcomers (incl. younger brothers) over two simulated years
	for i in 104:
		simn.advance_week()
	for b in simn.boxers:
		if not b.mine:
			assert(simn.name_matches_nation(String(b.name), String(b.nation)),
				"newcomer mismatch: %s is %s" % [b.name, b.nation])
	# migration: corrupt names like a pre-1.3h save, load must repair AI boxers
	var victim: Dictionary = simn.boxers[0]
	victim.nation = "Filipino"
	victim.name = "Dmitri Petrov"
	victim.mine = false
	var mine_boxer: Dictionary = simn.boxers[1]
	mine_boxer.mine = true
	mine_boxer.nation = "Greek"
	mine_boxer.name = "Long Customname"
	assert(simn.save_game("user://canvas_slot3.json"), "save corrupt-name world")
	var simn2 = SimScript.new()
	assert(simn2.load_game("user://canvas_slot3.json"), "load corrupt-name world")
	var fixed = simn2.by_id(int(victim.id))
	assert(simn2.name_matches_nation(String(fixed.name), String(fixed.nation)),
		"migration repaired name: %s is %s" % [fixed.name, fixed.nation])
	assert(String(simn2.by_id(int(mine_boxer.id)).name) == "Long Customname",
		"player-created name untouched by migration")
	for b in simn2.boxers:
		if not b.mine:
			assert(simn2.name_matches_nation(String(b.name), String(b.nation)),
				"post-migration mismatch: %s is %s" % [b.name, b.nation])
	print("name/nation tests passed, brother pairs=", bro_pairs)
	# --- v1.4 systems ---
	var sim4 = SimScript.new(4242)
	sim4.generate_world(40)
	assert(sim4.promoters.size() >= 6, "promoters exist")
	assert(sim4.booked_bouts.size() >= 8, "bouts booked ahead at world start")
	# hierarchy: journeyman cannot challenge champion
	var champ4: Dictionary = sim4.by_id(sim4.champion_of(7, "WCB"))
	champ4.booked_bout = -1
	var journeyman: Dictionary = sim4.rankings(7)[35]
	journeyman.booked_bout = -1; journeyman.rest_weeks = 0; journeyman.injured_weeks = 0
	journeyman.regional_belts = []; journeyman.custom_belts = []; journeyman.former_champion = false
	journeyman.undisputed_divs = []; journeyman.losses = maxi(5, int(journeyman.losses))
	var blocked = sim4.challenge_check(journeyman, champ4)
	print("journeyman vs champ: ", blocked)
	assert(not bool(blocked.ok), "journeyman blocked from title shot")
	assert(String(blocked.reason).contains("title shot"), "reason explained")
	# top contender can
	var contender: Dictionary = sim4.rankings(7, "WCB")[1]
	if contender.id == champ4.id: contender = sim4.rankings(7, "WCB")[2]
	contender.booked_bout = -1; contender.rest_weeks = 0; contender.injured_weeks = 0
	champ4.rest_weeks = 0; champ4.injured_weeks = 0
	var allowed = sim4.challenge_check(contender, champ4)
	print("contender vs champ: ", allowed)
	assert(bool(allowed.ok) and int(allowed.rounds) == 12, "title fight 12 rounds")
	# booked fighter unavailable
	var bout4 = sim4.book_bout(contender, champ4, 5)
	assert(not bout4.is_empty(), "booking succeeds")
	assert(not sim4.available(champ4), "booked champion unavailable")
	var third: Dictionary = sim4.rankings(7)[4]
	third.booked_bout = -1; third.rest_weeks = 0
	var vs_booked = sim4.challenge_check(third, champ4)
	assert(not bool(vs_booked.ok) and String(vs_booked.reason).contains("Booked"), "cannot challenge booked fighter")
	sim4.cancel_booking(bout4, "")
	# fight lengths by level
	var debut_a = sim4.make_boxer(3, 0.3, 19); debut_a.wins = 1; debut_a.losses = 0
	var debut_b = sim4.make_boxer(3, 0.3, 19); debut_b.wins = 2; debut_b.losses = 0
	sim4.boxers.append(debut_a); sim4.boxers.append(debut_b)
	assert(sim4.rounds_for(debut_a, debut_b) == 4, "early bout 4 rounds")
	debut_a.wins = 6; debut_b.wins = 6
	assert(sim4.rounds_for(debut_a, debut_b) == 6, "prospect bout 6 rounds")
	var elim_a: Dictionary = sim4.rankings(5)[2]; var elim_b: Dictionary = sim4.rankings(5)[6]
	assert(sim4.rounds_for(elim_a, elim_b) == 10, "eliminator 10 rounds")
	# decision and draw types occur; decisions only at scheduled end
	var dec_types = {}
	for trial in 800:
		var d = trial % 8
		var pool = sim4.rankings(d)
		var x: Dictionary = pool[sim4.rng.randi() % mini(16, pool.size())]
		var y: Dictionary = pool[sim4.rng.randi() % mini(16, pool.size())]
		if x.id == y.id: continue
		var rounds = [4, 6, 8, 10, 12][trial % 5]
		var f4 = sim4.new_fight(x, y, rounds)
		while not f4.done:
			sim4.fight_round(f4, "Balanced", "Balanced")
		dec_types[f4.method] = int(dec_types.get(f4.method, 0)) + 1
		if String(f4.method).contains("Decision") and not String(f4.method).contains("Technical"):
			assert(int(f4.round) == rounds, "decision only after final round")
		if String(f4.method).contains("Draw") and not String(f4.method).contains("Technical"):
			assert(int(f4.round) == rounds, "draw only after final round")
	print("v1.4 methods: ", dec_types)
	for t in ["Unanimous Decision", "Split Decision", "Majority Decision"]:
		assert(int(dec_types.get(t, 0)) > 0, "decision type occurs: " + t)
	var draws_seen = int(dec_types.get("Split Draw", 0)) + int(dec_types.get("Majority Draw", 0)) + int(dec_types.get("Unanimous Draw", 0))
	assert(draws_seen > 0, "draw types occur")
	# undefeated fighters exist
	var undefeated = 0
	for b in sim4.boxers:
		if sim4.is_undefeated(b) and int(b.wins) >= 8: undefeated += 1
	print("undefeated 8+ wins: ", undefeated)
	assert(undefeated >= 5, "undefeated fighters exist")
	# custom belt and stadium persist
	var cb = sim4.add_custom_belt("Athens Crown", 7, "#e8b830")
	assert(not cb.is_empty(), "custom belt created")
	assert(sim4.champion_of(7, "Athens Crown") != -1, "custom belt holder crowned")
	var cv = sim4.add_custom_venue("Panathenaic Arena", "Athens", "Greek", 5, 45000)
	assert(not cv.is_empty() and sim4.all_venues().size() > 16, "custom venue in pool")
	# promoter superfight offer generated for a worthy stable fighter
	var star: Dictionary = sim4.rankings(6)[0]
	star.mine = true; star.booked_bout = -1; star.banned_weeks = 0
	for body in Sim.BODIES:
		var holder = sim4.by_id(sim4.champion_of(6, body))
		if holder.id != star.id: sim4._remove_belt(holder, body, 6)
		sim4._award_belt(star, body, 6)
	assert(sim4.is_undisputed(star), "star undisputed")
	sim4.week = 3
	var offers_before = sim4.offers.size()
	for i in 12:
		sim4._promoter_week()
		if sim4.offers.size() > offers_before: break
	print("promoter offers: ", sim4.offers.size())
	assert(sim4.offers.size() > offers_before, "promoter superfight offer generated")
	# weight-move superfight: former undisputed crosses division for a belt
	var mover: Dictionary = sim4.rankings(5)[0]
	mover.mine = false; mover.booked_bout = -1; mover.rest_weeks = 0; mover.injured_weeks = 0
	if mover.undisputed_divs.is_empty(): mover.undisputed_divs.append("Welterweight")
	var target_champ: Dictionary = sim4.by_id(sim4.champion_of(6, "WCB"))
	target_champ.booked_bout = -1; target_champ.rest_weeks = 0; target_champ.injured_weeks = 0; target_champ.mine = false
	var super_bout = sim4.book_bout(mover, target_champ, 8, "SUPERFIGHT", 5.0, 0, true)
	print("superfight bout: ", super_bout)
	assert(not super_bout.is_empty() and int(super_bout.rounds) == 12, "cross-division superfight booked")
	assert(not super_bout.stakes.is_empty(), "superfight has belts at stake")
	# two years of booked world: cards run, activity realistic, saves migrate
	var sim5 = SimScript.new(31337)
	sim5.generate_world(40)
	var cb5 = sim5.add_custom_belt("Aegean Title", -1, "#3050c0")
	sim5.add_custom_venue("Kallimarmaro Bowl", "Athens", "Greek", 4, 30000)
	for i in 104:
		sim5.advance_week()
	var max_fights_year = 0
	for b in sim5.boxers:
		max_fights_year = maxi(max_fights_year, int(b.fights_year))
	print("after 2y booked world: booked=", sim5.booked_bouts.size(), " cards=", sim5.cards.size(),
		" max fights this year=", max_fights_year, " offers=", sim5.offers.size())
	assert(sim5.cards.size() >= 10, "cards keep running")
	assert(max_fights_year <= 7, "activity realistic")
	assert(sim5.save_game("user://canvas_slot2.json"), "save v1.4")
	var sim6 = SimScript.new()
	assert(sim6.load_game("user://canvas_slot2.json"), "load v1.4")
	assert(sim6.custom_belts.size() == 1 and sim6.custom_venues.size() == 1, "custom belt/venue persist")
	assert(sim6.promoters.size() >= 6, "promoters persist")
	assert(sim6.champion_of(7, "Aegean Title") != -1, "custom belt holder persists")
	for i in 8:
		sim6.advance_week()
	print("V1.4 TESTS PASSED")

	# --- v1.5 systems ---
	var sim7 = SimScript.new(777)
	sim7.generate_world(40)
	# new nationalities with flags and matched name pools
	for nation in ["Panamanian", "Puerto Rican", "Jamaican", "Angolan", "Congolese",
			"Egyptian", "Venezuelan", "Dominican", "Colombian", "Nicaraguan", "South African"]:
		assert(sim7.NATIONS.has(nation), "nation exists: " + nation)
		assert(sim7.flag_of(nation) != "🏳️", "flag exists: " + nation)
		var pool7: Dictionary = sim7.NAME_POOL[nation]
		assert(pool7.first.size() >= 16 and pool7.last.size() >= 16, "full pool: " + nation)
		for i in 60:
			var nm = sim7.random_name(nation)
			assert(sim7.name_matches_nation(nm, nation), "name matches %s: %s" % [nation, nm])
	print("nations v1.5=", sim7.NATIONS.size())
	assert(sim7.NATIONS.size() >= 41, "41+ nations")
	for b in sim7.boxers:
		assert(sim7.name_matches_nation(String(b.name), String(b.nation)),
			"world name mismatch: %s is %s" % [b.name, b.nation])
	# CPU offers: generated for stable, fields complete
	var my_man: Dictionary = sim7.rankings(6)[8]
	my_man.mine = true; my_man.booked_bout = -1; my_man.banned_weeks = 0; my_man.injured_weeks = 0; my_man.rest_weeks = 0
	var offer = sim7.generate_cpu_offer(true)
	print("cpu offer: ", offer)
	assert(not offer.is_empty(), "CPU offer generated")
	for k in ["kind", "purse", "rounds", "venue", "weeks", "expires_abs", "stakes", "from_name", "note"]:
		assert(offer.has(k), "offer field " + k)
	assert(int(offer.purse) > 0 and int(offer.rounds) in [4, 6, 8, 10, 12], "offer purse/rounds sane")
	assert(sim7.offers_badge() >= 1, "offers badge count")
	# negotiate: purse up or walk away, never both/neither broken
	var purse_before = int(offer.purse)
	var neg = sim7.negotiate_offer(int(offer.id))
	print("negotiate: ", neg)
	assert(bool(neg.walked) or int(neg.purse) > purse_before or not bool(neg.ok), "negotiation outcome sane")
	# accept a fresh offer books the fight
	sim7.offers.clear()
	my_man.booked_bout = -1
	var offer2 = sim7.generate_cpu_offer(true)
	assert(not offer2.is_empty(), "second CPU offer generated")
	var money_before = sim7.money
	assert(sim7.accept_offer(int(offer2.id)), "offer accepted")
	assert(int(my_man.booked_bout) != -1, "accepted offer books bout")
	assert(sim7.money > money_before, "signing money banked")
	assert(sim7.offers_badge() == 0, "inbox cleared after accept")
	# decline removes offer
	sim7.cancel_booking(sim7.booked_bout_of(my_man), "")
	my_man.rest_weeks = 0
	var offer3 = sim7.generate_cpu_offer(true)
	assert(not offer3.is_empty(), "third CPU offer generated")
	sim7.decline_offer(int(offer3.id))
	assert(sim7.offers.is_empty(), "declined offer removed")
	# offers arrive by advancing weeks too
	var offers_seen = 0
	for i in 26:
		sim7.advance_week()
		offers_seen += sim7.offers.size()
		sim7.offers.clear()
		if int(my_man.booked_bout) != -1:
			sim7.cancel_booking(sim7.booked_bout_of(my_man), "")
		my_man.rest_weeks = 0; my_man.injured_weeks = 0; my_man.banned_weeks = 0
	print("offers seen over 26 weeks=", offers_seen)
	assert(offers_seen >= 3, "CPU offers arrive over time")
	# commentary: rich, specific, no repeated sentences within a fight
	var cx: Dictionary = sim7.rankings(7)[1]
	var cy: Dictionary = sim7.rankings(7)[3]
	var cf = sim7.new_fight(cx, cy, 12)
	var sentences = {}
	var repeats = 0
	var total_words = 0
	while not cf.done:
		var line = sim7.fight_round(cf, "Pressure", "Counter")
		total_words += line.split(" ").size()
		for sent in line.split(". "):
			var key = sent.strip_edges()
			if key.length() < 25: continue
			if sentences.has(key): repeats += 1
			sentences[key] = true
	print("commentary lines=", cf.log.size(), " words=", total_words, " repeats=", repeats)
	for line in cf.log: print(line)
	assert(total_words >= cf.log.size() * 28, "commentary is rich per round")
	assert(repeats == 0, "no repeated commentary sentences in a fight")
	# knockdown count distribution over many fights
	var counts = {"flash": 0, "wobbly": 0, "normal": 0, "counted_out": 0, "total": 0}
	var rise_hist = {}
	for trial in 600:
		var d7 = trial % 8
		var pool7b = sim7.rankings(d7)
		var x7: Dictionary = pool7b[sim7.rng.randi() % mini(14, pool7b.size())]
		var y7: Dictionary = pool7b[sim7.rng.randi() % mini(14, pool7b.size())]
		if x7.id == y7.id: continue
		var f7 = sim7.new_fight(x7, y7, 12)
		while not f7.done:
			sim7.fight_round(f7, "All-Out Pace", "Pressure")
		for cnt in f7.count_log:
			counts.total += 1
			rise_hist[int(cnt.rise_at)] = int(rise_hist.get(int(cnt.rise_at), 0)) + 1
			if bool(cnt.counted_out): counts.counted_out += 1
			elif bool(cnt.flash): counts.flash += 1
			elif bool(cnt.wobbly): counts.wobbly += 1
			else: counts.normal += 1
			assert(int(cnt.rise_at) >= 2 and int(cnt.rise_at) <= 10, "rise count in range")
			assert(cnt.sequence.size() == int(cnt.rise_at), "count sequence length")
	print("knockdown counts: ", counts, " rise_hist=", rise_hist)
	assert(int(counts.total) >= 80, "knockdowns happen with counts")
	assert(int(counts.flash) > 0, "flash knockdowns occur")
	assert(int(counts.counted_out) > 0, "count-outs occur")
	assert(int(counts.counted_out) < int(counts.total) * 0.6, "most men beat the count")
	# save/load preserves offers inbox
	sim7.offers.clear()
	my_man.booked_bout = -1; my_man.rest_weeks = 0; my_man.injured_weeks = 0; my_man.banned_weeks = 0
	var offer4 = sim7.generate_cpu_offer(true)
	assert(not offer4.is_empty(), "offer for save test")
	assert(sim7.save_game("user://canvas_slot1.json"), "save v1.5")
	var sim8 = SimScript.new()
	assert(sim8.load_game("user://canvas_slot1.json"), "load v1.5")
	assert(sim8.offers.size() == 1, "offers inbox persists")
	assert(String(sim8.offers[0].kind) == String(offer4.kind), "offer kind persists")
	assert(sim8.NATIONS.size() == sim7.NATIONS.size(), "nations persist")
	print("V1.5 TESTS PASSED")
	# ---------- v1.6G ----------
	var sim9 = SimScript.new(777)
	sim9.generate_world(40, {"start_year": 1956, "bare_knuckle": false, "ref_sensitivity": "Strict", "outside_life": true, "ped_testing": "Strict"})
	assert(sim9.year == 1956, "custom start year")
	assert(String(sim9.settings.ref_sensitivity) == "Strict", "ref setting stored")
	# amateur pedigree exists, elite fast-track
	var elites = 0
	for b in sim9.boxers:
		assert(b.has("am_wins") and b.has("pedigree"), "amateur fields")
		if sim9.is_elite_amateur(b): elites += 1
	print("elite amateurs=", elites)
	var prospect: Dictionary = sim9.rankings(4)[30]
	prospect.wins = 1; prospect.losses = 0; prospect.draws = 0; prospect.ncs = 0
	prospect.history = []
	prospect.am_wins = 396; prospect.am_losses = 1; prospect.am_medal = "Gold"; prospect.pedigree = 99
	prospect.booked_bout = -1; prospect.injured_weeks = 0; prospect.rest_weeks = 0; prospect.banned_weeks = 0
	var champ9: Dictionary = sim9.by_id(sim9.champion_of(4, "WCB"))
	champ9.booked_bout = -1; champ9.injured_weeks = 0; champ9.rest_weeks = 0; champ9.banned_weeks = 0
	var fast = sim9.challenge_check(prospect, champ9)
	print("elite amateur title check: ", fast)
	assert(not bool(fast.ok), "v3.0 elite amateur still needs 10 pro fights for a title shot")
	# bare knuckle rules
	var simb = SimScript.new(888)
	simb.generate_world(40, {"start_year": 2026, "bare_knuckle": true, "ref_sensitivity": "Lenient", "outside_life": false, "ped_testing": "Relaxed"})
	assert(simb.is_bare_knuckle(), "BK mode on")
	assert(simb.rounds_for(simb.rankings(7)[0], simb.rankings(7)[1]) == 5, "BK 5 rounds")
	assert(simb.div_name(7).begins_with("BK "), "BK division naming")
	var bkf = simb.new_fight(simb.rankings(7)[0], simb.rankings(7)[1], 5)
	assert(bool(bkf.bare_knuckle) and int(bkf.round_minutes) == 2, "BK fight 2-min rounds")
	assert(String(bkf.referee) != "" and String(bkf.ref_sensitivity) != "", "referee assigned")
	while not bkf.done:
		simb.fight_round(bkf, "Pressure", "Pressure")
	assert(int(bkf.round) <= 5, "BK fight ends within 5")
	# outside life off: no life events over weeks
	for i in 12: simb.advance_week()
	var life_total = 0
	for b in simb.boxers: life_total += int(b.get("life_events", 0))
	assert(life_total == 0, "outside life disabled means no events")
	# outside life on: events happen over time
	var siml = SimScript.new(999)
	siml.generate_world(40, {"start_year": 2026, "outside_life": true})
	for i in 52: siml.advance_week()
	var life_on = 0
	for b in siml.boxers: life_on += int(b.get("life_events", 0))
	print("outside life events in a year=", life_on)
	assert(life_on >= 1, "outside life events occur when on")
	# recommend retirement accept + farewell + decline path
	var old_man: Dictionary = sim9.rankings(7)[20]
	old_man.mine = true; old_man.age = 41; old_man.losses = 14; old_man.damage = 90.0
	old_man.earnings = 5000000; old_man.booked_bout = -1
	var rec9 = sim9.recommend_retirement(old_man, false, true)
	assert(bool(rec9.accepted) and bool(old_man.retired), "retirement recommendation accepted")
	var fare: Dictionary = sim9.rankings(7)[25]
	fare.mine = true; fare.booked_bout = -1
	var rec2 = sim9.recommend_retirement(fare, true, true)
	assert(bool(rec2.accepted) and bool(fare.farewell) and not bool(fare.retired), "farewell fight agreed")
	# life-changing injury forced retirement (forced via extreme damage loop)
	var hurt: Dictionary = sim9.rankings(6)[10]
	hurt.damage = 400.0; hurt.training_injuries = 30; hurt.age = 39
	var forced = false
	for i in 300:
		if sim9._maybe_life_changing_injury(hurt, true):
			forced = true
			break
	assert(forced and bool(hurt.retired), "life-changing injury forces retirement")
	assert(String(hurt.forced_retirement) != "", "forced retirement recorded")
	# promoter exchange
	var exchanged = false
	for i in 60:
		if sim9._promoter_exchange():
			exchanged = true
			break
	assert(exchanged, "promoter athlete exchange happens")
	# referee sensitivity affects foul chance
	var fouler: Dictionary = sim9.rankings(5)[5]
	assert(sim9._foul_chance(fouler, "Pressure", "Strict") > sim9._foul_chance(fouler, "Pressure", "Lenient"), "strict ref calls more fouls")
	# settings + pedigree persist save/load
	assert(sim9.save_game("user://canvas_slot1.json"), "save v1.6G")
	var sim10 = SimScript.new()
	assert(sim10.load_game("user://canvas_slot1.json"), "load v1.6G")
	assert(sim10.year == 1956 and String(sim10.settings.ref_sensitivity) == "Strict", "settings persist")
	assert(sim10.by_id(int(prospect.id)).has("am_wins"), "amateur persists")
	print("V1.6G TESTS PASSED")

	# --- v1.7: all weight classes + regional circuits ---
	var sim17 = SimScript.new(4242)
	sim17.generate_world(40, {"start_year": 2026, "start_level": "Regional"})
	assert(Sim.DIVISIONS.size() == 18, "18 divisions incl bridgerweight")
	assert(Sim.DIVISIONS[0] == "Minimumweight" and Sim.DIVISIONS[16] == "Bridgerweight" and Sim.DIVISIONS[17] == "Heavyweight", "division order")
	assert(int(Sim.DIV_LIMITS_LB[16]) == 224 and int(Sim.DIV_LIMITS_LB[0]) == 105, "lb limits")
	for d in Sim.DIVISIONS.size():
		var rr17 = sim17.rankings(d)
		assert(rr17.size() == int(Sim.DIV_POOL[d]), "pool size div %d" % d)
		for body in Sim.BODIES:
			assert(sim17.champion_of(d, body) != -1, "champion %s div %d" % [body, d])
		for b in rr17:
			assert(sim17.div_for_weight(float(b.weight_kg)) == d or (d == 17 and float(b.weight_kg) > 101.6), "weight in division")
			assert(Sim.REGIONS.has(String(b.region)), "region assigned")
			assert(String(b.region) == sim17.region_of(String(b.nation)), "region matches nation")
	# regional gate: a regional Greek cannot challenge a Japanese man
	var greek: Dictionary = {}
	var japanese: Dictionary = {}
	var greek_local: Dictionary = {}
	var ww = sim17.rankings(10)
	greek = ww[15]; japanese = ww[16]; greek_local = ww[17]
	greek.nation = "Greek"; greek.region = sim17.region_of("Greek")
	japanese.nation = "Japanese"; japanese.region = sim17.region_of("Japanese")
	greek_local.nation = "Albanian"; greek_local.region = sim17.region_of("Albanian")
	greek.mine = true; sim17.apply_start_level(greek)
	assert(int(greek.circuit) == 0, "regional start puts signing on home circuit")
	for x in [greek, japanese, greek_local]:
		x.booked_bout = -1; x.injured_weeks = 0; x.rest_weeks = 0; x.banned_weeks = 0; x.unavailable_weeks = 0
		x.circuit = 0
	var blocked17 = sim17.challenge_check(greek, japanese)
	assert(not bool(blocked17.ok) and String(blocked17.reason).contains("circuit"), "regional man blocked from far opponent: " + String(blocked17.reason))
	# graduation after circuit wins
	greek.circuit_wins = 2
	sim17._circuit_progress(greek, true, [])
	assert(int(greek.circuit) >= 1, "graduates to National after circuit wins")
	# regional rankings + champion
	var balkans = sim17.regional_rankings(10, "Greece & Balkans")
	assert(balkans.size() >= 1, "regional rankings populated")
	for b in balkans: assert(String(b.region) == "Greece & Balkans", "regional list only locals")
	assert(not sim17.regional_champion(10, "Greece & Balkans").is_empty(), "regional champion crowned")
	# offers for a regional man stay local
	var local_offers = 0
	for i in 30:
		var off = sim17.generate_cpu_offer(true)
		if not off.is_empty():
			var opp17 = sim17.by_id(int(off.opp_id))
			if int(off.mine_id) == int(greek.id):
				local_offers += 1
				assert(sim17.circuit_allows(greek, opp17), "offer opponent within circuit map")
		sim17.offers.clear()
	print("regional offers checked=", local_offers)
	# migration: fabricate a pre-1.7 eight-division save from this world
	var sim_old = SimScript.new(777)
	sim_old.generate_world(40, {"start_year": 2026, "start_level": "World"})
	# squash everyone into old indices by nearest old division, version old
	var old_map_back = {0:0,1:0,2:0,3:1,4:1,5:2,6:2,7:3,8:3,9:4,10:4,11:5,12:5,13:6,14:6,15:7,16:7,17:7}
	var keep: Array = []
	var per_old = {}
	for b in sim_old.boxers:
		var od = int(old_map_back[int(b.div)])
		per_old[od] = int(per_old.get(od, 0)) + 1
		if int(per_old[od]) <= 40:
			b.div = od
			keep.append(b)
	sim_old.boxers = keep
	sim_old.champions = {}
	for d in 8:
		sim_old.champions[d] = {"WCB": int(sim_old.rankings(d)[0].id), "GBA": int(sim_old.rankings(d)[1].id)}
	assert(sim_old.save_game("user://canvas_old17.json"), "save old-format")
	# stamp it as pre-1.7
	var odata: Dictionary = Sim._read_save_data("user://canvas_old17.json")
	odata["version"] = "1.6G"
	var wf = FileAccess.open("user://canvas_old17.json", FileAccess.WRITE)
	wf.store_string(JSON.stringify(odata)); wf.close()
	var sim_mig = SimScript.new()
	assert(sim_mig.load_game("user://canvas_old17.json"), "load migrated save")
	for d in Sim.DIVISIONS.size():
		assert(sim_mig.rankings(d).size() >= 20, "migrated division %d populated (%d)" % [d, sim_mig.rankings(d).size()])
		for body in Sim.BODIES:
			assert(sim_mig.champion_of(d, body) != -1, "migrated champion %s div %d" % [body, d])
	for b in sim_mig.boxers:
		assert(int(b.div) >= 0 and int(b.div) < 18, "migrated div in range")
		assert(String(b.get("region", "")) != "", "migrated region set")
	print("migrated boxers=", sim_mig.boxers.size())
	# world still simulates with 18 divisions
	for i in 26: sim17.advance_week()
	assert(sim17.cards.size() > 0, "cards run in 18-division world")
	print("V1.7 TESTS PASSED")

	# ---- v1.8: real boxers, eras, fast saves ----
	var total_real = Sim.real_rows().size()
	print("real database rows=", total_real)
	assert(total_real >= 400, "real database 400+ (%d)" % total_real)
	var seen_names = {}
	for r in Sim.real_rows():
		assert(not seen_names.has(r.name), "no duplicate real name %s" % r.name)
		seen_names[r.name] = true
		assert(int(r.div) >= 0 and int(r.div) < 18, "real div in range %s" % r.name)
		assert(int(r.birth) >= 1900 and int(r.birth) <= 2012, "real birth sane %s" % r.name)
		assert(int(r.debut) >= int(r.birth) + 14 and int(r.debut) <= int(r.birth) + 52, "real debut sane %s" % r.name)
	var journeymen = 0
	for r in Sim.real_rows():
		if int(r.rating) < 70: journeymen += 1
	print("real journeymen/gatekeepers (rating<70)=", journeymen)
	assert(journeymen >= 80, "journeymen present in database")
	for _old in []: pass
	sim = null; sim2 = null; sim3 = null; simv = null; simv2 = null; simn = null; simn2 = null
	sim4 = null; sim5 = null; sim6 = null; sim7 = null; sim8 = null; sim9 = null
	simb = null; siml = null; sim10 = null; sim17 = null; sim_old = null; sim_mig = null
	for era in Sim.ERAS:
		var rng_e: Array = Sim.ERA_RANGES[era]
		var mid = (int(rng_e[0]) + int(rng_e[1])) / 2
		var active = Sim.real_active(mid)
		print("era ", era, " mid=", mid, " active real=", active.size())
		assert(active.size() >= 60, "era %s has 60+ active real men (%d)" % [era, active.size()])
		var sim_e = SimScript.new(100 + mid)
		sim_e.generate_world(40, {"start_year": mid, "roster": "Real", "era": era, "start_level": "World"})
		var real_count = 0
		var low_count = 0
		for b in sim_e.boxers:
			if bool(b.get("real", false)):
				real_count += 1
				assert(int(b.age) >= 16 and int(b.age) <= 50, "real age sane %s %d" % [b.name, int(b.age)])
				assert(String(b.name) == String(b.real_name), "real name intact")
				if sim_e.overall(b) < 70: low_count += 1
		print("era ", era, " world real=", real_count, " low-rated=", low_count, " total=", sim_e.boxers.size())
		assert(real_count >= 60, "era %s world real count" % era)
		assert(low_count >= 8, "era %s journeymen in world" % era)
		for d in Sim.DIVISIONS.size():
			# v1.9 ALL real: thin early divisions stay thin and honest
			assert(sim_e.rankings(d).size() >= 2, "era %s division %d populated" % [era, d])
			for body in sim_e.bodies():
				assert(sim_e.champion_of(d, body) != -1, "era %s champion div %d %s" % [era, d, body])
		for i in 8: sim_e.advance_week()
		assert(sim_e.cards.size() > 0, "era %s cards run" % era)
		sim_e = null
	# era stars present at the right age
	var sim70 = SimScript.new(1974)
	sim70.generate_world(40, {"start_year": 1974, "roster": "Real", "era": "1970-1979", "start_level": "World"})
	var ali = {}
	for b in sim70.boxers:
		if String(b.get("real_name", "")) == "Muhammad Ali": ali = b
	assert(not ali.is_empty(), "Ali in 1974 world")
	assert(int(ali.age) == 32, "Ali age 32 in 1974 (%d)" % int(ali.age))
	assert(sim70.overall(ali) >= 88, "Ali elite overall (%d)" % sim70.overall(ali))
	# mixed mode: real stars + generated fill
	var sim_mix = SimScript.new(2015)
	sim_mix.generate_world(40, {"start_year": 2015, "roster": "Mixed", "era": "2011-2020", "start_level": "World"})
	var mix_real = 0
	for b in sim_mix.boxers:
		if bool(b.get("real", false)): mix_real += 1
	print("mixed real=", mix_real, " total=", sim_mix.boxers.size())
	assert(mix_real >= 40 and mix_real < sim_mix.boxers.size(), "mixed roster blends")
	# binary save roundtrip keeps real names; meta summary works
	assert(sim70.save_game("user://canvas_real.json"), "save real world")
	var sum_r = Sim.slot_summary("user://canvas_real.json")
	assert(int(sum_r.year) == 1974, "meta summary year")
	var sim70b = SimScript.new()
	assert(sim70b.load_game("user://canvas_real.json"), "load real world")
	var ali2 = {}
	for b in sim70b.boxers:
		if String(b.get("real_name", "")) == "Muhammad Ali": ali2 = b
	assert(not ali2.is_empty() and String(ali2.name) == "Muhammad Ali", "Ali survives save/load unrenamed")
	# old JSON save still loads
	var legacy = {"version": "1.7", "week": 3, "year": 2026, "money": 5000, "boxers": sim70b.boxers.slice(0, 40), "champions": {}, "news": [], "settings": sim70b.settings, "gym_name": "Legacy Gym", "next_id": 9999}
	var lf = FileAccess.open("user://canvas_legacy.json", FileAccess.WRITE)
	lf.store_string(JSON.stringify(legacy)); lf.close()
	DirAccess.remove_absolute("user://canvas_legacy.json.meta")
	var sim_leg = SimScript.new()
	assert(sim_leg.load_game("user://canvas_legacy.json"), "legacy JSON save loads")
	# v3.1 rich worlds are big: free earlier worlds so the suite fits in memory
	sim = null
	sim2 = null
	sim3 = null
	simv = null
	simv2 = null
	simn = null
	simn2 = null
	sim4 = null
	sim5 = null
	sim6 = null
	sim7 = null
	sim8 = null
	sim9 = null
	simb = null
	siml = null
	sim10 = null
	sim17 = null
	sim_old = null
	sim_mig = null
	sim70 = null
	sim_mix = null
	sim70b = null
	sim_leg = null
	print("V1.8 TESTS PASSED")

	# ---- hotfix 1.8h: auto-advance pause conditions ----
	var sim_a = SimScript.new(818)
	sim_a.generate_world(40, {"start_year": 2026, "start_level": "World"})
	var auto_man = sim_a.rankings(17)[20]
	auto_man.mine = true
	auto_man.injured_weeks = 0; auto_man.unavailable_weeks = 0; auto_man.banned_weeks = 0
	sim_a.offers.clear()
	# quiet week: nothing new, keep rolling
	var snap0 = sim_a.auto_snapshot()
	assert(sim_a.auto_pause_reason(snap0) == "", "auto: no change, no pause")
	# new ordinary offer pauses
	sim_a.offers.append({"id": 900001, "mine_id": int(auto_man.id), "opp_id": int(sim_a.rankings(17)[0].id),
		"kind": "Keep-Busy", "stakes": [], "expires_abs": sim_a.abs_week() + 3})
	var r_offer = sim_a.auto_pause_reason(snap0)
	assert(r_offer.contains("offer"), "auto: new offer pauses (%s)" % r_offer)
	# title offer outranks and is named as such
	sim_a.offers.append({"id": 900002, "mine_id": int(auto_man.id), "opp_id": int(sim_a.rankings(17)[1].id),
		"kind": "World Title Shot", "stakes": ["WCB"], "expires_abs": sim_a.abs_week() + 3})
	var r_title = sim_a.auto_pause_reason(snap0)
	assert(r_title.contains("Title"), "auto: title offer pauses first (%s)" % r_title)
	sim_a.offers.clear()
	# injury in the stable pauses
	var snap1 = sim_a.auto_snapshot()
	auto_man.training_injuries = int(auto_man.training_injuries) + 1
	auto_man.injured_weeks = 4
	assert(sim_a.auto_pause_reason(snap1).contains("injured"), "auto: stable injury pauses")
	auto_man.injured_weeks = 0
	# outside-life trouble pauses
	var snap2 = sim_a.auto_snapshot()
	auto_man.life_events = int(auto_man.life_events) + 1
	auto_man.unavailable_weeks = 3
	assert(sim_a.auto_pause_reason(snap2).contains("Outside-life"), "auto: life event pauses")
	auto_man.unavailable_weeks = 0
	# ban pauses
	var snap3 = sim_a.auto_snapshot()
	auto_man.banned_weeks = 26
	assert(sim_a.auto_pause_reason(snap3).contains("banned"), "auto: ban pauses")
	auto_man.banned_weeks = 0
	# farewell agreement (retirement recommendation accepted) pauses
	var snap4 = sim_a.auto_snapshot()
	auto_man.farewell = true
	assert(sim_a.auto_pause_reason(snap4).contains("farewell"), "auto: farewell agreement pauses")
	auto_man.farewell = false
	# forced retirement pauses
	var snap5 = sim_a.auto_snapshot()
	auto_man.retired = true
	auto_man.forced_retirement = "life-changing injury"
	assert(sim_a.auto_pause_reason(snap5).contains("forced to retire"), "auto: forced retirement pauses")
	auto_man.retired = false; auto_man.forced_retirement = ""
	# fight night due pauses, and outranks an offer
	var opp_a = sim_a.rankings(17)[0]
	if int(opp_a.id) == int(auto_man.id): opp_a = sim_a.rankings(17)[1]
	auto_man.booked_bout = 900003; auto_man.booked_opp = int(opp_a.id); auto_man.booked_abs = sim_a.abs_week()
	opp_a.booked_bout = 900003; opp_a.booked_opp = int(auto_man.id); opp_a.booked_abs = sim_a.abs_week()
	sim_a.booked_bouts.append({"id": 900003, "a": int(auto_man.id), "b": int(opp_a.id),
		"week_abs": sim_a.abs_week(), "div": 17, "rounds": 12, "stakes": ["WCB"],
		"kind": "World Title", "venue": "Test Hall", "purse_mult": 1.0, "bias_id": -1, "superfight": false})
	var due_a = sim_a.player_fight_due()
	assert(not due_a.is_empty() and int(due_a.mine_id) == int(auto_man.id), "auto: player fight due found")
	var snap6 = sim_a.auto_snapshot()
	sim_a.offers.append({"id": 900004, "mine_id": int(auto_man.id), "opp_id": int(opp_a.id),
		"kind": "Keep-Busy", "stakes": [], "expires_abs": sim_a.abs_week() + 3})
	assert(sim_a.auto_pause_reason(snap6).contains("Fight night"), "auto: fight night pauses first")
	# a real quiet advance with an empty stable does not pause
	var sim_q = SimScript.new(819)
	sim_q.generate_world(40, {"start_year": 2026, "start_level": "World"})
	sim_q.offers.clear()
	var snap_q = sim_q.auto_snapshot()
	sim_q.advance_week()
	assert(sim_q.auto_pause_reason(snap_q) == "", "auto: quiet real week keeps rolling")
	print("V1.8h TESTS PASSED")

	sim = null
	sim2 = null
	sim3 = null
	simv = null
	simv2 = null
	simn = null
	simn2 = null
	sim4 = null
	sim5 = null
	sim6 = null
	sim7 = null
	sim8 = null
	sim9 = null
	simb = null
	siml = null
	sim10 = null
	sim17 = null
	sim_old = null
	sim_mig = null
	sim70 = null
	sim_mix = null
	sim70b = null
	sim_leg = null
	sim_a = null
	sim_q = null
	# ---- v1.9: all-real mode, real belts/venues/refs/promoters, free agency, BoxRec, record rows ----
	var sim19 = SimScript.new(1974)
	sim19.generate_world(40, {"start_year": 1974, "roster": "Real", "era": "1970-1979", "ratings": "BoxRec"})
	assert(sim19.boxers.size() > 150, "v1.9 real world populated")
	for b in sim19.boxers:
		assert(bool(b.get("real", false)), "v1.9 ALL real: no generated man (%s)" % b.name)
		assert(int(b.brother_id) == -1, "v1.9 no invented brothers in Real")
	for b in sim19.recruits():
		assert(bool(b.get("real", false)), "v1.9 signing pool all real")
	assert(sim19.bodies() == ["WCB", "GBA"], "v1.9 1974 bodies WBA/WBC only")
	assert(sim19.belt_label("WCB") == "WBA" and sim19.belt_label("GBA") == "WBC", "v1.9 real belt labels")
	assert(sim19.belt_label("Intercontinental") == "IBO", "v1.9 IBO minor")
	var greek19 = {"region": "Greece & Balkans"}
	assert(sim19.belt_label("Regional", greek19) == "EBU", "v1.9 EBU area title")
	assert(sim19.champion_of(17, "RING") != -1, "v1.9 The Ring champion crowned")
	var pnames19 = sim19.promoters.map(func(p): return String(p.name))
	assert(pnames19.has("Don King") and pnames19.has("Bob Arum"), "v1.9 real promoters 1974")
	assert(not pnames19.has("Eddie Hearn"), "v1.9 no anachronistic promoters")
	var venues19 = sim19.all_venues().map(func(v): return String(v.name))
	assert(venues19.has("Madison Square Garden") and venues19.has("Caesars Palace"), "v1.9 real venues 1974")
	assert(not venues19.has("T-Mobile Arena"), "v1.9 no anachronistic venues")
	var ref_names19 = []
	for i in 40: ref_names19.append(String(sim19.assign_referee().name))
	assert(not ref_names19.has("Kenny Bayless"), "v1.9 no anachronistic referees")
	# era bodies arrive on schedule
	var sim83 = SimScript.new(1983)
	sim83.generate_world(40, {"start_year": 1983, "roster": "Real", "era": "1980-1989"})
	assert(sim83.bodies().size() == 3 and sim83.belt_label("IBX") == "IBF", "v1.9 IBF from 1983")
	var sim24 = SimScript.new(2024)
	sim24.generate_world(40, {"start_year": 2024, "roster": "Real", "era": "2020-2026", "ratings": "BoxRec"})
	assert(sim24.bodies().size() == 4 and sim24.belt_label("WBX") == "WBO", "v1.9 WBO by 2024")
	assert(sim24.promoters.map(func(p): return String(p.name)).has("Eddie Hearn"), "v1.9 Hearn in 2024")
	# free agency: expiry, release, sign a real star
	var star19 = sim19.rankings(17)[2]
	star19.promoter_id = int(sim19.promoters[0].id)
	star19.contract_weeks = 1
	star19.banned_weeks = 10 # banned men cannot be instantly re-signed by a promoter in the same week (flake guard)
	sim19._contracts_week()
	star19.banned_weeks = 0
	assert(sim19.is_free_agent(star19), "v1.9 contract expiry makes free agent")
	sim19.money = 5000000
	assert(sim19.sign_boxer(star19), "v1.9 sign real free agent any rank")
	assert(star19.mine and int(star19.contract_weeks) == 104, "v1.9 signed on contract")
	var cut19 = sim19.rankings(17)[5]
	cut19.promoter_id = int(sim19.promoters[0].id); cut19.mine = false
	sim19.release_to_free_agency(cut19, "released")
	assert(sim19.is_free_agent(cut19), "v1.9 promoter release to free agency")
	assert(sim19.free_agents().size() > 20, "v1.9 free agent market exists")
	# BoxRec: quality pays, rankings by points, stars
	assert(sim19.boxrec_ratings(), "v1.9 boxrec setting")
	var ranked19 = sim19.rankings(17)
	for i in ranked19.size() - 1:
		assert(sim19.boxrec_points(ranked19[i]) >= sim19.boxrec_points(ranked19[i + 1]), "v1.9 boxrec ranking order")
	var journeyman19 = ranked19[ranked19.size() - 1]
	var pts_before21 = sim19.boxrec_points(journeyman19)
	sim19._update_boxrec(journeyman19, ranked19[0], int(journeyman19.id), "KO")
	assert(sim19.boxrec_points(journeyman19) > pts_before21 + 40.0, "v1.9 beating quality pays big points")
	assert(sim19.bout_stars(ranked19[0], ranked19[1]) >= 4, "v1.9 star rating top bout")
	assert(sim19.bout_stars(journeyman19, ranked19[ranked19.size() - 2]) <= 2, "v1.9 star rating low bout")
	# record rows carry BoxRec fields and badges
	var hist19 = ranked19[0].history
	assert(not hist19.is_empty() and hist19[0].has("opp_w") and hist19[0].has("rounds_total"), "v1.9 record row fields")
	assert(Sim.result_badge({"result": "W", "method": "KO"}) == "W-KO", "v1.9 badge W-KO")
	assert(Sim.result_badge({"result": "L", "method": "Unanimous Decision"}) == "L-UD", "v1.9 badge L-UD")
	assert(Sim.result_badge({"result": "W", "method": "Decision"}) == "W-PTS", "v1.9 badge W-PTS")
	# a year of real weeks: still all real, debuts real
	for i in 52: sim19.advance_week()
	for b in sim19.boxers:
		assert(bool(b.get("real", false)) or bool(b.get("mine", false)), "v1.9 still all real after a year (%s)" % b.name)
	# save/load roundtrip keeps settings and purges nothing real
	sim19.save_game("user://canvas_v19.json")
	var sim19b = SimScript.new()
	assert(sim19b.load_game("user://canvas_v19.json"), "v1.9 save loads")
	assert(sim19b.boxrec_ratings() and sim19b.is_real_mode(), "v1.9 settings persist")
	for b in sim19b.boxers:
		assert(bool(b.get("real", false)) or bool(b.get("mine", false)), "v1.9 loaded world all real")
	# regression (v1.9h failure): a cross-division champion who retires
	# must vacate the belt in the neighbouring division too, and the new
	# holder must be active. Stripping only looked at his own division.
	var simx = SimScript.new(999)
	simx.generate_world(40)
	var xchamp_id = simx.champion_of(10, "WBX")
	var xchamp = simx.by_id(xchamp_id)
	simx.champions[11]["WBX"] = xchamp_id
	simx.sync_belt_list(xchamp)
	assert(simx.is_champion(xchamp), "cross-division champion recognised")
	simx._retire_boxer(xchamp, "test retirement")
	assert(simx.champion_of(10, "WBX") != xchamp_id, "own-division belt vacated on retirement")
	assert(simx.champion_of(11, "WBX") != xchamp_id, "cross-division belt vacated on retirement")
	var xholder = simx.by_id(simx.champion_of(11, "WBX"))
	assert(not xholder.is_empty() and not xholder.retired, "active champion WBX after cross-division retirement")

	sim = null
	sim2 = null
	sim3 = null
	simv = null
	simv2 = null
	simn = null
	simn2 = null
	sim4 = null
	sim5 = null
	sim6 = null
	sim7 = null
	sim8 = null
	sim9 = null
	simb = null
	siml = null
	sim10 = null
	sim17 = null
	sim_old = null
	sim_mig = null
	sim70 = null
	sim_mix = null
	sim70b = null
	sim_leg = null
	sim_a = null
	sim_q = null
	sim19 = null
	sim83 = null
	sim24 = null
	sim19b = null
	simx = null
	# --- v2.0: 0-0 records, debut pipeline, PTS rarity, Sandbox ---
	var sim20 = SimScript.new(2020)
	sim20.generate_world(40, {"records_start": "0-0", "mode": "Sandbox"})
	for b in sim20.boxers:
		assert(int(b.wins) == 0 and int(b.losses) == 0 and int(b.draws) == 0 and int(b.kos) == 0, "v2.0 everyone 0-0")
		assert(b.history.is_empty(), "v2.0 no seeded history")
	var am20 = 0
	for b in sim20.boxers:
		if int(b.get("am_wins", 0)) > 0: am20 += 1
	assert(am20 > 400, "v2.0 amateur records kept (%d)" % am20)
	var top20 = sim20.rankings(17)[0]
	var bot20 = sim20.rankings(17)[sim20.rankings(17).size() - 1]
	assert(sim20.overall(top20) >= sim20.overall(bot20), "v2.0 rankings by rating at 0-0")
	assert(sim20.is_sandbox() and sim20.zero_records_start(), "v2.0 settings read back")
	# real 0-0 too
	var sim20r = SimScript.new(1974)
	sim20r.generate_world(40, {"start_year": 1974, "roster": "Real", "era": "1970-1979", "records_start": "0-0"})
	for b in sim20r.boxers:
		assert(int(b.wins) == 0 and int(b.losses) == 0, "v2.0 real men 0-0 (%s)" % b.name)
	# debut pipeline across decades: 1985 career, 1990s men arrive in debut year
	var sim85 = SimScript.new(1985)
	sim85.generate_world(40, {"start_year": 1988, "roster": "Real", "era": "1980-1989"})
	var names85 = {}
	for b in sim85.boxers: names85[String(b.name)] = true
	var future90 = []
	for r in Sim.real_rows():
		if int(r.debut) >= 1990 and int(r.debut) <= 1992 and not names85.has(String(r.name)):
			future90.append(r)
	assert(future90.size() >= 10, "v2.0 90s debutants waiting (%d)" % future90.size())
	for i in 52 * 4: sim85.advance_week()
	assert(sim85.year >= 1991, "v2.0 career reached the 90s (%d)" % sim85.year)
	var arrived = 0
	var signable_debut = 0
	for r in future90:
		for b in sim85.boxers:
			if String(b.name) == String(r.name):
				arrived += 1
				if sim85.is_free_agent(b) or int(b.get("pro_since_abs", -1)) >= 0: signable_debut += 1
	assert(arrived >= 5, "v2.0 90s fighters entered in debut years (%d)" % arrived)
	print("v2.0 debut pipeline arrived=", arrived, " signable/marked=", signable_debut)
	# generated prospects yearly, 0-0, headline recruits
	var simgen = SimScript.new(777)
	simgen.generate_world(40)
	for i in 53: simgen.advance_week()
	var prospects = simgen.recruits().filter(func(b): return simgen.just_turned_pro(b))
	assert(prospects.size() >= 5, "v2.0 just-turned-pro headline recruits (%d)" % prospects.size())
	for b in prospects:
		assert(simgen.total_fights(b) == 0 and simgen.is_free_agent(b), "v2.0 prospect 0-0 free agent")
	# PTS rarity: seeded history + live decisions
	var pts_n = 0
	var dec_n = 0
	for b in simgen.boxers:
		for h in b.history:
			if String(h.method) == "Points" or String(h.method) == "Decision": pts_n += 1
			if String(h.method).contains("Decision"): dec_n += 1
	print("v2.0 seeded PTS=", pts_n, " decisions=", dec_n)
	assert(dec_n > pts_n * 4, "v2.0 seeded PTS rare vs UD/SD/MD")
	var live_pts = 0
	var live_dec = 0
	var pool20 = sim20.rankings(10)
	for trial in 150:
		var x: Dictionary = pool20[trial % 40]
		var y: Dictionary = pool20[(trial + 13) % 40]
		if x.id == y.id: continue
		var f20 = sim20.new_fight(x, y, 10)
		while not f20.done:
			sim20.fight_round(f20, "Balanced", "Balanced")
		if String(f20.method) == "Points": live_pts += 1
		if String(f20.method).contains("Decision"): live_dec += 1
	print("v2.0 live 10-round PTS=", live_pts, " decisions=", live_dec)
	assert(live_pts == 0, "v2.0 no PTS at 8+ rounds")
	assert(live_dec >= 1, "v2.0 decisions happen")
	# Sandbox controls
	var champ20 = sim20.by_id(sim20.champion_of(17, "WCB"))
	var morale_before = int(champ20.morale)
	var strip_res = sim20.sandbox_strip(champ20, "WCB", false)
	assert(bool(strip_res.ok), "v2.0 sandbox strip ok")
	assert(sim20.champion_of(17, "WCB") != int(champ20.id), "v2.0 belt stripped")
	assert(int(champ20.morale) < morale_before, "v2.0 demotion craters morale")
	var contender20 = sim20.rankings(17)[2]
	var award_res = sim20.sandbox_award(contender20, "WCB")
	assert(bool(award_res.ok) and sim20.champion_of(17, "WCB") == int(contender20.id), "v2.0 sandbox award")
	var fa20 = sim20.rankings(10)[0]
	var fb20 = sim20.rankings(10)[5]
	var bout20 = sim20.sandbox_book(fa20, fb20, 12, ["GBA"], "", 2)
	assert(not bout20.is_empty() and int(bout20.rounds) == 12, "v2.0 sandbox book any fight")
	assert(int(fa20.booked_bout) == int(bout20.id), "v2.0 sandbox booking sticks")
	sim20.sandbox_injure(fb20, 20)
	assert(int(fb20.injured_weeks) >= 20, "v2.0 sandbox injure")
	sim20.sandbox_heal(fb20)
	assert(int(fb20.injured_weeks) == 0, "v2.0 sandbox heal")
	sim20.sandbox_retire(fb20)
	assert(bool(fb20.retired), "v2.0 sandbox force retire")
	sim20.sandbox_unretire(fb20)
	assert(not bool(fb20.retired), "v2.0 sandbox unretire")
	var age_before = int(fb20.age)
	sim20.sandbox_edit(fb20, "age", 1)
	sim20.sandbox_edit(fb20, "win", 3)
	sim20.sandbox_edit(fb20, "attrs", 5)
	assert(int(fb20.age) == age_before + 1 and int(fb20.wins) >= 3, "v2.0 sandbox edit age/record")
	sim20.sandbox_transfer(fb20, -2)
	assert(bool(fb20.mine), "v2.0 sandbox transfer to stable")
	sim20.sandbox_transfer(fb20, -1)
	assert(sim20.is_free_agent(fb20), "v2.0 sandbox release")
	if not sim20.promoters.is_empty():
		sim20.sandbox_transfer(fb20, int(sim20.promoters[0].id))
		assert(int(fb20.promoter_id) == int(sim20.promoters[0].id), "v2.0 sandbox transfer to promoter")
	sim20.sandbox_life_event(fb20, "legal")
	assert(int(fb20.get("unavailable_weeks", 0)) > 0, "v2.0 sandbox life event")
	sim20.sandbox_drug_fail(contender20)
	assert(int(contender20.banned_weeks) >= 26 and sim20.champion_of(17, "WCB") != int(contender20.id), "v2.0 sandbox drug fail strips")
	var div_before = int(fa20.div)
	sim20.sandbox_move_division(fa20, div_before - 1)
	assert(int(fa20.div) == div_before - 1, "v2.0 sandbox move division")
	# CPU still runs in Sandbox: weeks advance, cards happen
	var cards_before = sim20.cards.size()
	for i in 10: sim20.advance_week()
	assert(sim20.cards.size() > cards_before, "v2.0 CPU cards run in Sandbox")
	# settings persist
	sim20.save_game("user://canvas_v20.json")
	var sim20b = SimScript.new()
	assert(sim20b.load_game("user://canvas_v20.json"), "v2.0 save loads")
	assert(sim20b.is_sandbox() and sim20b.zero_records_start(), "v2.0 sandbox/0-0 persist")

	sim = null
	sim2 = null
	sim3 = null
	simv = null
	simv2 = null
	simn = null
	simn2 = null
	sim4 = null
	sim5 = null
	sim6 = null
	sim7 = null
	sim8 = null
	sim9 = null
	simb = null
	siml = null
	sim10 = null
	sim17 = null
	sim_old = null
	sim_mig = null
	sim70 = null
	sim_mix = null
	sim70b = null
	sim_leg = null
	sim_a = null
	sim_q = null
	sim19 = null
	sim83 = null
	sim24 = null
	sim19b = null
	simx = null
	sim20 = null
	sim20r = null
	sim85 = null
	simgen = null
	sim20b = null
	# --- v2.1 record-based ratings ---
	var sim21 = SimScript.new(4242)
	sim21.generate_world(40, {"roster": "Real", "era": "1970-1979", "start_year": 1974, "records_start": "0-0", "ratings": "BoxRec"})
	var duran21 = {}
	for b in sim21.boxers:
		if String(b.name) == "Roberto Duran": duran21 = b
	assert(not duran21.is_empty(), "v2.1 Duran present")
	assert(sim21.boxer_stars(duran21) <= 1, "v2.1 0-0 Duran is not five stars")
	assert(sim21.boxrec_points(duran21) <= 25.0, "v2.1 0-0 Duran holds no real points")
	assert(sim21.bout_stars(duran21, sim21.boxers[0]) <= 1, "v2.1 0-0 name does not make a star bout")
	# journeyman: busy losing record, unrated, no points, below rated men
	var sim21b = SimScript.new(99)
	sim21b.generate_world(40, {"ratings": "BoxRec"})
	var journey = {}
	var rated_man = {}
	for b in sim21b.boxers:
		if journey.is_empty() and int(b.losses) > int(b.wins) and int(b.wins) + int(b.losses) >= 12: journey = b
		if rated_man.is_empty() and sim21b.boxer_stars(b) >= 3 and int(b.div) == int(journey.get("div", -1)): rated_man = b
	assert(not journey.is_empty(), "v2.1 journeyman exists")
	assert(sim21b.boxer_stars(journey) == 0 and sim21b.boxrec_points(journey) == 0.0, "v2.1 journeyman unrated, no points")
	if not rated_man.is_empty():
		assert(sim21b.rank_of(rated_man) < sim21b.rank_of(journey), "v2.1 rated above unrated")
	# established undefeated vs champion = five-star preview; blowout re-rated down, war up
	var champ21 = {}
	var undef21 = {}
	for b in sim21b.boxers:
		if sim21b.boxer_stars(b) >= 4 and int(b.losses) == 0 and int(b.wins) >= 15 and undef21.is_empty(): undef21 = b
		elif sim21b.boxer_stars(b) >= 4 and champ21.is_empty() and b.id != undef21.get("id", -1): champ21 = b
	assert(not champ21.is_empty() and not undef21.is_empty(), "v2.1 elite pair exists")
	sim21b._award_belt(champ21, "WCB", int(champ21.div))
	assert(sim21b.bout_stars(champ21, undef21) == 5, "v2.1 established undefeated vs champion previews five stars")
	var blow = {"method": "KO", "round": 1, "rounds_total": 12, "kd_a": 0, "kd_b": 1, "scores": []}
	assert(sim21b.bout_stars_final(champ21, undef21, blow) == 4, "v2.1 blowout downgraded after the fight")
	var war21 = {"method": "Split Decision", "round": 12, "rounds_total": 12, "kd_a": 2, "kd_b": 1, "scores": []}
	assert(sim21b.bout_stars_final(champ21, undef21, war21) == 5, "v2.1 war holds five stars")
	# beating a journeyman pays almost nothing in both systems
	var pts_b21 = sim21b.boxrec_points(champ21)
	sim21b._update_boxrec(champ21, journey, int(champ21.id), "KO")
	assert(sim21b.boxrec_points(champ21) - pts_b21 <= 7.0, "v2.1 beating journeyman pays almost nothing")
	sim = null
	sim2 = null
	sim3 = null
	simv = null
	simv2 = null
	simn = null
	simn2 = null
	sim4 = null
	sim5 = null
	sim6 = null
	sim7 = null
	sim8 = null
	sim9 = null
	simb = null
	siml = null
	sim10 = null
	sim17 = null
	sim_old = null
	sim_mig = null
	sim70 = null
	sim_mix = null
	sim70b = null
	sim_leg = null
	sim_a = null
	sim_q = null
	sim19 = null
	sim83 = null
	sim24 = null
	sim19b = null
	simx = null
	sim20 = null
	sim20r = null
	sim85 = null
	simgen = null
	sim20b = null
	sim21 = null
	sim21b = null
	# --- v3.0 Public ---
	var sim30 = SimScript.new(777)
	sim30.generate_world(40, {"women": "Mixed cards", "roster": "Mixed", "era": "2020-2026", "start_year": 2023})
	var women30 = sim30.boxers.filter(func(x): return String(x.get("gender", "M")) == "F")
	assert(women30.size() > 80, "v3 women world populated")
	assert(sim30.rankings(8, "", "F").size() > 5, "v3 women rankings")
	var wchamp31h = sim30.by_id(sim30.champion_of(sim30.champ_key(8, "F"), sim30.bodies()[0]))
	assert(wchamp31h.is_empty() or sim30.total_fights(wchamp31h) >= 10, "v3 women champion has 10+ fights")
	# 10-fight title rule: elite amateur at 2-0 cannot challenge champion
	var champ30: Dictionary = {}
	var prospect30: Dictionary = {}
	for b in sim30.boxers:
		if String(b.get("gender", "M")) == "M" and sim30.is_champion(b) and champ30.is_empty(): champ30 = b
	for b in sim30.rankings(int(champ30.div)):
		if b.id != champ30.id and not sim30.is_champion(b) and sim30.available(b): prospect30 = b; break
	prospect30.wins = 2; prospect30.losses = 0; prospect30.draws = 0
	prospect30.am_wins = 396; prospect30.am_medal = "Gold"; prospect30.pedigree = 99
	prospect30.circuit = 3
	for fx in [prospect30, champ30]:
		fx.booked_bout = -1; fx.injured_weeks = 0; fx.rest_weeks = 0
		fx.banned_weeks = 0; fx["unavailable_weeks"] = 0; fx.brother_id = -1; fx.circuit = 3
	var chk30 = sim30.challenge_check(prospect30, champ30)
	assert(not bool(chk30.ok) and String(chk30.reason).contains("10 pro"), "v3 no title shot under 10 fights")
	# slow weight jumping: cooldown blocks second move
	var mover30: Dictionary = sim30.rankings(10)[15]
	mover30.booked_bout = -1; mover30["div_move_abs"] = -999
	assert(sim30.move_division(mover30, int(mover30.div) + 1, "test"), "v3 first weight move")
	assert(not sim30.move_division(mover30, int(mover30.div) + 1, "test"), "v3 second weight move blocked by cooldown")
	# import real fighter into generated session + library roundtrip
	var sim30b = SimScript.new(778)
	sim30b.generate_world(40, {"women": "Off"})
	var imp = sim30b.import_real_fighter("Roberto Duran", "0-0")
	assert(bool(imp.ok) and int(imp.boxer.wins) == 0, "v3 import Duran 0-0 into generated career")
	sim30b.save_to_library(imp.boxer)
	var imp2 = sim30b.import_from_library(0)
	assert(bool(imp2.ok), "v3 library import")
	# presser / weigh-in / camp / gate / broadcast / gym
	var bout30 = {"a": int(sim30.rankings(17)[0].id), "b": int(sim30.rankings(17)[1].id), "hype": 0}
	var pr30 = sim30.press_conference(bout30)
	assert(int(pr30.hype) > 0, "v3 press conference hype")
	var wi30 = sim30.weigh_in(bout30)
	assert(wi30.has("missed"), "v3 weigh-in runs")
	var camp30 = sim30.set_camp(sim30.rankings(17)[0], "Altitude camp", "Champion level")
	assert(bool(camp30.ok), "v3 camp set")
	assert(sim30.gate_for(sim30.rankings(17)[0], sim30.rankings(17)[1], 20000, 50) > 0, "v3 gate")
	sim30.money = 1000000
	assert(bool(sim30.upgrade_gym("cutman").ok), "v3 gym staff upgrade")
	assert(String(sim30.broadcast_offer().deal) != "", "v3 broadcast deal")
	# history fights data + recreation boxers
	assert(sim30.history_fights().size() >= 16, "v3 history fights")
	var h30: Dictionary = sim30.history_fights()[0]
	var ha30 = sim30.make_history_boxer(h30, "a")
	assert(int(ha30.wins) == int(h30.a_record[0]), "v3 history record that night")
	# exhibition does not change record
	var ex_a: Dictionary = sim30.rankings(12)[5]
	var ex_b: Dictionary = sim30.rankings(12)[15]
	ex_a.rest_weeks = 0; ex_b.rest_weeks = 0; ex_a.injured_weeks = 0; ex_b.injured_weeks = 0
	var ex_w = int(ex_a.wins) + int(ex_b.wins)
	sim30.exhibition_fight(ex_a, ex_b)
	assert(int(ex_a.wins) + int(ex_b.wins) == ex_w, "v3 exhibition no record change")
	# comeback + HOF + olympics functions run
	var retired30: Dictionary = sim30.rankings(12)[10]
	retired30.retired = true
	assert(bool(sim30.comeback_offer(retired30, true).ok), "v3 comeback")
	sim30.year = 2024; sim30.olympics()
	assert(sim30.boxers.any(func(x): return String(x.get("am_medal", "")) != "" and int(x.wins) == 0), "v3 olympics prospects")
	sim_a = null
	sim_q = null
	sim19 = null
	sim83 = null
	sim24 = null
	sim19b = null
	simx = null
	sim20 = null
	sim20r = null
	sim85 = null
	simgen = null
	sim20b = null
	sim21 = null
	sim21b = null
	sim30 = null
	sim30b = null
	# ---- v3.1: rich divisions + clickable record opponents ----
	var sim31 = SimScript.new(3131)
	sim31.generate_world(40, {"start_year": 2026})
	for d in Sim.DIVISIONS.size():
		var men31 = sim31.rankings(d).size()
		assert(men31 >= 100 and men31 <= 200, "v3.1 men per division 100-200 div %d (%d)" % [d, men31])
		var women31 = sim31.rankings(d, "", "F").size()
		assert(women31 >= 40 and women31 <= 110, "v3.1 women per division div %d (%d)" % [d, women31])
	print("v3.1 world boxers=", sim31.boxers.size())
	# Mixed fills to rich target; Real stays all-real and honest
	var sim31m = SimScript.new(3132)
	sim31m.generate_world(40, {"start_year": 2023, "roster": "Mixed", "era": "2020-2026"})
	assert(sim31m.rankings(17).size() >= 100, "v3.1 mixed heavyweight rich (%d)" % sim31m.rankings(17).size())
	var sim31r = SimScript.new(3133)
	sim31r.generate_world(40, {"start_year": 2023, "roster": "Real", "era": "2020-2026"})
	for b in sim31r.boxers:
		assert(bool(b.get("real", false)) or bool(b.get("mine", false)), "v3.1 real mode all real")
	print("v3.1 real 2023 men=", sim31r.boxers.filter(func(x): return String(x.get("gender","M"))=="M").size())
	# clickable opponents: live bout stores opp_id and resolves; seeded
	# real names resolve; invented names do not.
	var cx31: Dictionary = sim31.rankings(10)[30]
	var cy31: Dictionary = sim31.rankings(10)[31]
	cx31.rest_weeks = 0; cy31.rest_weeks = 0; cx31.injured_weeks = 0; cy31.injured_weeks = 0
	sim31._sim_bout(cx31, cy31, 8, true)
	var last_h: Dictionary = cx31.history[-1]
	assert(int(last_h.get("opp_id", -1)) == int(cy31.id), "v3.1 bout stores opp_id")
	assert(int(sim31.resolve_record_opponent(last_h, int(cx31.id)).id) == int(cy31.id), "v3.1 record link by id")
	assert(sim31.resolve_record_opponent({"opp_id": -1, "opp_name": "Invented Nobodyxyz"}, int(cx31.id)).is_empty(), "v3.1 invented seeded name unlinked")
	assert(int(sim31.resolve_record_opponent({"opp_id": -1, "opp_name": String(cy31.name)}, int(cx31.id)).id) == int(cy31.id), "v3.1 record link by name fallback")
	var real_linked = 0
	for b in sim31r.boxers:
		for h in b.history:
			if int(h.get("opp_id", -1)) != -1: real_linked += 1
	assert(real_linked > 100, "v3.1 seeded real opponents linkable (%d)" % real_linked)
	# signing search
	var found31 = sim31.search_signable(String(cy31.name).split(" ")[-1], 10)
	assert(found31.any(func(x): return int(x.id) == int(cy31.id)), "v3.1 signing search finds man")
	assert(sim31.search_signable("", 17).size() > 0, "v3.1 signing division filter")
	# save size + roundtrip at rich scale
	assert(sim31.save_game("user://canvas_v31.json"), "v3.1 save")
	var f31 = FileAccess.open("user://canvas_v31.json", FileAccess.READ)
	var save_bytes = f31.get_length(); f31.close()
	print("v3.1 save bytes=", save_bytes)
	assert(save_bytes < 6000000, "v3.1 save under 6MB (%d)" % save_bytes)
	var sim31l = SimScript.new()
	assert(sim31l.load_game("user://canvas_v31.json"), "v3.1 load")
	assert(sim31l.boxers.size() == sim31.boxers.size(), "v3.1 load keeps rich world")
	# a year of rich weeks: depth actually fights
	var fights_before = 0
	for b in sim31.boxers: fights_before += int(b.wins) + int(b.losses)
	for i in 26: sim31.advance_week()
	var fights_after = 0
	for b in sim31.boxers: fights_after += int(b.wins) + int(b.losses)
	print("v3.1 bouts in 26 weeks=", (fights_after - fights_before) / 2)
	assert(fights_after - fights_before >= 800, "v3.1 depth fights weekly")

	# ---- v3.1h: minor belts auto-vacate at world level ----
	var simh = SimScript.new(777)
	simh.generate_world(40)
	# seeded minor holders are below world level (not champ/top10/World circuit)
	for d in 18:
		for belt in simh.REGIONAL_BELTS:
			var hid = simh.champion_of(d, belt)
			if hid != -1:
				var hb = simh.by_id(hid)
				assert(not simh.is_champion(hb), "v3.1h seeded minor holder not world champ")
				assert(simh.circuit_of(hb) < 3, "v3.1h seeded minor holder below World circuit")
				assert(simh._fresh_rank(hb) > 10, "v3.1h seeded minor holder outside top10 div %d %s rank %d" % [d, belt, simh._fresh_rank(hb)])
	# 1) winning/awarded a world belt vacates Regional+Intercontinental+circuit
	var divh = 10
	var ranked_h = simh.rankings(divh)
	var minor_man: Dictionary = {}
	for cand in ranked_h.slice(12):
		if not simh.is_champion(cand) and simh.circuit_of(cand) < 3 and cand.regional_belts.is_empty():
			minor_man = cand; break
	assert(not minor_man.is_empty(), "v3.1h found minor candidate")
	# give him both minor belts + circuit crown directly
	for belt in simh.REGIONAL_BELTS:
		var prev = simh.by_id(simh.champion_of(divh, belt))
		if not prev.is_empty(): simh._remove_belt(prev, belt, divh)
		simh._award_belt(minor_man, belt, divh)
	var ckey_h = "%d|%s" % [divh, String(minor_man.get("region", ""))]
	simh.regional_champions[ckey_h] = int(minor_man.id)
	assert(minor_man.regional_belts.size() == 2, "v3.1h holds both minor belts")
	var hist_before = minor_man.title_history.size()
	simh._award_belt(minor_man, "WCB", divh) # world belt won
	assert(minor_man.regional_belts.is_empty(), "v3.1h world champ vacated minor belts")
	assert(simh.champion_of(divh, "Regional") != int(minor_man.id), "v3.1h Regional passed on")
	assert(simh.champion_of(divh, "Intercontinental") != int(minor_man.id), "v3.1h Intercontinental passed on")
	assert(int(simh.regional_champions.get(ckey_h, -1)) != int(minor_man.id), "v3.1h circuit crown passed on")
	for belt in simh.REGIONAL_BELTS:
		var nh = simh.by_id(simh.champion_of(divh, belt))
		assert(not nh.is_empty() and simh._minor_eligible(nh), "v3.1h new minor holder eligible")
	assert(minor_man.title_history.size() >= hist_before, "v3.1h title history kept")
	assert(simh.news.any(func(n): return String(n).contains("vacates the") and String(n).contains(String(minor_man.name))), "v3.1h vacate news")
	# 2) entering top 10 vacates via sweep
	var divh2 = 12
	var man2: Dictionary = {}
	for cand in simh.rankings(divh2).slice(15):
		if not simh.is_champion(cand) and simh.circuit_of(cand) < 3:
			man2 = cand; break
	var prev2 = simh.by_id(simh.champion_of(divh2, "Regional"))
	if not prev2.is_empty(): simh._remove_belt(prev2, "Regional", divh2)
	simh._award_belt(man2, "Regional", divh2)
	man2.points = 100000.0 # rockets into top 10
	simh._minor_belt_sweep()
	assert(simh.champion_of(divh2, "Regional") != int(man2.id), "v3.1h top10 entry vacates")
	assert(man2.regional_belts.is_empty(), "v3.1h top10 man minor list empty")
	# 3) graduating to World circuit vacates
	var divh3 = 14
	var man3: Dictionary = {}
	for cand in simh.rankings(divh3).slice(15):
		if not simh.is_champion(cand):
			man3 = cand; break
	man3.circuit = 2; man3.circuit_wins = 99; man3.points = 1.0
	var prev3 = simh.by_id(simh.champion_of(divh3, "Intercontinental"))
	if not prev3.is_empty(): simh._remove_belt(prev3, "Intercontinental", divh3)
	simh._award_belt(man3, "Intercontinental", divh3)
	simh._circuit_progress(man3, true, [])
	assert(simh.circuit_of(man3) == 3, "v3.1h graduated to World")
	assert(simh.champion_of(divh3, "Intercontinental") != int(man3.id), "v3.1h graduation vacates")
	# 4) save repair: corrupt a save state, load strips minor from world champ
	assert(simh.save_game("user://canvas_v31h.json"), "v3.1h save")
	var simh2 = SimScript.new(778)
	assert(simh2.load_game("user://canvas_v31h.json"), "v3.1h load")
	# force gatekeeping state then re-save/load through repair path
	var gate31h = simh2.by_id(simh2.champion_of(10, "WCB"))
	var old_reg = simh2.by_id(simh2.champion_of(10, "Regional"))
	if not old_reg.is_empty(): simh2._remove_belt(old_reg, "Regional", 10)
	simh2.champions[10]["Regional"] = int(gate31h.id)
	if not gate31h.regional_belts.has("Regional"): gate31h.regional_belts.append("Regional")
	assert(simh2.save_game("user://canvas_v31h.json"), "v3.1h corrupt save")
	var simh3 = SimScript.new(779)
	assert(simh3.load_game("user://canvas_v31h.json"), "v3.1h repair load")
	assert(simh3.champion_of(10, "Regional") != int(gate31h.id), "v3.1h load repair strips minor from world champ")
	var repaired_holder = simh3.by_id(simh3.champion_of(10, "Regional"))
	assert(repaired_holder.is_empty() or simh3._minor_eligible(repaired_holder), "v3.1h repaired holder eligible or vacant")
	# 5) a simulated stretch leaves no gatekeepers
	for i in 26: simh.advance_week()
	for d in 18:
		for belt in simh.REGIONAL_BELTS:
			var hid2 = simh.champion_of(d, belt)
			if hid2 != -1:
				var hb2 = simh.by_id(hid2)
				assert(not hb2.retired and not simh.is_champion(hb2) and simh.circuit_of(hb2) < 3 and simh._fresh_rank(hb2) > 10, "v3.1h no gatekeeper after 26 weeks div %d %s" % [d, belt])

	# --- v3.3 calendar dates, round progression, journeyman starts, profile ---
	assert(SimScript.fmt_date(1995, 8) == "19 Feb 1995", "v3.3 date week 8")
	assert(SimScript.fmt_date_iso(1995, 8) == "1995-02-19", "v3.3 iso date")
	assert(SimScript.fmt_month_year(1995, 8) == "February 1995", "v3.3 month year")
	assert(simh.fmt_date_abs(simh.abs_week()) == simh.today_text(), "v3.3 abs date roundtrip")
	assert(simh.news.is_empty() or not String(simh.news[0]).begins_with("Wk "), "v3.3 news dated not weeked")
	var sim33 = SimScript.new(33033)
	sim33.generate_world(40)
	# progression: novice 4, building 6, established 8, contender 10, title 12
	var div33 = sim33.rankings(12)
	var novice: Dictionary = {}
	var journeyman33: Dictionary = {}
	var established: Dictionary = {}
	for cand in div33:
		if novice.is_empty() and sim33.total_fights(cand) >= 15 and not sim33.is_champion(cand): novice = cand
		if journeyman33.is_empty() and cand.id != novice.get("id", -1) and sim33.is_journeyman(cand) and sim33.available(cand): journeyman33 = cand
		if established.is_empty() and cand.id != novice.get("id", -1) and int(cand.wins) >= 18 and int(cand.losses) <= 2 and not sim33.is_champion(cand): established = cand
	assert(not novice.is_empty() and not journeyman33.is_empty() and not established.is_empty(), "v3.3 fixtures found")
	novice.wins = 0; novice.losses = 0; novice.draws = 0; novice.ncs = 0; novice.history = []
	novice.pedigree = 30; novice.am_wins = 10; novice.am_medal = ""; novice.circuit = 0; novice.booked_bout = -1
	novice.injured_weeks = 0; novice.rest_weeks = 0; novice.banned_weeks = 0; novice.unavailable_weeks = 0
	assert(sim33.progression_rounds(novice) == 4, "v3.3 debutant 4 rounds")
	assert(sim33.rounds_for(novice, journeyman33) <= 6, "v3.3 novice bout short")
	novice.wins = 5
	assert(sim33.progression_rounds(novice) == 6, "v3.3 5 fights 6 rounds")
	novice.wins = 9
	assert(sim33.progression_rounds(novice) == 8, "v3.3 9 fights 8 rounds")
	novice.wins = 15
	assert(sim33.progression_rounds(novice) >= 10, "v3.3 15 fights 10+ rounds")
	# elite amateur steps up sooner but not to 12
	novice.wins = 0; novice.pedigree = 95; novice.am_wins = 300; novice.am_medal = "Gold"
	assert(sim33.progression_rounds(novice) == 6, "v3.3 elite amateur debut 6 rounds")
	assert(not sim33.early_career(novice), "v3.3 elite amateur not early-restricted")
	novice.pedigree = 30; novice.am_wins = 10; novice.am_medal = ""
	# early opponent rule: established winner blocked, journeyman allowed
	journeyman33.booked_bout = -1; journeyman33.injured_weeks = 0; journeyman33.rest_weeks = 0
	journeyman33.banned_weeks = 0; journeyman33.unavailable_weeks = 0
	established.booked_bout = -1; established.injured_weeks = 0; established.rest_weeks = 0
	established.banned_weeks = 0; established.unavailable_weeks = 0
	if String(established.get("region", "")) != String(novice.get("region", "")):
		established.region = novice.region
	if String(journeyman33.get("region", "")) != String(novice.get("region", "")):
		journeyman33.region = novice.region
	assert(sim33.early_opponent_ok(novice, journeyman33), "v3.3 journeyman ok early")
	assert(not sim33.early_opponent_ok(novice, established), "v3.3 established blocked early")
	var chk_est = sim33.challenge_check(novice, established)
	assert(not bool(chk_est.ok), "v3.3 challenge established blocked for novice")
	# champion never in a 4-rounder
	var champ33 = sim33.by_id(sim33.champion_of(12, sim33.bodies()[0]))
	assert(sim33.progression_rounds(champ33) == 12, "v3.3 champion 12 rounds")
	assert(sim33.rounds_for(champ33, established, [sim33.bodies()[0]]) == 12, "v3.3 title 12")
	# profile richness
	var prof33 = sim33.profile_of(champ33)
	for k in ["alias", "division", "status", "bouts", "rounds_boxed", "ko_pct", "career", "debut", "sex", "nationality", "stance", "height_cm", "reach_cm", "residence", "birthplace"]:
		assert(prof33.has(k), "v3.3 profile field " + k)
	assert(int(prof33.bouts) == sim33.total_fights(champ33), "v3.3 profile bouts")
	assert(String(prof33.residence) != "" and String(prof33.birthplace) != "", "v3.3 profile places")
	# record rows carry weights/notes; form dots read in order
	var hist_man: Dictionary = {}
	for cand in div33:
		if cand.history.size() >= 8: hist_man = cand; break
	assert(not hist_man.is_empty(), "v3.3 history fixture")
	var hrow: Dictionary = hist_man.history[-1]
	assert(float(hrow.get("weight_kg", 0.0)) > 0.0 and float(hrow.get("opp_weight_kg", 0.0)) > 0.0, "v3.3 record weights")
	assert(sim33.form_before(hist_man, 0).size() == 6, "v3.3 last six form")
	assert(String(hist_man.history[0].get("notes", "")).contains("debut"), "v3.3 debut note")
	sim33 = null
	# v3.4 fight engine: endings by every stat, decision merchants exist.
	var sim34 = SimScript.new(4242)
	var stop34 = 0; var dec34 = 0; var rtd34 = 0; var kd34 = 0
	for i in 300:
		var ea = sim34.make_boxer(10, 0.95, 29); ea.wins = 25; ea.losses = 2; ea.fitness = 90
		var eb = sim34.make_boxer(10, 0.92, 29); eb.wins = 25; eb.losses = 2; eb.fitness = 90
		sim34.boxers.append(ea); sim34.boxers.append(eb); sim34._id_index.clear(); sim34._invalidate_caches()
		var ff = sim34.new_fight(ea, eb, 12, [], {"fast": true, "ref_sensitivity": "Standard"})
		while not ff.done:
			sim34.fight_round(ff, sim34.TACTICS[sim34.rng.randi() % sim34.TACTICS.size()], sim34.TACTICS[sim34.rng.randi() % sim34.TACTICS.size()])
		if String(ff.method) in ["KO", "TKO", "RTD"]: stop34 += 1
		if String(ff.method).ends_with("Decision"): dec34 += 1
		if String(ff.method) == "RTD": rtd34 += 1
		kd34 += int(ff.kd_a) + int(ff.kd_b)
		sim34.boxers.erase(ea); sim34.boxers.erase(eb); sim34._id_index.clear(); sim34._invalidate_caches()
	print("v3.4 elite12 stoppages=", stop34, "/300 decisions=", dec34, " rtd=", rtd34, " kd=", kd34)
	assert(stop34 >= 60 and stop34 <= 180, "v3.4 elite stoppage rate sane (20-60%)")
	assert(dec34 >= 120, "v3.4 elite fights mostly reach cards")
	assert(rtd34 <= 15, "v3.4 RTD rare")
	# decision merchant: low power, elite skill wins on points, rarely stops
	var merch_wins = 0; var merch_stops = 0
	for i in 200:
		var ma2 = sim34.make_boxer(10, 0.9, 28); ma2.wins = 22; ma2.losses = 2; ma2.fitness = 90
		var mb2 = sim34.make_boxer(10, 0.9, 28); mb2.wins = 22; mb2.losses = 2; mb2.fitness = 90
		ma2.attrs.power = 45; ma2.attrs.defence = 92; ma2.attrs.jab = 94; ma2.attrs.footwork = 92; ma2.attrs.ring_iq = 94; ma2.attrs.speed = 90; ma2.attrs.chin = 80; ma2.attrs.guarding = 92; ma2.attrs.cunning = 92; ma2.attrs.aggression = 45
		mb2.attrs.power = 94; mb2.attrs.defence = 62; mb2.attrs.jab = 60; mb2.attrs.footwork = 58; mb2.attrs.ring_iq = 62; mb2.attrs.chin = 78; mb2.attrs.aggression = 85
		assert(sim34.style_of(ma2) == "Slick Boxer", "v3.4 decision merchant style")
		sim34.boxers.append(ma2); sim34.boxers.append(mb2); sim34._id_index.clear(); sim34._invalidate_caches()
		var mf = sim34.new_fight(ma2, mb2, 12, [], {"fast": true, "ref_sensitivity": "Standard"})
		while not mf.done:
			sim34.fight_round(mf, "Outside", "Pressure")
		if int(mf.winner) == int(ma2.id):
			merch_wins += 1
			if String(mf.method) in ["KO", "TKO", "RTD"]: merch_stops += 1
		sim34.boxers.erase(ma2); sim34.boxers.erase(mb2); sim34._id_index.clear(); sim34._invalidate_caches()
	print("v3.4 merchant wins=", merch_wins, "/200 by stoppage=", merch_stops)
	assert(merch_wins >= 110, "v3.4 decision merchant beats slugger on skill")
	assert(merch_stops <= 25, "v3.4 decision merchant wins on points, not power")
	sim34 = null
	# v3.5 MMA crossovers + export/import roundtrip with icon data
	var names35 = {}
	for r35 in SimScript.real_rows(): names35[String(r35.name)] = r35
	for n35 in ["Conor McGregor", "Francis Ngannou", "Kimbo Slice", "Anderson Silva", "Florian Marku", "Mirko Cro Cop", "Dada 5000"]:
		assert(names35.has(n35), "v3.5 MMA row " + n35)
	assert(int(names35["Kimbo Slice"].wins) == 7, "v3.5 Kimbo record")
	var sim35 = SimScript.new(4242)
	sim35.generate_world(40, {"roster": "Generated", "start_year": 2026})
	var img35 = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img35.fill(Color(0.1, 0.6, 0.2))
	var b64_35 = Marshalls.raw_to_base64(img35.save_png_to_buffer())
	sim35.boxers[0].mine = true
	sim35.boxers[0]["icon_data"] = b64_35
	sim35.boxers[0]["icon_url"] = "https://example.com/a.png"
	assert(sim35.save_game("user://test35_suite.json"), "v3.5 save")
	var bundle35 = SimScript.export_bundle(["user://test35_suite.json"], "3.5")
	var parsed35 = SimScript.parse_export_bundle(JSON.stringify(bundle35))
	assert(bool(parsed35.ok), "v3.5 bundle parses")
	assert(bool(SimScript.apply_export_bundle(parsed35.bundle, ["user://test35_suite2.json"]).ok), "v3.5 bundle applies")
	var sim35b = SimScript.new(2)
	assert(sim35b.load_game("user://test35_suite2.json"), "v3.5 imported loads")
	var icon_ok35 = false
	for x35 in sim35b.boxers:
		if String(x35.get("icon_data", "")) == b64_35: icon_ok35 = true
	assert(icon_ok35, "v3.5 icon survived export/import")
	assert(not bool(SimScript.parse_export_bundle("junk").ok), "v3.5 invalid import rejected")
	sim35 = null; sim35b = null
	# v3.6 Real + Journeymen roster and retirement comebacks
	# --- Real + Journeymen world ---
	var sim36 = SimScript.new(11)
	sim36.generate_world(40, {"roster": "Real + Journeymen", "start_year": 2023, "era": "2020-2026"})
	assert(sim36.roster_mode() == "Real + Journeymen", "v3.6 roster setting accepted")
	assert(sim36.is_real_world() and not sim36.is_real_mode(), "v3.6 real-world but not all-real")
	var real_m = 0; var journey_m = 0; var real_f = 0; var journey_f = 0
	for b in sim36.boxers:
		if bool(b.get("real", false)):
			if String(b.get("gender", "M")) == "F": real_f += 1
			else: real_m += 1
		if sim36.is_generated_journeyman(b):
			assert(not bool(b.get("real", false)), "v3.6 journeyman is generated")
			assert(sim36.overall(b) <= 65, "v3.6 journeyman capped overall")
			assert(int(b.potential) <= 62, "v3.6 journeyman capped potential")
			assert(int(b.losses) > int(b.wins), "v3.6 journeyman losing record")
			assert(sim36.is_journeyman(b), "v3.6 journeyman reads as journeyman")
			assert(not sim36.is_champion(b), "v3.6 journeyman never starts champion")
			assert(sim36.tier_of(b) == "Club Journeyman", "v3.6 journeyman distinguished by tier")
			assert(float(b.get("boxrec_points", 0.0)) == 0.0, "v3.6 journeyman unrated")
			if String(b.get("gender", "M")) == "F": journey_f += 1
			else: journey_m += 1
	assert(real_m > 400, "v3.6 all real men present")
	assert(journey_m > 1200, "v3.6 deep journeyman pool men")
	assert(real_f > 100 and journey_f > 600, "v3.6 women real + journeymen")
	for d in 18:
		var jm = 0; var jf = 0
		for b in sim36.boxers:
			if int(b.div) == d and not b.retired and sim36.is_generated_journeyman(b):
				if String(b.get("gender", "M")) == "F": jf += 1
				else: jm += 1
		assert(jm >= 40, "v3.6 journeymen every men's division")
		assert(jf >= 20, "v3.6 journeymen every women's division")
		# champion of each division is a real man, not a journeyman
		for body in sim36.bodies():
			var holder36 = sim36.by_id(sim36.champion_of(d, body))
			assert(holder36.is_empty() or not sim36.is_generated_journeyman(holder36), "v3.6 no journeyman champion")
	# early real prospect36: journeyman yes, champion no (10-fight rule)
	var prospect36: Dictionary = {}
	for b in sim36.rankings(10):
		if bool(b.get("real", false)) and sim36.total_fights(b) < 8 and not sim36.is_elite_amateur(b) and sim36.available(b):
			prospect36 = b; break
	if prospect36.is_empty():
		for b in sim36.boxers:
			if bool(b.get("real", false)) and String(b.get("gender", "M")) == "M" and sim36.total_fights(b) < 8 and not sim36.is_elite_amateur(b):
				prospect36 = b; break
	assert(not prospect36.is_empty(), "v3.6 found early real prospect36")
	prospect36.retired = false; prospect36.injured_weeks = 0; prospect36.rest_weeks = 0; prospect36.banned_weeks = 0; prospect36.booked_bout = -1
	var journey_opp: Dictionary = {}
	for b in sim36.rankings(int(prospect36.div)):
		if sim36.is_generated_journeyman(b) and sim36.available(b):
			journey_opp = b; break
	assert(not journey_opp.is_empty(), "v3.6 journeyman opponent exists")
	var chk_j = sim36.challenge_check(prospect36, journey_opp)
	assert(bool(chk_j.ok), "v3.6 prospect36 can fight journeyman: " + String(chk_j.get("reason", "")))
	var champ36 = sim36.by_id(sim36.champion_of(int(prospect36.div), sim36.bodies()[0]))
	if not champ36.is_empty() and champ36.id != prospect36.id:
		champ36.injured_weeks = 0; champ36.rest_weeks = 0; champ36.booked_bout = -1
		var chk_c = sim36.challenge_check(prospect36, champ36)
		assert(not bool(chk_c.ok), "v3.6 prospect36 cannot title-shot before 10 fights")
	# journeyman cannot challenge champion even with 10+ fights
	journey_opp.booked_bout = -1
	if not champ36.is_empty():
		var chk_jc = sim36.challenge_check(journey_opp, champ36)
		assert(not bool(chk_jc.ok), "v3.6 journeyman blocked from world title")
	# save/load preserves roster + flags
	assert(sim36.save_game("user://test36.json"), "v3.6 save")
	var sim36d6b = SimScript.new(3)
	assert(sim36d6b.load_game("user://test36.json"), "v3.6 load")
	assert(sim36d6b.roster_mode() == "Real + Journeymen", "v3.6 roster survives save")
	var journey_loaded = 0
	for b in sim36d6b.boxers:
		if sim36d6b.is_generated_journeyman(b): journey_loaded += 1
	assert(journey_loaded == journey_m + journey_f, "v3.6 journeyman flags survive save")
	sim36d6b = null
	sim36 = null # free the rich world before the next one (OOM guard)

	# --- Comebacks ---
	var sim36c = SimScript.new(23)
	sim36c.generate_world(40, {"roster": "Real + Journeymen", "start_year": 2023, "era": "2020-2026"})
	# pick a real contender36, retire him properly, age the layoff
	var man: Dictionary = {}
	for b in sim36c.rankings(17):
		if bool(b.get("real", false)) and int(b.age) >= 30 and int(b.age) <= 38 and sim36c.total_fights(b) >= 15:
			man = b; break
	assert(not man.is_empty(), "v3.6 comeback candidate")
	man.mine = true
	var ovr_before = sim36c.overall(man)
	var chin_before = int(man.attrs.chin)
	var speed_before = int(man.attrs.speed)
	var pts_before = float(man.points)
	sim36c._retire_boxer(man, "age")
	assert(man.retired and int(man.retirements) == 1, "v3.6 retirement recorded")
	assert(int(man.hof_eligible_abs) == sim36c.abs_week() + 156, "v3.6 HOF clock set")
	# too soon: refused by eligibility
	var early = sim36c.comeback_offer(man, true)
	assert(not bool(early.ok), "v3.6 comeback blocked inside six months")
	# two years away
	man.retired_abs = sim36c.abs_week() - 104
	man.age += 2
	assert(bool(sim36c.comeback_eligibility(man).ok), "v3.6 eligible after layoff")
	var money_before36 = sim36c.money
	var back = sim36c.comeback_offer(man, true)
	assert(bool(back.ok), "v3.6 comeback accepted (forced)")
	assert(not man.retired and int(man.comebacks) == 1, "v3.6 unretired, comeback counted")
	assert(bool(man.comeback_pending) and int(man.comeback_rust) == 2, "v3.6 pending + rust set")
	assert(sim36c.overall(man) < ovr_before, "v3.6 decline applied")
	assert(int(man.attrs.chin) < chin_before and int(man.attrs.speed) < speed_before, "v3.6 chin/speed decline")
	assert(float(man.points) < pts_before, "v3.6 ranking points cut")
	assert(sim36c.money < money_before36, "v3.6 own comeback costs the gym")
	assert(int(man.hof_eligible_abs) == -1, "v3.6 HOF clock stopped while active")
	# first fight back must be journeyman class
	man.rest_weeks = 0; man.injured_weeks = 0; man.booked_bout = -1
	var contender36: Dictionary = {}
	for b in sim36c.rankings(int(man.div)):
		if b.id != man.id and not sim36c.comeback_opponent_ok(man, b) and sim36c.available(b):
			contender36 = b; break
	if not contender36.is_empty():
		var chk_bad = sim36c.challenge_check(man, contender36)
		assert(not bool(chk_bad.ok), "v3.6 comeback vs contender36 blocked")
	var jopp = sim36c.find_comeback_opponent(man)
	assert(not jopp.is_empty() and sim36c.comeback_opponent_ok(man, jopp), "v3.6 comeback opponent is journeyman class")
	var chk_ok = sim36c.challenge_check(man, jopp)
	assert(bool(chk_ok.ok), "v3.6 comeback vs journeyman allowed: " + String(chk_ok.get("reason", "")))
	# fight it: pending clears, rust decrements
	var bout = sim36c.book_bout(man, jopp, 5, "Comeback Fight", 1.6)
	assert(not bout.is_empty(), "v3.6 comeback bout booked")
	var fight = sim36c.new_fight(man, jopp, 8, [], {"fast": true})
	while not fight.done:
		sim36c.fight_round(fight, "Outside", "Pressure")
	sim36c.apply_result(fight, true)
	assert(not bool(man.comeback_pending), "v3.6 pending cleared after first fight back")
	assert(int(man.comeback_rust) == 1 or man.retired, "v3.6 rust burns off")
	# second retirement final-ish at 34+
	if not man.retired:
		sim36c._retire_boxer(man, "age")
	assert(int(man.retirements) == 2, "v3.6 second retirement recorded")
	man.retired_abs = sim36c.abs_week() - 104
	if int(man.age) >= 34:
		assert(not bool(sim36c.comeback_eligibility(man).ok), "v3.6 second retirement final at 34+")
	# forced injury never returns
	var hurt36: Dictionary = {}
	for b in sim36c.rankings(10):
		if b.id != man.id:
			hurt36 = b; break
	sim36c._retire_boxer(hurt36, "life-changing injury")
	hurt36.retired_abs = sim36c.abs_week() - 260
	assert(not bool(sim36c.comeback_eligibility(hurt36).ok), "v3.6 life-changing injury final")
	# HOF: not before three years, eligible after
	var legend: Dictionary = {}
	for b in sim36c.boxers:
		if bool(b.get("real", false)) and not b.retired and sim36c.legacy_score(b) > 750.0:
			legend = b; break
	if not legend.is_empty():
		sim36c._retire_boxer(legend, "age")
		assert(not sim36c.hof_eligible(legend), "v3.6 HOF not eligible fresh retired")
		legend.retired_abs = sim36c.abs_week() - 160
		legend.hof_eligible_abs = sim36c.abs_week() - 4
		assert(sim36c.hof_eligible(legend), "v3.6 HOF eligible after three years")
		# comeback stops eligibility again
		legend.age = mini(int(legend.age), 44)
		var lb36 = sim36c.comeback_offer(legend, true)
		assert(bool(lb36.ok) and not sim36c.hof_eligible(legend), "v3.6 comeback stops HOF eligibility")
	# comeback offer36 inbox: own retired man
	var own2: Dictionary = {}
	for b in sim36c.rankings(12):
		if not b.retired and int(b.age) <= 36 and b.id != man.id:
			own2 = b; break
	own2.mine = true
	sim36c._retire_boxer(own2, "age")
	own2.retired_abs = sim36c.abs_week() - 80
	sim36c.offers.clear()
	var offer36 = sim36c.generate_comeback_offer(true)
	assert(not offer36.is_empty() and String(offer36.kind) == "Comeback Fight", "v3.6 comeback offer36 generated")
	assert(sim36c.accept_offer(int(offer36.id)), "v3.6 comeback offer36 accepted")
	assert(not own2.retired and int(own2.comebacks) >= 1, "v3.6 offer36 unretired own man")
	assert(int(own2.booked_bout) != -1, "v3.6 comeback bout booked from offer36")
	# spontaneous frequency bounded over a year of monthly checks
	sim36c = null # free before the frequency world
	var sim36d = SimScript.new(31)
	sim36d.generate_world(40, {"roster": "Generated", "start_year": 2026})
	# retire a slice of veterans two years ago
	var retired_n = 0
	for b in sim36d.boxers:
		if retired_n >= 120: break
		if int(b.age) >= 33 and int(b.appeal) > 45 and not b.mine:
			sim36d._retire_boxer(b, "age")
			b.retired_abs = sim36d.abs_week() - 104
			retired_n += 1
	var comebacks_before = 0
	for b in sim36d.boxers: comebacks_before += int(b.get("comebacks", 0))
	for w in 52:
		sim36d.week = w + 1
		sim36d._comeback_month()
	var comebacks_after = 0
	for b in sim36d.boxers: comebacks_after += int(b.get("comebacks", 0))
	print("v3.6 spontaneous comebacks in a year of monthly checks: ", comebacks_after - comebacks_before, " from ", retired_n, " retired veterans")
	assert(comebacks_after - comebacks_before <= 8, "v3.6 spontaneous comebacks are a trickle")
	sim36d = null
	# --- v3.7 fight activity ---
	var sim37 = SimScript.new(7)
	sim37.apply_settings({})
	assert(sim37.fight_activity() == "Normal", "v3.7 old saves default Normal")
	sim37.apply_settings({"fight_activity": "Banana"})
	assert(sim37.fight_activity() == "Normal", "v3.7 invalid activity rejected")
	sim37.generate_world(40, {"roster": "Generated", "start_year": 2026, "fight_activity": "Normal"})
	var champ37: Dictionary = {}
	var prosp37: Dictionary = {}
	for b in sim37.boxers:
		if champ37.is_empty() and sim37.is_champion(b) and int(b.age) >= 26 and int(b.age) <= 32: champ37 = b
		if prosp37.is_empty() and not sim37.is_champion(b) and int(b.age) <= 23 and sim37.total_fights(b) < 10 and not sim37.is_journeyman(b): prosp37 = b
	assert(not champ37.is_empty() and not prosp37.is_empty(), "v3.7 champ + prospect found")
	assert(sim37.target_fights_per_year(champ37) < sim37.target_fights_per_year(prosp37), "v3.7 champions fight less than prospects")
	var rich37 = prosp37.duplicate(true); rich37.earnings = 9000000
	var poor37 = prosp37.duplicate(true); poor37.earnings = 0
	assert(sim37.target_fights_per_year(rich37) < sim37.target_fights_per_year(poor37), "v3.7 money bends layoff choice")
	var rests37 = {}
	for level in SimScript.ACTIVITY_LEVELS:
		sim37.settings["fight_activity"] = level
		rests37[level] = sim37.activity_rest_weeks(prosp37, 8)
	assert(int(rests37["Rare"]) > int(rests37["Normal"]) and int(rests37["Normal"]) > int(rests37["Very Busy"]), "v3.7 rest scales: %s" % str(rests37))
	prosp37.injured_weeks = 6; prosp37.banned_weeks = 20; prosp37.unavailable_weeks = 4
	sim37.settings["fight_activity"] = "Very Busy"
	sim37.activity_rest_weeks(prosp37, 8)
	assert(int(prosp37.injured_weeks) == 6 and int(prosp37.banned_weeks) == 20 and int(prosp37.unavailable_weeks) == 4, "v3.7 injury/ban never scaled")
	prosp37.mine = false; prosp37.retired = false; prosp37.last_fight_abs = sim37.abs_week() - 200
	assert(sim37.activity_wants_fight(prosp37), "v3.7 overdue wants fight")
	sim37.settings["fight_activity"] = "Busy"
	assert(sim37.save_game("user://test37.json"), "v3.7 save")
	var sim37b = SimScript.new(3)
	assert(sim37b.load_game("user://test37.json") and sim37b.fight_activity() == "Busy", "v3.7 activity survives save")
	sim37b = null
	sim37 = null
	print("V3.7 TESTS PASSED")
	print("V3.6 TESTS PASSED")
	print("V3.5 TESTS PASSED")
	print("V3.4 TESTS PASSED")
	print("V3.3 TESTS PASSED")
	print("V3.1H TESTS PASSED")
	print("V3.1 TESTS PASSED")
	print("V3.0 PUBLIC TESTS PASSED")
	print("V2.1 TESTS PASSED")
	print("V2.0 TESTS PASSED")
	print("CROSS-DIVISION RETIREMENT TESTS PASSED")
	print("V1.9 TESTS PASSED")
	print("ALL TESTS PASSED")
	quit()
