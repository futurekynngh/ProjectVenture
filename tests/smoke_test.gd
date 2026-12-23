extends Node
## Automated smoke test: exercises modes, fashion purchase, business
## lifecycle, customer day simulation, save/load. Run headless:
## godot --headless res://tests/SmokeTest.tscn

var failures := 0

func check(cond: bool, label: String) -> void:
	if cond:
		print("PASS: ", label)
	else:
		failures += 1
		printerr("FAIL: ", label)

func _ready() -> void:
	var main: Node = load("res://Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame

	main._start_mode("entrepreneur")
	check(float(main.state["cash"]) == 5000.0, "entrepreneur starts GHc 5,000")
	check(main.npcs.size() == 18, "18 pedestrians spawned")
	check(main.cars.size() == 8, "8 traffic cars spawned")
	check(main.zones.size() >= 8, "interaction zones registered")

	# Fashion: cycle top buys Kente shirt (320) and wears it
	main._cycle("top", main.TOPS)
	check(int(main.state["top"]) == 1, "try-on changes worn top")
	check(absf(float(main.state["cash"]) - 4680.0) < 0.01, "purchase deducts price")

	# Business lifecycle
	main.name_edit.text = "Test Ventures Ltd"
	main._start_business()
	check(String(main.state["business"]["name"]) == "Test Ventures Ltd", "business created with name")
	check(int(main.state["business"]["inventory"]) == 20, "starter inventory granted")
	main._buy_stock(20)
	check(int(main.state["business"]["inventory"]) == 40, "supplier stock purchase")
	main._switch_supplier()
	check(float(main.state["business"]["unit_cost"]) != 35.0, "supplier switch changes unit cost")
	main._change_price(5)
	check(float(main.state["business"]["price"]) == 85.0, "price setting")
	main._advertise()
	main._hire()
	check(int(main.state["business"]["employees"]) == 1, "hiring")
	main._upgrade_quality()
	var cash_before := float(main.state["cash"])
	main.end_day()
	check(int(main.state["day"]) == 2, "day advances")
	check(int(main.state["business"]["units_sold"]) > 0, "customers bought units")
	check(float(main.state["cash"]) != cash_before, "daily accounts moved cash")

	# Owner + creative modes
	main._start_mode("owner")
	check(String(main.state["business"]["name"]) == "Osu Style Hub", "owner mode inherits business")
	main._start_mode("creative")
	check(float(main.state["cash"]) == 100000.0, "creative mode capital")

	# Save / load round-trip
	main._start_mode("entrepreneur")
	main.state["cash"] = 7777.0
	main.save_game()
	main.state["cash"] = 1.0
	check(main.load_game(), "save file loads")
	check(absf(float(main.state["cash"]) - 7777.0) < 0.01, "cash restored from save")

	print("SMOKE TEST DONE failures=", failures)
	get_tree().quit(1 if failures > 0 else 0)
