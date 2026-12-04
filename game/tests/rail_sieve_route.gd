extends "res://tests/stone_skip_route.gd"

func bridge_basket()->void:
	approach("bridge");tap(KEY_L);tap(KEY_N)
	check(g.screen=="rail_sieve","at the actual bridge rail, take the small sieve in hand")

func release_marked(knot:int)->void:
	tap(KEY_N);arrive()
	check(g.screen=="float_knot","the bankside action walks to the north channel and brings the actual ribbon to hand")
	if g.knot_pick!=knot:tap(KEY_RIGHT)
	tap(KEY_E);tap(KEY_E)
	check(g.world.drift=="moving" and int(g.world.float_run_knot)==knot,"a real marked float leaves the north water with the selected ribbon")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("sieve-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");bridge_basket();var sieve=g.rail_sieve
	drag_piece(sieve.HOME,Vector2(710,423));check(not g.world.has("rail_sieve_at"),"a basket left on dry stone cannot catch a float")
	var stream:Vector2=sieve.drift(.67)
	drag_piece(sieve.HOME,stream);check(g.world.rail_sieve_at.distance_to(stream)<1.,"set an actual basket where shavings pass")
	await capture("从石栏把竹筛沉在细屑经过的水路上")
	release_marked(1);tap(KEY_R);tap(KEY_LEFT);tap(KEY_E)
	check(g.world.float_knot==0 and g.world.float_run_knot==1,"the spare strip can be retied without changing the one in the canal")
	g._process(22.)
	check(sieve.caught(g) and not g.world.get("float_rest_north",false) and not g.notes.has("sieve_mark") and not g.notes.has("water"),"a long frame can carry the float into the unattended sieve, with no unwitnessed proof or duplicate downstream object")
	var time:float=g.float_left;flow(5.)
	check(is_equal_approx(time,g.float_left),"the detained wooden float waits while its owner is elsewhere")
	await reenter();approach("bridge");g._process(.3);sieve=g.rail_sieve
	point_world(sieve.PROP.get_center())
	check(g.screen=="rail_sieve" and sieve.caught(g) and g.world.float_run_knot==1,"spot and revisit the same basket and double tail in the walking scene")
	drag_piece(sieve.at,sieve.at+Vector2(2,12));check(not g.notes.has("sieve_mark"),"raising it only an inch cannot identify a knot at the bridge")
	mouse(sieve.at,true);pointer_move(sieve.HOME);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(sieve.HOME,false)
	check(not g.notes.has("sieve_mark") and sieve.caught(g),"focus loss during the lift sets the sieve back into the same water")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);drag_piece(sieve.at,sieve.HOME)
	check(g.world.get("rail_sieve_lift",false) and g.world.sieve_first_knot==1 and g.notes.has("sieve_mark") and g.notes.has("water") and not g.notes.has("float_mouth"),"read the same double tail only after physically pulling it onto the parapet")
	check(g.Notebook.entry(g,"water")[3]=="bridge" and g.Notebook.text_for(g,"water").contains("双尾结"),"the note identifies the actual site and original knot")
	await capture("桥筛提上石栏，红布还是北渠系的双尾结")
	tap(KEY_ESCAPE);await reenter();approach("bridge");g._process(.3);sieve=g.rail_sieve;point_world(sieve.PROP.get_center())
	check(sieve.at==sieve.HOME and g.world.rail_sieve_lift,"the identified float remains in the raised sieve across restart")
	drag_piece(sieve.at,stream)
	check(not sieve.caught(g) and not g.world.has("rail_sieve_at") and g.world.drift=="moving","return the single original float to its trip")
	tap(KEY_ESCAPE);g._process(22.)
	check(g.world.float_rest_north and g.world.float_knot_north==1 and not g.notes.has("float_west"),"the same ribbon carries on to the real west snag")
	recover_west_float()
	check(g.notes.has("float_west") and g.notes.count("water")==1 and not g.world.float_rest_north,"at the west snag there is exactly one actual float to collect")
	bridge_basket();sieve=g.rail_sieve;drag_piece(sieve.HOME,Vector2(627,342));release_marked(0);g._process(24.)
	check(not sieve.caught(g) and g.world.float_rest_north and g.world.float_knot_north==0,"a sieve tied in slack water misses; the next single-tail trip continues unhindered")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("RAIL_SIEVE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
