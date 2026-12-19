extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.frames.size() == 24 and not scene.frames.has(null))
	scene.card.pressed.emit()
	assert(scene.taps == 1)
	scene.host.text = "invalid"
	scene.connect_lan()
	assert(scene.deadline == 0)
	var server = TCPServer.new()
	assert(server.listen(8765,"127.0.0.1") == OK)
	scene.host.text = "127.0.0.1"
	scene.connect_lan()
	await create_timer(0.7).timeout
	assert(scene.result.text == "TCP connected")
	assert(scene.stats.text.contains("FPS"))
	print("PASS: 24 textures, button, invalid address, TCP loopback, frame stats")
	quit()
