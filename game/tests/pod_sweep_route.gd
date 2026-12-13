extends "res://tests/balsam_seeds_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sweep-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod()
	var p=g.seeds
	hover(p.START);await capture("bud")
	tap(KEY_E);flow(.49)
	await capture("burst")
	tap(KEY_ESCAPE);tap(KEY_F)
	check(p.stock(g.world)==0 and p.marks.count(p.STONE)==5,"a burst pod leaves all missed seeds on the stones")
	var start:=Vector2(185,441)
	var east:=Vector2(932,441)
	hover(p.ground(1));flow(.45)
	await capture("stones")
	mouse(start,true);hover(Vector2(510,370));hover(east);mouse(east,false)
	check(p.stock(g.world)==0,"a stroke lifted away from the ground catches nothing")
	mouse(start,true);hover(Vector2(594,441));flow(.13)
	check(p.stock(g.world)==3 and p.sweep.jumps.size()==3,"a quick stroke catches all three crossed seeds between frames")
	await capture("lift")
	p.focus_lost(g);p.paused=false
	hover(east);mouse(east,false)
	check(p.stock(g.world)==3,"losing focus releases the sweep without collecting more seeds")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter();pod();p=g.seeds
	check(p.stock(g.world)==3 and p.marks.count(p.STONE)==2 and p.sweep.jumps.is_empty(),"the sweep resumes with the same two seeds on the stones")
	hover(Vector2(541,354));flow(1.3)
	key(KEY_E,true);key(KEY_D,true);flow(1.1);key(KEY_D,false);key(KEY_E,false);flow(.75)
	check(p.stock(g.world)==5 and not p.marks.has(p.STONE) and p.sweep.jumps.is_empty(),"keyboard players can sweep the rest into the cloth")
	await capture("five")
	mouse(east,true);hover(start);mouse(start,false)
	click_book(p.ACTION.get_center())
	check(p.stock(g.world)==5 and g.screen=="eaves_garden","pack up via the action prompt without duplicating any seeds")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("POD_SWEEP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
