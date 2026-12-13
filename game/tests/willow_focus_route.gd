extends "res://tests/flower_focus_route.gd"

func look_at(id:String)->void:
	await super.look_at(id)
	if not graphics or id!="swatch_table":return
	var leaf:Texture2D=g.renderer.Hud.WILLOW
	var ink:=leaf.get_image()
	var mid:=Rect2i(62,43,84,40)
	check(ink.get_region(mid).get_used_rect().size==Vector2i.ZERO,"nothing covers the painted centre")
	for x in [0,144]:
		check(ink.get_region(Rect2i(x,0,64,128)).get_used_rect().has_area(),"visible leaf on both sides")
