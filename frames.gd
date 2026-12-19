extends SceneTree
func _init():
	for i in 24:
		var img = Image.create(160,160,false,Image.FORMAT_RGBA8)
		for y in 160:
			for x in 160:
				var p = Vector2(x-80,y-80)
				var r = p.length()
				var d = p.distance_to(Vector2.RIGHT.rotated(i*TAU/24)*59)
				if r < 36:
					img.set_pixel(x,y,Color("58eacb").lerp(Color("3062cd"),(x+y-88)/144.0))
				elif d < 8:
					img.set_pixel(x,y,Color("ffbf66"))
				elif abs(r-59)<1.2:
					img.set_pixel(x,y,Color("77adbe"))
		img.save_png("res://orbit%02d.png"%i)
	quit()
