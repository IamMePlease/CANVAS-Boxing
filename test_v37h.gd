extends SceneTree
const SimScript := preload("res://sim.gd")
func _init() -> void:
	var sim = SimScript.new(7)
	var found := {}
	for r in SimScript.real_rows():
		if String(r.name) in ["Jhon Orobio", "Conor Benn"]:
			found[String(r.name)] = r
	assert(found.size() == 2, "v3.7h both fighters in database")
	var oro: Dictionary = found["Jhon Orobio"]
	assert(int(oro.div) == 9 and int(oro.birth) == 2003 and int(oro.wins) == 20 and int(oro.losses) == 0 and int(oro.kos) == 18, "v3.7h Orobio record")
	var benn: Dictionary = found["Conor Benn"]
	assert(int(benn.div) == 10 and int(benn.birth) == 1996 and int(benn.wins) == 25 and int(benn.losses) == 2 and int(benn.kos) == 14, "v3.7h Benn record")
	var ob = sim.make_real_boxer(oro, 2026)
	var bb = sim.make_real_boxer(benn, 2026)
	assert(String(ob.name) == "Jhon Orobio" and String(bb.name) == "Conor Benn", "v3.7h boxers build")
	print("V3.7H TESTS PASSED rows=", SimScript.real_rows().size())
	quit()
