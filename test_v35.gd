extends SceneTree
## v3.5: MMA crossover rows, icon data, export/import roundtrip.
func _init() -> void:
	var SimScript = load("res://sim.gd")
	var rows = SimScript.real_rows()
	var by_name = {}
	for r in rows: by_name[String(r.name)] = r
	for n in ["Conor McGregor", "Nate Diaz", "Jorge Masvidal", "Tyron Woodley", "Ben Askren",
			"Francis Ngannou", "Vitor Belfort", "Tito Ortiz", "Anthony Pettis", "Jose Aldo",
			"Junior dos Santos", "Fabricio Werdum", "Mirko Cro Cop", "Nick Diaz", "Jeremy Stephens",
			"Eddie Alvarez", "Chad Mendes", "Frank Mir", "Tim Sylvia", "Kimbo Slice", "Dada 5000",
			"Anderson Silva", "Florian Marku", "Darren Till", "Mike Perry"]:
		assert(by_name.has(n), "MMA row present: " + n)
	assert(int(by_name["Conor McGregor"].wins) == 0 and int(by_name["Conor McGregor"].losses) == 1, "McGregor 0-1")
	assert(int(by_name["Francis Ngannou"].losses) == 2, "Ngannou 0-2")
	assert(int(by_name["Kimbo Slice"].wins) == 7 and int(by_name["Kimbo Slice"].kos) == 6, "Kimbo 7-0 6KO")
	assert(int(by_name["Jose Aldo"].draws) == 1, "Aldo draw kept")
	assert(int(by_name["Anderson Silva"].wins) == 4, "Silva 4-2")
	# world with icon-bearing custom boxer + library entry, save, export, wipe, import
	var sim = SimScript.new(777)
	sim.generate_world(40, {"roster": "Generated", "start_year": 2026})
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.8, 0.1, 0.1))
	var b64 = Marshalls.raw_to_base64(img.save_png_to_buffer())
	var mine = sim.boxers[0]
	mine.mine = true
	mine["icon_url"] = "https://example.com/face.png"
	mine["icon_data"] = b64
	sim.save_to_library(mine)
	var slot = "user://test35_slot1.json"
	assert(sim.save_game(slot), "save with icon")
	var bundle = SimScript.export_bundle([slot], "3.5")
	assert(bundle.slots.size() == 1, "bundle has slot")
	var text = JSON.stringify(bundle)
	var parsed = SimScript.parse_export_bundle(text)
	assert(bool(parsed.ok), "bundle parses: " + String(parsed.get("reason", "")))
	var slot2 = "user://test35_slot2.json"
	var applied = SimScript.apply_export_bundle(parsed.bundle, [slot2])
	assert(bool(applied.ok), "bundle applies")
	var sim2 = SimScript.new(1)
	assert(sim2.load_game(slot2), "imported save loads")
	var found = {}
	for x in sim2.boxers:
		if String(x.name) == String(mine.name): found = x
	assert(not found.is_empty(), "custom boxer survived roundtrip")
	assert(String(found.get("icon_data", "")) == b64, "icon image data survived export/import")
	assert(String(found.get("icon_url", "")) == "https://example.com/face.png", "icon url survived")
	assert(sim2.fighter_library.size() >= 1, "library travelled")
	assert(String(sim2.fighter_library[0].boxer.get("icon_data", "")) == b64, "library icon travelled")
	# invalid imports rejected
	assert(not bool(SimScript.parse_export_bundle("not json").ok), "garbage rejected")
	assert(not bool(SimScript.parse_export_bundle(JSON.stringify({"format": "other", "slots": []})).ok), "foreign format rejected")
	var bad = bundle.duplicate(true)
	bad.slots[0].save_b64 = Marshalls.raw_to_base64("hello".to_utf8_buffer())
	assert(not bool(SimScript.parse_export_bundle(JSON.stringify(bad)).ok), "corrupt slot rejected")
	print("V3.5 TESTS PASSED rows=", rows.size())
	quit()
