extends "res://tests/ferry_home_route.gd"

const Marker := preload("res://talk_marker.gd")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	land_at_quay();tap(KEY_Y);tap(KEY_1);arrive();finish_talk();glide(.2)
	key(KEY_W,true)
	for i in 44:
		g._physics_process(.016);g._process(.016)
	key(KEY_W,false);glide(.3)
	glide(6.)
	for i in g.hotspots.size():
		if g.closest().get("id","")=="father":break
		tap(KEY_F)
	check(g.closest().get("id","")=="father","a nearby companion can be selected again")
	var father:Dictionary=g.local_spots.father
	var foot:Vector2=(father.p-g.cam)*g.zoom_factor
	var pin:=foot-Vector2(0,111)
	var faces:=Marker.faces(g)
	var dot:=Marker.dot(g,pin,faces)
	check(not Marker.free_box(Rect2(pin-Marker.DOT*.5,Marker.DOT),g,faces),"the old marker covered a face")
	check(dot.is_finite() and dot!=pin and Marker.free_box(Rect2(dot-Marker.DOT*.5,Marker.DOT),g,faces),"a clear shoulder is available")
	await capture("beside")
	g.scene_walk.hover(g,foot-Vector2(0,38))
	var label:=Marker.label(g,foot-Vector2(0,88),115.)
	check(Marker.free_box(Rect2(label,Vector2(115,30)),g,Marker.faces(g)),"keep a long name off the other walker")
	await capture("name")
	check(Marker.dot(g,Vector2(99,190),[])==Vector2(99,190),"ordinary markers stay put")
	check(not Marker.dot(g,pin,[Marker.SAFE]).is_finite(),"leave the single HUD action when there is no room")
	click_book(foot-Vector2(0,38));arrive()
	check(g.screen=="interact" and g.source=="father","the same figure is selectable")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("FERRY_MARKER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
