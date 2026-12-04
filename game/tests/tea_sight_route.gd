extends "res://tests/hand_to_person_route.gd"

const OPEN := "站到茶伯的窗边看水"
const REPORT := "说起临桥那扇窗下的漂物"
var count_walk_time := false

func move_to_point(target:Vector2)->bool:
	var before := meters
	var arrived := super.move_to_point(target)
	if count_walk_time:g._process((meters-before)/g.SPEED)
	return arrived

func wait_pass(kind:String, t:float)->void:
	for i in 600:
		var now:float=g.tea_sight.time_for(g,kind)
		if now>=t and now<t+.24:return
		flow(.025)
	check(false,"the moving object reaches the actual river bend: "+kind)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("window-sight-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("tea");question_at("teaman",OPEN)
	var w=g.tea_sight
	check(g.screen=="tea_sight" and not w.position(g,"float").is_finite(),"a new visitor can watch the curl without inventing a marked float")
	wait_pass("curl",8.35);click_book(w.position(g,"curl"))
	check(w.saw_curl==0 and not g.notes.has("tea_window_shaving"),"spot a particular curl in the outlet")
	wait_pass("curl",11.1);tap(KEY_E)
	check(not g.notes.has("tea_window_shaving") and not w.position(g,"curl").is_finite(),"stone arch really hides the traveller")
	wait_pass("curl",12.2);click_book(w.position(g,"curl"))
	check(not g.notes.has("tea_window_shaving"),"the paper window also blocks identification")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(w.grip<0,"focus loss releases the sash")
	drag_piece(Vector2(w.sash+150,290),Vector2(844,290))
	flow(w.PERIOD);tap(KEY_E)
	check(not g.notes.has("tea_window_shaving"),"a different curl on the same downstream bend does not match")
	key(KEY_LEFT,true);flow(.85);key(KEY_LEFT,false);wait_pass("curl",8.5);tap(KEY_E)
	key(KEY_RIGHT,true);flow(.85);key(KEY_RIGHT,false);wait_pass("curl",12.45);tap(KEY_E)
	check(g.notes.has("tea_window_shaving") and not g.notes.has("tea_window_float"),"follow one curl across both river reaches with the keyboard")
	tap(KEY_ESCAPE);question_at("teaman",REPORT)
	check(g.screen=="talk" and str(g.lines).contains("刨凳脚"),"the witness recognizes his own shavings")
	finish_talk();use("exit");approach("inlet");tap(KEY_E);pick("取木片，系一条红布");tap(KEY_D);tap(KEY_R);tap(KEY_E);tap(KEY_E)
	check(g.world.drift=="moving" and g.world.float_run_knot==1,"launch the marked wood with the real double tail")
	count_walk_time=true;use("tea");question_at("teaman",OPEN);count_walk_time=false
	flow(.9)
	check(w.time_for(g,"float")<g.Channel.BRIDGE_IN,"walking the distance from the inlet leaves a fair chance of seeing the east side")
	drag_piece(Vector2(w.sash+155,282),Vector2(137,282))
	wait_pass("float",8.53);click_book(w.position(g,"float"))
	check(g.world.get("tea_saw_trip",-1)==g.world.float_trip and not g.notes.has("tea_window_float"),"mark only the actual northern run at the stone mouth")
	await capture("推开纸窗认出自己的双尾结")
	wait_pass("float",11.05);tap(KEY_E)
	check(not w.position(g,"float").is_finite() and not g.notes.has("tea_window_float"),"the hidden float cannot be identified through the bridge")
	drag_piece(Vector2(w.sash+151,292),Vector2(866,292));wait_pass("float",12.3);click_book(w.position(g,"float"))
	check(g.notes.has("tea_window_float") and g.world.tea_seen_knot==1,"recognize the same travelling red knot on the opposite bank")
	await capture("同一块红布出了桥影")
	tap(KEY_ESCAPE);await reenter();w=g.tea_sight;question_at("teaman",REPORT)
	check(str(g.lines).contains("双尾结") and g.notes.has("tea_window_shaving"),"older testimony and the particular knot both survive a restart")
	finish_talk();question_at("teaman","问桥东的响声");tap(KEY_F);tap(KEY_F)
	check(g.screen=="tea_sight","lean out directly from the signal desk")
	tap(KEY_ESCAPE);check(g.screen=="window_knock","step directly back to the same desk")
	tap(KEY_ESCAPE);flow(16.);use("exit");recover_west_float()
	check(g.notes.has("float_west") and not g.world.float_rest_north,"the original piece continues to the west catch and can be lifted there")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.2).timeout
	print("TEA_SIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
