extends "res://tests/eddy_tap_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	restart("rim")
	g.set_process(false)
	tap(KEY_R);g._process(.4)
	var lamp=g.landing
	var wave=lamp.wave
	dab(wave.STEP);dab(wave.FORK);g._process(.48);g._process(.8)
	tap(KEY_O);arrive();g._process(.35)
	check(lamp.method=="scoop" and g.screen=="landing_lamp" and lamp.pick==2,"borrow Shen's net by the steps")
	await still("reach")
	tap(KEY_E);g._process(.34)
	await still("move")
	g._process(.47)
	check(g.world.get("landing_in_net",false) and not g.world.lamp,"the board floats into the real ring")
	await still("caught")
	var rim:Vector2=g.renderer.hoop_at(.92,g.renderer.NET_MOUTH)
	for i in 31:
		check(g.renderer.on_bamboo_rim(g.renderer.hoop_at(PI*i/30.,g.renderer.NET_MOUTH)),"front rim %d"%i)
	dab(g.renderer.NET_MOUTH);dab(g.renderer.hoop_at(1.5*PI,g.renderer.NET_MOUTH))
	check(g.screen=="landing_lamp","the lamp and hidden back rim do not lift the net")
	point_event(rim,false)
	await still("near")
	dab(rim)
	check(g.screen=="net_haul" and not g.world.lamp,"take up the line by the near rim")
	if failures.is_empty():
		await still("rope")
		haul_through_posts()
		check(g.world.lamp and g.notes.count("dock_scoop")==1,"raise the actual tray once")
	await close_session()
	print("BAMBOO_RIM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
