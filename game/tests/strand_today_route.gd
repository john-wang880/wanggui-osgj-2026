extends "res://tests/piling_thread_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("today-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");use("witness_post")
	tap(KEY_E);rub(0,290,655);rub(1,655,290);tap(KEY_E)
	var t=g.piling.thread
	mouse(t.TIP,true);mouse(t.TIP+Vector2(119,1),false)
	tap(KEY_O);reach("boatwoman")
	tap(KEY_E);tap(KEY_E)
	check(g.screen=="talk" and g.notes.has("piling_twist") and not g.notes.has("mooring"),"knowing whose boat does not give a time")
	tap(KEY_F)
	check(g.lines.size()==2 and g.landing.phrase(g)=="","let Shen finish the first line")
	tap(KEY_E)
	var v=g.renderer
	var card:Rect2=v.speech_rect()
	var here:String=g.landing.phrase(g)
	check(here=="上回泊船" and card.has_area(),"the old berthing is a question")
	await capture("yesterday")
	var boxes:Array=v.Voice.phrase_boxes(v,card,g.lines[0],here)
	check(boxes.size()==1,"the question fits on one line")
	if not boxes.is_empty():click_book(boxes[0].get_center())
	check(g.last_action=="askfloat" and g.notes.has("mooring") and g.landing.phrase(g)=="那木托","follow the fresh sighting")
	await capture("now")
	tap(KEY_B)
	check(g.screen=="witness_chart","the testimony button is still available")
	tap(KEY_ESCAPE)
	check(g.screen=="talk" and g.landing.phrase(g)=="那木托","return to her words")
	tap(KEY_F)
	check(g.screen=="walk" and g.scene_walk.spot_id=="lamp","walk to the shore")
	for i in 110:
		if g.screen!="walk":break
		g._physics_process(.025);g._process(.025)
	check(g.screen=="landing_lamp" and not g.world.lamp and not g.world.hook,"look first, no free gear")
	await capture("drift")
	tap(KEY_ESCAPE)
	question_at("boatwoman","问起西渡的木托")
	g.world["landing_in_net"]=true
	check(g.landing.phrase(g)=="","the net has caught it already")
	g.world.erase("landing_in_net")
	g.world.lamp=true
	check(g.landing.phrase(g)=="","do not lead back to an empty eddy")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	chapter_file=dest.path_join("caught-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段")
	for j in 3:tap(KEY_DOWN)
	tap(KEY_F);tap(KEY_E);g._process(.42);tap(KEY_ESCAPE)
	check(g.world.get("landing_in_net",false) and g.screen=="walk","the fishing chapter starts with a caught tray")
	question_at("boatwoman","问起西渡的木托")
	check(g.landing.phrase(g)=="进了兜网","ask about the actual net in the fishing sample")
	await capture("caught")
	tap(KEY_F)
	check(g.screen=="walk" and g.scene_walk.spot_id=="scoop_post","follow the same rope instead of looking for an empty eddy")
	for i in 130:
		if g.screen!="walk":break
		g._physics_process(.025);g._process(.025)
	check(g.screen=="landing_lamp" and g.landing.method=="scoop" and not g.world.lamp,"only the player may take the rope")
	await capture("rope")
	tap(KEY_E)
	check(g.screen=="net_haul" and not g.world.lamp,"step into a real haul")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("STRAND_TODAY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
