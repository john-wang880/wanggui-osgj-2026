extends "res://tests/fog_ferry_route.gd"

func stroke(a:Vector2,b:Vector2)->void:
	mouse(a,true);lift_at(b);mouse(b,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("fiber-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
	pick("摸木托和绳端");var f=g.lamp_fiber
	check(g.screen=="lamp_fiber" and not g.notes.has("fiber") and not g.world.identified,"recovering the lamp and opening the tray do not supply either clue")
	stroke(Vector2(567,239),Vector2(717,239))
	check(f.touched==0 and f.words.contains("反过来"),"stroking loose ends with the grain only lays them flat")
	stroke(Vector2(738,240),Vector2(709,240));check(f.touched==0,"a tap or short movement cannot examine an entire broken face")
	stroke(Vector2(738,240),Vector2(598,244))
	check(f.touched==1 and not g.notes.has("fiber"),"a reverse stroke catches the real burr")
	stroke(Vector2(293,237),Vector2(293,285))
	check(f.side()<0 and not g.notes.has("fiber"),"the face passes continuously through an edge-on position")
	stroke(Vector2(550,239),Vector2(739,239));check(f.touched==1,"an edge-on rope does not reveal its far face")
	stroke(Vector2(294,233),Vector2(294,308))
	mouse(Vector2(578,245),true);lift_at(Vector2(616,244));await capture("翻过半截麻绳，指腹沿着磨亮的一面")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(Vector2(742,240),false)
	check(f.touched==1 and f.held=="","losing focus lifts the finger without manufacturing a second contact")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter()
	tap(KEY_Q);g.focus=g.menu_items().find("木托旧灯");tap(KEY_R);pick("摸木托和绳端");f=g.lamp_fiber
	check(f.touched==1 and f.turn>.9,"the held angle and first face survive reloading an unfinished inspection")
	key(KEY_RIGHT,true);drift(.65);key(KEY_RIGHT,false)
	check(g.screen=="talk" and g.notes.count("fiber")==1 and not g.world.identified,"keyboard touch completes only the rope evidence")
	finish_talk();question_at("boatwoman","请沈娘摸摸断绳磨亮的那面")
	check(g.speaker=="沈娘" and g.lines[0].contains("亮槽") and g.notes.has("fiber_witness") and not g.notes.has("mill_iron"),"the ferrier suggests what to compare without discovering the distant fitting")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("LAMP_FIBER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
