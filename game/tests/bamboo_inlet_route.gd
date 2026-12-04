extends "res://tests/hailing_scarf_route.gd"

func invite_bamboo()->void:
	var trip=g.mother_walk
	wait_for_boat(1);tap(KEY_C);walk_time(3);tap(KEY_C);finish_talk()
	check(trip.mode=="offer" and g.bamboo_inlet.offer(g) and not g.market_lock.offer(g),"only the tied bamboo carrier offers this trip")

func lead_to(at:Vector2)->void:
	var inlet=g.bamboo_inlet
	mouse(at,true)
	for i in 640:
		if at.distance_to(inlet.bow)<9:break
		walk_time(.025)
	mouse(at,false);walk_time(.55)
	if inlet.bow.distance_to(at)>21:
		print("INLET_AIM ",at," got ",inlet.bow," heading ",inlet.heading," tow ",inlet.tow_angle," hit ",inlet.impact)
	check(inlet.bow.distance_to(at)<21,"steer the actual boat toward %s"%at)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("inlet-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","陪娘去西渡问船");use("exit");walk_time(3)
	walk(Vector2(469,548));walk_time(1);walk(Vector2(503,683));walk_time(3)
	invite_bamboo();click_book(g.mother_walk.ACTION.get_center())
	var inlet=g.bamboo_inlet
	check(g.screen=="bamboo_inlet" and not g.notes.has("bamboo_inlet"),"board the cargo boat from the real West Ferry offer")
	tap(KEY_E);check(g.room=="street" and g.screen=="bamboo_inlet","cannot land upstream while still at the mouth")
	key(KEY_UP,true);walk_time(3);key(KEY_UP,false)
	check(inlet.touch_age>0 and not inlet.hit_tow and inlet.bow.x<260,"the visible wooden pier catches the bow before it can cross the bank")
	key(KEY_DOWN,true);walk_time(1.6);key(KEY_DOWN,false);walk_time(.5)
	check(inlet.bow.x<217,"back water to clear the end of the timber pier")
	lead_to(Vector2(281,256));lead_to(Vector2(437,274))
	await capture("船头过了木埠，竹尾还在转弯")
	var ahead:Vector2=inlet.bow;var behind:Vector2=inlet.tail(ahead,inlet.heading,inlet.tow_angle)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);walk_time(1.)
	check(inlet.paused and inlet.bow.distance_to(ahead)<.02,"loss of focus stops both hull and cargo")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_T)
	g.hush();g.writer.poll(true);await create_timer(.28).timeout;cleanup();spawn();tap(KEY_ENTER);inlet=g.bamboo_inlet
	check(g.screen=="bamboo_inlet" and inlet.bow.distance_to(ahead)<.01 and inlet.tail(inlet.bow,inlet.heading,inlet.tow_angle).distance_to(behind)<.01,"restart from title restores both ends of the tow")
	lead_to(Vector2(490,210))
	var tight:=Vector2(514,198)
	mouse(tight,true);walk_time(1.8);mouse(tight,false)
	check(inlet.touch_age>0 and inlet.hit_tow,"the cut corner traps the trailing poles even when the bow clears the pier")
	await capture("竹梢擦着木埠，点水圈撑开")
	var caught:Vector2=inlet.bow
	click_book(inlet.impact);walk_time(.8)
	check(inlet.bow.distance_to(caught)>27 and inlet.contact(inlet.bow,inlet.heading,inlet.tow_angle).is_empty(),"push off the actual contact and leave both hull and tow in water")
	lead_to(Vector2(575,240));lead_to(Vector2(697,209));lead_to(Vector2(774,166));lead_to(inlet.DOCK)
	check(inlet.ready() and not g.notes.has("quay_sign"),"the tow lies alongside the red berth; the boat tag is still unread")
	await capture("长竹顺在挂红布的泊位下")
	click_book(inlet.ACTION.get_center())
	check(g.screen=="walk" and g.room=="quay" and inlet.at_quay(g) and g.notes.has("bamboo_inlet") and not g.world.has("bamboo_passage"),"step onto the real inner quay and leave the cargo beside it")
	await capture("竹船和青篷船同泊内埠")
	use("quay_tag");tap(KEY_E)
	check(g.notes.has("quay_sign") and not g.notes.has("quay_lender"),"personally turn the original moored boat tag and read its owner's inscription")
	tap(KEY_ESCAPE);walk(inlet.FOOT);await reenter();inlet=g.bamboo_inlet
	check(inlet.at_quay(g),"docked boat survives leaving the title after sightseeing")
	tap(KEY_T)
	check(g.room=="street" and g.mother_walk.mode=="watch" and g.mother_walk.on_step(g) and not g.world.has("bamboo_berthed"),"return to mother at the same West Ferry steps")
	invite_bamboo();tap(KEY_T);tap(KEY_ESCAPE);tap(KEY_B)
	check(g.room=="street" and g.screen=="walk" and not g.world.has("bamboo_passage") and g.notes.count("bamboo_inlet")==1,"turn back early on a second trip without duplicating the landing")
	g.hush();g.writer.poll(true);await create_timer(.26).timeout;cleanup();await create_timer(.26).timeout
	print("BAMBOO_INLET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
