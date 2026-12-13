extends "res://tests/ferry_seats_route.gd"

func button(at:Vector2,down:bool)->void:
	var event:=InputEventMouseButton.new()
	event.position=g.renderer.get_global_transform_with_canvas()*at
	event.pressed=down;event.button_index=MOUSE_BUTTON_LEFT;root.push_input(event,true)

func handle_key_aim()->void:
	for i in 4:tap(KEY_LEFT)
	for i in 2:tap(KEY_UP)
	tap(KEY_E);g._process(.72)

func strokes()->void:
	for i in 7:
		if g.screen!="ferry_mooring":return
		key(KEY_E,true);g._process(.85);key(KEY_E,false);g._process(.75)
	check(g.screen!="ferry_mooring","short strokes bring the boat to the step")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("first-cast-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("boatwoman","跟沈娘学抛头缆")
	check(g.screen=="ferry_mooring" and not g.mooring.homecoming,"practice from a fresh game")
	await capture("西渡岸边的红布桩")
	tap(KEY_E);g._process(.72)
	check(g.mooring.phase=="miss" and not g.world.has("learned_mooring"),"a short cast lands in water")
	g._process(.7)
	var fist:Vector2=g.mooring.hand()
	button(fist,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);button(fist-Vector2(120,0),false)
	check(g.mooring.phase=="aim" and not g.mooring.dragging,"interrupted gesture releases the coil")
	fist=g.mooring.hand();button(fist,true);button(fist+(g.mooring.POST-fist)/1.45,false)
	check(g.mooring.phase=="cast","release gesture throws the loop")
	await capture("麻绳飞过水面")
	g._process(.75);check(g.mooring.phase=="tied","the loop fits around the actual bollard")
	button(g.mooring.HAND.get_center(),true);g._process(1);g._process(1);button(g.mooring.HAND.get_center(),false)
	check(g.mooring.caption.contains("滑掉") and g.mooring.progress>0,"overpull slips with some progress preserved")
	tap(KEY_ESCAPE);pause_reload();choose_at("boatwoman","跟沈娘学抛头缆")
	check(g.mooring.phase=="tied" and g.mooring.progress>0,"the practice line and the boat survive reload")
	strokes();finish_talk();check(g.world.get("learned_mooring",false) and not g.world.has("practice_mooring"),"learned mooring can be practiced again")
	g.writer.poll(true);cleanup()
	start_from(args[1],"familys-line")
	swap_seats(1,3);click_serving(g.ferry_seats.MOOR.get_center())
	check(g.screen=="crossing" and g.world.get("own_mooring",false),"reserve the family's line before casting off")
	g._process(2);check(g.screen=="ferry_mooring" and g.mooring.homecoming,"the actual return brings the player to the bow")
	handle_key_aim();check(g.mooring.phase=="tied","keyboard aims a second cast")
	key(KEY_E,true);g._process(.9);key(KEY_E,false)
	await capture("替一家人收头缆")
	g.writer.poll(true);cleanup();spawn();tap(KEY_ENTER)
	check(g.screen=="ferry_mooring" and g.mooring.phase=="tied" and g.mooring.progress>0,"mid-return save resumes with family and line aboard")
	strokes();g._process(4);finish_talk()
	check(g.world.get("moored_family",false) and g.world.get("rescued",false) and g.room=="street" and not g.world.has("own_mooring"),"hand-berthed family reaches the playable west quay")
	g.writer.poll(true);cleanup()
	start_from(args[1],"ask-shen");swap_seats(1,3);tap(KEY_G);tap(KEY_ENTER);tap(KEY_ESCAPE)
	check(g.room=="street" and g.world.get("rescued",false) and not g.world.has("moored_family"),"the ferrier can take over without crediting the player for the line")
	g.writer.poll(true);cleanup()
	# A long synchronous replay can consume the timer in one frame. Give
	# the audio driver time to release both the river and the final stroke.
	await process_frame
	await create_timer(.4).timeout
	print("FERRY_MOORING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
