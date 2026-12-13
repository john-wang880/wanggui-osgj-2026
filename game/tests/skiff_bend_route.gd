extends "res://tests/river_skiff_route.gd"

func steer(at:Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	e.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(e,true)

func warn(site:int) -> void:
	var map=g.skiff.atlas
	tap(KEY_TAB)
	click_book(map.tag(g.skiff,site).get_center())
	check(map.shoal.is_finite() and map.focus==site,"gravel blocks a straight course to "+str(site))

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("turn-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("循纸屑到旧纸坊")
	var b=g.skiff
	var map=b.atlas
	var turn=map.bend
	var start:Vector2=b.pos
	g.world["skiff_sail"]=true
	tap(KEY_F)
	tap(KEY_TAB)
	click_book(map.tag(b,3).get_center())
	check(b.sail.raised and b.anchored and not map.showing and b.words.contains("收帆"),"the sail must be stowed before rowing a turn")
	tap(KEY_F)
	g.world.erase("skiff_sail")
	warn(3)
	await capture("blocked")
	mouse(map.shoal,true)
	steer(Vector2(390,232))
	mouse(Vector2(390,232),false)
	glide(1.)
	check(not turn.clear_path and b.pos==start and b.anchored and b.course.marks.is_empty(),"the boat waits when a turn lies on gravel")
	var below:=Vector2(488,317)
	mouse(turn.point,true)
	steer(below)
	check(turn.clear_path and b.pos==start and not b.aim.is_finite(),"clear course is only a preview")
	await capture("below")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(below,false)
	check(not map.showing and not turn.dragging and b.anchored and b.pos==start,"no launch after losing focus")
	warn(3)
	mouse(map.shoal,true)
	mouse(below,false)
	check(not map.showing and b.aim==below and b.course.marks.size()==2,"one sparse stroke sets two waypoints")
	glide(3.)
	check(b.pos.distance_to(start)>90 and not b.anchored,"real oars carry us down the first leg")
	await capture("sailing")
	glide(14.)
	check(b.nearby()==3 and b.anchored and b.course.marks.is_empty() and g.screen=="river_skiff","arrival is not an automatic landing")
	await capture("ladder")
	warn(map.PASS)
	var above:=Vector2(263,153)
	var offset:Vector2=(above-map.shoal)/24.
	for i in absi(roundi(offset.x)):tap(KEY_LEFT if offset.x<0 else KEY_RIGHT)
	for i in absi(roundi(offset.y)):tap(KEY_UP if offset.y<0 else KEY_DOWN)
	check(turn.clear_path and b.anchored and b.nearby()==3,"keyboard can preview the other side")
	await capture("above")
	tap(KEY_E)
	glide(17.)
	check(b.at_gate() and b.inside_reach,"travel back around the other side without changing stretches")
	await capture("mouth")
	tap(KEY_E)
	check(not b.inside_reach and not map.showing and not turn.point.is_finite(),"cross only on request")
	g.hush()
	g.writer.poll(true)
	cleanup()
	await create_timer(.5).timeout
	print("SKIFF_BEND ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
