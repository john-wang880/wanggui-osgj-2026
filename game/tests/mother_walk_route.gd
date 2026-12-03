extends "res://tests/west_pointer_route.gd"

func walk_time(seconds:float)->void:
	for i in ceili(seconds*40):
		g._physics_process(.025);g._process(.025)

func reenter()->void:
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.32).timeout;cleanup();spawn();tap(KEY_ENTER)

func wait_for_boat(which:int)->void:
	for i in 1150:
		if g.mother_walk.mode=="watch" and g.mother_walk.kind()==which and g.mother_walk.boat_position().distance_to(g.hero)<220 and g.mother_walk.boat_position().y>635:return
		g._physics_process(.025);g._process(.025)
	check(false,"a boat comes within hailing distance")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("mother-walk-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船")
	var trip=g.mother_walk
	check(trip.location=="home" and g.screen=="walk","ask Ma to come along from a new game")
	walk_time(4)
	check(trip.foot.distance_to(g.hero)>144 and trip.foot.y<800,"she waits when we stay behind")
	var paused:Vector2=trip.foot
	walk_time(1);check(trip.foot==paused,"she does not leave the family home alone")
	await capture("娘在门边等我")
	await reenter();trip=g.mother_walk
	check(trip.foot.distance_to(paused)<.5 and g.local_spots.mother.p.distance_to(paused)<1,"load the same person at the same point on the road")
	use("exit");walk_time(3)
	check(g.room=="street" and g.local_spots.has("mother") and trip.location=="street","step through the front door with Ma")
	walk(Vector2(469,548));walk_time(1)
	walk(Vector2(503,683));walk_time(3)
	check(trip.mode=="watch" and trip.foot==trip.STREET[-1],"walk together down to the real low steps")
	if trip.mode=="watch":
		wait_for_boat(0)
		await capture("娘带我在低阶认过船")
		var at:Vector2=trip.boat_position();ground(at)
		check(trip.mode=="coming" and trip.raised>0 and not g.notes.has("greens_boat"),"wave at a moving vegetable boat without gaining hearsay early")
		await capture("扬起手巾招菜船")
		walk_time(.55);var approached:Vector2=trip.boat_position()
		await reenter();trip=g.mother_walk
		check(trip.mode=="coming" and trip.boat_position().distance_to(approached)<.5,"her approaching boat survives a save without changing its cargo")
		walk_time(3);click_book(trip.ACTION.get_center())
		check(g.screen=="talk" and g.speaker=="卖菜阿婆" and g.notes.has("greens_boat") and not g.notes.has("bamboo_boat"),"the woman gives her eyewitness route from the mill")
		await capture("菜船阿婆捎来纸坊的水路");finish_talk()
		wait_for_boat(1);tap(KEY_C);walk_time(3);tap(KEY_C)
		check(g.screen=="talk" and g.speaker=="竹行船工" and g.notes.has("bamboo_boat") and not g.notes.has("quay_lender"),"bamboo carrier knows the mooring, not who borrowed the boat");finish_talk()
		walk_time(4);choose_at("mother","我自己去找，娘先回家吧");walk_time(7)
		check(not g.local_spots.has("mother") and not g.world.has("mother_walk"),"she walks home after seeing us off")
		use("home")
		check(g.local_spots.has("mother") and g.local_spots.mother.p==trip.HOME[0] and g.notes.count("greens_boat")==1,"single mother at home and two lasting independent leads")
	g.hush();g.writer.poll(true);await create_timer(.32).timeout;cleanup();await create_timer(.28).timeout
	print("MOTHER_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
