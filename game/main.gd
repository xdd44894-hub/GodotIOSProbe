extends Control
var frames: Array[Texture2D] = []
var card := Button.new()
var stats := Label.new()
var host := LineEdit.new()
var result := Label.new()
var panel := HBoxContainer.new()
var tcp := StreamPeerTCP.new()
var deadline := 0
var taps := 0
var elapsed := 0.0
var count := 0

func _ready():
	for i in 24:
		frames.append(load("res://orbit%02d.png"%i))
	add_child(panel)
	panel.add_theme_constant_override("separation",28)
	panel.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(card)
	card.custom_minimum_size = Vector2(202,244)
	card.size_flags_vertical = SIZE_SHRINK_CENTER
	card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	card.text = "TAP TO FLIP"
	card.pressed.connect(flip)
	var col := VBoxContainer.new()
	panel.add_child(col)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.custom_minimum_size.x = 300
	col.add_theme_constant_override("separation",10)
	var title := Label.new()
	title.text = "ORBIT   /   01"
	title.add_theme_font_size_override("font_size",29)
	title.modulate = Color("58eacb")
	col.add_child(title)
	col.add_child(stats)
	host.placeholder_text = "LAN IPv4"
	host.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	host.custom_minimum_size.y = 44
	col.add_child(host)
	var test := Button.new()
	test.text = "CONNECT    /    TCP 8765"
	test.custom_minimum_size.y = 44
	test.pressed.connect(connect_lan)
	col.add_child(test)
	col.add_child(result)
	result.text = "Idle"
	resized.connect(layout)
	layout()

func layout():
	var area := Rect2(Vector2.ZERO,size)
	if OS.get_name() == "iOS":
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area():
			area = area.intersection(get_viewport().get_screen_transform().affine_inverse() * safe)
	panel.position = area.position
	panel.size = area.size

func flip():
	taps += 1
	card.text = "SIDE %s    /    %d"%["B" if taps%2 else "A",taps]
	card.modulate = Color("ffcc99") if taps%2 else Color.WHITE

func connect_lan():
	tcp.disconnect_from_host()
	deadline = 0
	host.release_focus()
	var ip := host.text.strip_edges()
	if not ip.is_valid_ip_address() or ":" in ip:
		result.text = "Enter an IPv4 address"
		return
	var err := tcp.connect_to_host(ip,8765)
	result.text = "Connecting..." if err == OK else error_string(err)
	if err == OK:
		deadline = Time.get_ticks_msec()+5000

func _process(delta):
	var now := Time.get_ticks_msec()
	card.icon = frames[int(now*0.012)%24]
	elapsed += delta
	count += 1
	if elapsed >= 0.4:
		stats.text = "%.1f FPS     %.2f ms/frame"%[count/elapsed,1000*elapsed/count]
		elapsed = 0
		count = 0
	if deadline:
		tcp.poll()
		var status := tcp.get_status()
		if status == StreamPeerTCP.STATUS_CONNECTING and now < deadline:
			return
		result.text = "TCP connected" if status == StreamPeerTCP.STATUS_CONNECTED else ("Timeout" if now >= deadline else "Connection failed")
		tcp.disconnect_from_host()
		deadline = 0
