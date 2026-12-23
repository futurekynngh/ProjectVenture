extends Node
func _ready() -> void:
	var main: Node = load("res://Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_mode("entrepreneur")
	main.player.position = Vector3(0, 1, 20)
	main.cam_yaw = 0.0
	for i in range(30):
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://docs/screenshot_city.png")
	print("CAPTURED ", img.get_size())
	get_tree().quit()
