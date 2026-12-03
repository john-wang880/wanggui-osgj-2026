extends "res://tests/ferry_mooring_route.gd"

func launch(id:String)->void:
	chapter_file=dest.path_join(id+"-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("接一家人回西渡");board()
	tap(KEY_T);check(g.screen=="ferry_seats","wait until the passengers sit safely")
	swap_seats(1,3);click_serving(g.ferry_seats.HELM.get_center())
	check(g.screen=="ferry_helm" and g.world.get("boarding",false),"take the sweep at the real mill ferry")

func advance_for(seconds:float)->void:
	for i in ceili(seconds*40):g._process(.025)

func steer_to(at:Vector2)->void:
	var h=g.helm
	var p:Vector2=h.frame()*at
	check(Rect2(0,0,960,451).has_point(p),"visible water target "+str(at))
	click_serving(p)
	for i in 850:
		g._process(.025)
		if not h.target.is_finite():break
	check(h.pos.distance_to(at)<24,"reach "+str(at)+" from the helm, now at "+str(h.pos)+" "+h.words)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	launch("homebend");var h=g.helm
	tap(KEY_E);check(not g.notes.has("ferry_helm") and not g.world.get("rescued",false),"cannot take the line from the far side of the river")
	key(KEY_RIGHT,true);key(KEY_DOWN,true);advance_for(.78);key(KEY_DOWN,false);key(KEY_RIGHT,false)
	check(h.pos.distance_to(h.START)>4 and h.heading>0 and h.speed>0,"heavy hull accelerates from rest and answers the oar")
	var before:Vector2=h.pos
	advance_for(.22);check(h.pos.x>before.x,"the ferry coasts when the player lifts the sweep")
	steer_to(Vector2(222,268));steer_to(Vector2(316,292))
	var saved:Vector2=h.pos
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);advance_for(.9)
	check(h.stopped and h.pos==saved,"focus loss rests the loaded boat without drift")
	click_serving(h.SAVE.get_center());check(g.screen=="title","save the chapter from the water")
	g.hush();g.writer.poll(true);await create_timer(.35).timeout;cleanup();spawn()
	pick("水街片段");pick("接一家人回西渡");h=g.helm
	check(g.screen=="ferry_helm" and h.pos.distance_to(saved)<.2 and not g.world.get("rescued",false),"resume with family at the same bend before the river crossing completes")
	steer_to(Vector2(447,287));await capture("一家人从苇尖绕过去")
	steer_to(Vector2(520,202));steer_to(Vector2(665,177))
	await capture("绕过两座旧桥脚")
	steer_to(Vector2(799,165));steer_to(h.QUAY);tap(KEY_R);advance_for(2)
	check(h.near_quay() and absf(h.speed)<17,"the hull slows at the lamp on the west landing")
	await capture("收桨到西渡红灯下")
	click_serving(h.HAND.get_center())
	check(g.screen=="ferry_mooring" and g.mooring.homecoming and g.notes.has("ferry_helm") and not g.world.has("ferry_at_helm"),"the physical crossing reaches the real bowline")
	handle_key_aim();strokes();g._process(4);finish_talk()
	check(g.world.get("rescued",false) and g.world.get("moored_family",false) and g.room=="street","land the family after steering and working the line")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup()
	launch("reedbank");h=g.helm
	key(KEY_RIGHT,true);advance_for(6);key(KEY_RIGHT,false)
	check(h.skimmed and h.pos.x<340 and h.fits(h.pos,h.heading),"the actual reed tongue holds back a loaded hull")
	key(KEY_LEFT,true);advance_for(.9);key(KEY_LEFT,false)
	check(h.speed<0,"back water to clear the bank")
	tap(KEY_ESCAPE);tap(KEY_G);g._process(4);finish_talk()
	check(g.room=="street" and g.world.get("rescued",false) and not g.notes.has("ferry_helm"),"Shen can take over without counting it as the player's crossing")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("FERRY_HELM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
