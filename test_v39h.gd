extends SceneTree
const SimScript := preload("res://sim.gd")

func _offer(sim, mine: Dictionary, opp: Dictionary, weeks: int = 6) -> Dictionary:
	var offer = {"id": sim.next_bout_id, "promoter_id": -1, "mine_id": int(mine.id),
		"opp_id": int(opp.id), "purse": 100000, "weeks": weeks,
		"expires_abs": sim.abs_week() + 4, "superfight": false, "kind": "Step-Up Test",
		"rounds": 8, "venue": "Test Arena", "venue_flag": "", "stars": 3,
		"stakes": [], "from_name": "Test Camp", "negotiations": 0,
		"short_notice": false, "note": "Regression offer."}
	sim.next_bout_id += 1
	sim.offers.append(offer)
	return offer

func _init() -> void:
	var sim = SimScript.new(3902)
	sim.generate_world(40, {"roster": "Generated", "start_year": 2026})
	var ranked = sim.rankings(10)
	assert(ranked.size() >= 32, "enough ranked men")
	# Directional matchmaking: #15 can call out #30, but #30 cannot
	# challenge #15 under the step-up ladder. Offer generation allows
	# either direction, so accepting must book it either way round.
	var mine = ranked[29]
	var opp = ranked[14]
	for x in [mine, opp]:
		x.mine = x == mine
		x.booked_bout = -1; x.booked_opp = -1; x.rest_weeks = 0
		x.injured_weeks = 0; x.banned_weeks = 0; x.unavailable_weeks = 0
		x.wins = 15; x.losses = 2; x.draws = 0
	print("ranks mine=", sim.rank_of(mine), " opp=", sim.rank_of(opp),
		" mine->opp=", sim.challenge_check(mine, opp),
		" opp->mine=", sim.challenge_check(opp, mine))
	assert(not bool(sim.challenge_check(mine, opp).ok), "step-up direction blocked")
	assert(bool(sim.challenge_check(opp, mine).ok), "call-out direction allowed")
	var offer = _offer(sim, mine, opp)
	assert(sim.accept_offer(int(offer.id)), "directional offer accepted")
	assert(int(mine.booked_bout) != -1, "directional offer booked")
	assert(sim.offers.is_empty(), "accepted offer cleared")
	assert(String(sim.get("last_offer_msg")) != "", "accept feedback recorded")

	# A man resting now can still accept a bout dated after his rest.
	sim.cancel_booking(sim.booked_bout_of(mine), "")
	mine.rest_weeks = 3
	opp.rest_weeks = 2
	var future_offer = _offer(sim, mine, opp, 6)
	assert(sim.accept_offer(int(future_offer.id)), "future offer accepted during rest")
	assert(int(mine.booked_bout) != -1, "future offer booked")
	sim.cancel_booking(sim.booked_bout_of(mine), "")

	# A bout dated before recovery still collapses, with a visible reason
	# and the offer kept so the player can see what happened.
	mine.injured_weeks = 8
	var bad_offer = _offer(sim, mine, opp, 2)
	assert(not sim.accept_offer(int(bad_offer.id)), "injured short-date offer refused")
	assert(sim.offers.size() == 1, "refused offer kept")
	assert(String(sim.get("last_offer_msg")).contains("collapsed"), "refusal feedback recorded")
	print("V3.9H TESTS PASSED")
	quit()
