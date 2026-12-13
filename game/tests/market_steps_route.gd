extends "res://tests/lamplight_route.gd"

func see(label:String)->void:
	g._process(.5);g.cam=g.camera_target();g.scene_view.sync()
	await capture(label)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("risers-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w")
	walk(Vector2(308,423));await see("front")
	for id in ["up_front","up_back"]:
		var foot:Vector2=g.local_spots[id].p
		for offset in [Vector2(-30,-65),Vector2(-16,-31),Vector2.ZERO]:
			check(g.scene_walk.target_at(g,foot+offset)==id,"touch the upper, middle or bottom tread")
		var label:Vector2=g.scene_walk.Waypost.face(g.room,id).get_center()
		check(g.scene_walk.target_at(g,label)==id,"the sign also points upstairs")
	click_book((g.Loft.FRONT_STAIR-Vector2(24,53)-g.cam)*g.zoom_factor)
	check(g.scene_walk.spot_id=="up_front","a real click on a tread starts the walk")
	tap(KEY_S)
	approach("up_front");await see("foot")
	tap(KEY_E);check(g.room=="loft","take the market stair")
	use("loft_window");await see("below")
	tap(KEY_D);await see("south");tap(KEY_ESCAPE)
	use("down_back")
	walk(Vector2(239,721));await see("back")
	approach("up_back");tap(KEY_E);check(g.room=="loft","take the southern stairs")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("MARKET_STEPS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
