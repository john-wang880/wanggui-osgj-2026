extends "res://tests/fog_ferry_route.gd"

func slack(d,at:Vector2)->void:
	drag_piece(d.ring(),d.ring()+Vector2(0,239))
	drag_piece(d.chip+Vector2(16,8),at+Vector2(16,8))
	click_book(d.RELEASE.get_center())

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("door-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","问爹几时离的家");approach("exit");drift(.8);var d=g.door_wedge
	point_world(d.PROP.get_center());check(g.screen=="door_wedge","from the new-game room, click the chip at the doorway instead of taking the usual exit")
	slack(d,Vector2(320,378));drift(2.)
	check(d.angle==0 and not d.seated and not g.notes.has("door_left_ajar"),"a wedge left clear of the sweep cannot hold an open door")
	drag_piece(d.ring(),d.ring()+Vector2(0,227))
	var a:float=d.angle;var site:Vector2=d.KEY_PLACES[1]
	drag_piece(d.chip+Vector2(16,8),site+Vector2(16,8))
	check(d.shoulder and not d.wind and d.chip.distance_to(site)<.5,"the player's shoulder holds the chosen angle while moving the wooden wedge")
	click_book(d.RELEASE.get_center());drift(.15)
	check(d.wind and d.angle<a,"a released door actually swings before meeting the wedge")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var paused:float=d.angle;drift(1.)
	check(d.angle==paused,"an unfocused game holds the moving door")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);await reenter();approach("exit");tap(KEY_R);d=g.door_wedge
	check(absf(d.angle-paused)<.002 and d.wind and d.chip.distance_to(site)<.5,"the real angle, wedge and closing motion return after a save")
	drift(2.);check(d.seated and absf(d.angle-(site-d.HINGE).angle())<.002 and g.notes.has("door_left_ajar"),"the door only stops when its edge reaches the placed wedge")
	await capture("晨光从木楔抵住的门缝落进屋里")
	tap(KEY_ESCAPE);use("exit");check(g.room=="street" and g.world.has("door_wedge_gap"),"regular doorway stays usable with the wedge in place")
	use("home");approach("exit");tap(KEY_R);d=g.door_wedge
	check(d.seated and d.breadth(d.angle)=="一掌宽","the doorway remembers the actual width on a round trip")
	tap(KEY_E)
	for i in 7:tap(KEY_RIGHT)
	tap(KEY_TAB);tap(KEY_RIGHT);tap(KEY_E);drift(2.)
	check(d.seated and d.breadth(d.angle)=="一步宽" and g.notes.count("door_left_ajar")==1,"the keyboard can reset the door and leave a wider gap")
	tap(KEY_ESCAPE);await reenter();approach("exit");await capture("家门边留下的木楔和一道光");tap(KEY_E)
	check(g.room=="street" and not g.notes.has("door_came_home"),"the child returning alone never creates a family homecoming")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("DOOR_WEDGE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
