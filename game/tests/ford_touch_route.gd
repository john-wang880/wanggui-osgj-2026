extends "res://tests/raft_clearance_route.gd"

func tidal_edge(offset:float,dt:float)->void:
	var f=g.ford
	f.clear_jump();f.node=1;f.choose(2)
	# Jump at a low stone just as the leading crest reaches the surface.
	var crest:float=(TAU+asin(.82)-2.*1.6)/1.05
	var hold:float=(f.POINTS[1].distance_to(f.POINTS[2])-19.)/72.*.67
	f.age=crest+offset-f.FLIGHT-hold
	key(KEY_SPACE,true);f.tick(g,hold)
	check(not f.swamped(2,f.age+f.FLIGHT)==(offset<0),"test straddles the first covered instant")
	check(f.touch(f.footprint(),f.age+f.FLIGHT)==(f.Touch.DRY if offset<0 else f.Touch.WAVE),"the cue predicts the landing")
	key(KEY_SPACE,false)
	for i in ceili(f.FLIGHT/dt)+1:f.tick(g,dt)
	if offset<0:check(f.node==2 and not f.returning,"dry at contact at %f"%dt)
	else:check(f.node==1 and f.returning,"wet at contact at %f"%dt)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("touch-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");use("ford_west")
	var f=g.ford
	elapsed(.8)
	await still("west")
	mouse(f.Ink.JUMP.get_center(),true);elapsed(.088)
	await still("short")
	elapsed(.26)
	await still("ready")
	mouse(f.Ink.JUMP.get_center(),false);elapsed(.23)
	await still("air")
	elapsed(.4)
	check(f.node==1,"first stone")
	tap(KEY_UP);f.age=(TAU+PI*.5-3.2)/1.05-.8
	key(KEY_SPACE,true);elapsed(.31)
	await still("wet")
	key(KEY_SPACE,false);elapsed(.57)
	check(f.returning,"the wave is a real hazard")
	await still("miss")
	elapsed(.55);tap(KEY_DOWN);elapsed(.12)
	check(f.target==9,"alternate stepping stone")
	await still("high")
	for dt in [.008,.0167,.025,.033,.035]:
		tidal_edge(-.004,dt)
		tidal_edge(.004,dt)
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.23).timeout
	print("FORD_TOUCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
