extends "res://tests/stone_skip_route.gd"

func at_passing_boat(kind:int)->void:
	for i in 1250:
		if g.mother_walk.mode=="watch" and g.mother_walk.kind()==kind and g.hailing_scarf.visible_to_pilot(g):return
		g._process(.025)
	check(false,"a visible boat of the requested cargo comes around the river bend")

func start_wave()->void:
	var scarf=g.hailing_scarf
	mouse(scarf.cloth_box().get_center(),true);pointer_move(Vector2(394,205))
	pointer_move(Vector2(513,195));pointer_move(Vector2(406,195))

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("hail-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船");use("exit");walk_time(3)
	walk(Vector2(469,548));walk_time(1);walk(Vector2(503,683));walk_time(3)
	var trip=g.mother_walk;var scarf=g.hailing_scarf
	check(trip.mode=="watch" and scarf.available(g),"mother and child reach the physical ferry landing from a new game")
	click_book(scarf.ENTER.get_center());check(g.screen=="hail_scarf","the visible handkerchief prompt opens the moving river")
	at_passing_boat(0);mouse(scarf.cloth_box().get_center(),true)
	pointer_move(Vector2(513,390));pointer_move(Vector2(340,385));mouse(Vector2(340,385),false)
	check(trip.mode=="watch" and not g.notes.has("greens_boat"),"waving below the parapet cannot catch the pilot's attention")
	start_wave()
	check(trip.mode=="listens" and not g.notes.has("scarf_berth") and not g.notes.has("greens_boat"),"pilot looks back and pauses after a real high outward and return stroke")
	await capture("菜船阿婆看见红巾，横过桨等我指岸")
	var moment:float=trip.travel;g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);flow(2.)
	check(not scarf.held and is_equal_approx(trip.travel,moment),"focus loss freezes the response window and drops the scarf")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);await reenter();trip=g.mother_walk;scarf=g.hailing_scarf;tap(KEY_J)
	check(trip.mode=="listens" and absf(trip.travel-moment)<.02,"the same waiting vegetable boat is still listening after a real restart")
	flow(8.);check(trip.mode=="watch" and not g.notes.has("scarf_berth"),"a boat really continues on its way if no landing is indicated")
	at_passing_boat(1);key(KEY_SPACE,true)
	for i in 6:tap(KEY_UP)
	for i in 8:tap(KEY_RIGHT)
	for i in 3:tap(KEY_LEFT)
	check(trip.mode=="listens" and trip.kind()==1,"a separate bamboo cargo boat responds to the keyboard gesture")
	for i in 2:tap(KEY_RIGHT)
	for i in 8:tap(KEY_LEFT)
	for i in 7:tap(KEY_DOWN)
	key(KEY_SPACE,false)
	check(trip.mode=="coming" and g.world.get("scarf_boat_kind",-1)==1 and g.notes.has("scarf_berth") and not g.notes.has("bamboo_boat"),"pointing to the actual left stone step calls that hull without prematurely collecting testimony")
	flow(1.);tap(KEY_ESCAPE);await reenter();trip=g.mother_walk;scarf=g.hailing_scarf
	check(trip.mode=="coming" and trip.kind()==1,"a turning boat remains the same cargo on the town water")
	tap(KEY_J);flow(2.3);check(trip.mode=="tied","the bamboo hull comes alongside")
	await capture("竹行的船擦着我指的石阶靠岸")
	click_book(scarf.boat_box(g).get_center())
	check(g.screen=="talk" and g.notes.has("bamboo_boat") and not g.notes.has("greens_boat"),"only the real tied boatman gives the canal witness account")
	finish_talk();walk_time(4);tap(KEY_J);at_passing_boat(0);start_wave();pointer_move(Vector2(173,395));mouse(Vector2(173,395),false)
	flow(3.);tap(KEY_E);check(g.notes.has("greens_boat") and g.world.get("scarf_boat_kind",-1)==1 and g.notes.count("scarf_berth")==1,"both cargo boats can be hailed but the notebook retains the first actual witness")
	finish_talk();tap(KEY_T);check(g.screen=="market_lock","boarding the vegetable boat continues the existing journey toward the paper mill")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("HAIL_SCARF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
