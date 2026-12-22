extends SceneTree
const SimScript := preload("res://sim.gd")
func _init() -> void:
	var sim = SimScript.new(4101)
	sim.generate_world(20, {"roster": "Generated", "start_year": 2026})
	# A welterweight frame cannot climb to heavyweight, however long the
	# bulk lasts. Two divisions up is the normal career ceiling.
	var welter = sim.rankings(10)[30]
	welter.mine = false; welter.booked_bout = -1; welter.natural_div = 10; welter.div = 10
	welter.weight_kg = 66.0; welter.diet = "Bulk Up"; welter.div_move_abs = -999
	for i in 520:
		sim.week += 1
		if sim.week > 52: sim.week = 1; sim.year += 1
		sim._apply_diet(welter, 2.0)
	print("welter after 10y bulk: div=", welter.div, " ", SimScript.DIVISIONS[int(welter.div)], " kg=", welter.weight_kg)
	assert(int(welter.div) <= 12, "welterweight frame capped two divisions up")
	assert(float(welter.weight_kg) < 80.0, "welterweight frame weight capped")

	# Manual moves obey the same frame. Sandbox decree is the exception.
	var man = sim.rankings(10)[40]
	man.booked_bout = -1; man.div = 12; man.natural_div = 10; man.div_move_abs = -999
	assert(not sim.move_division(man, 13, "your call"), "frame cap blocks third division up")
	assert(int(man.div) == 12, "blocked move leaves division unchanged")
	man.div = 9; man.div_move_abs = -999
	assert(not sim.move_division(man, 8, "your call"), "frame cap blocks second division down")
	assert(sim.sandbox_move_division(man, 8), "sandbox can override frame")
	man.div_move_abs = -999
	assert(sim.move_division(man, 9, "your call"), "return toward natural division allowed")

	# Existing absurd generated heavyweight with a welterweight frame is
	# repaired on load. Real fighters are left alone.
	var absurd = sim.rankings(17)[40]
	absurd.real = false; absurd.mine = false; absurd.booked_bout = -1
	absurd.height_cm = 177.0; absurd.div = 17; absurd.weight_kg = 112.0
	absurd.belts = []; absurd.regional_belts = []
	assert(sim.save_game("user://canvas_v41_test.json"), "save v4.1 test")
	var sim2 = SimScript.new(4102)
	assert(sim2.load_game("user://canvas_v41_test.json"), "load v4.1 test")
	var repaired = sim2.by_id(int(absurd.id))
	print("repaired absurd: div=", repaired.div, " ", SimScript.DIVISIONS[int(repaired.div)], " natural=", repaired.natural_div)
	assert(int(repaired.div) <= 12, "absurd existing weight repaired")
	print("V4.1 TESTS PASSED")
	quit()
