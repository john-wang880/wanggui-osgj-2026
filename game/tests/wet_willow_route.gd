extends "res://tests/eddy_tap_route.gd"

func sample(turn:int)->void:
	var lamp=g.landing
	var wave=lamp.wave
	tap(KEY_R);g._process(.25)
	# The fork in washed_willow.svg is 89 units left of its root.
	var fork:Vector2=g.renderer.twig_root(0)+Vector2(14,-2)+Vector2(-89,2)*.81
	check(wave.FORK.distance_to(fork)<4.,"the splash target follows the painted fork")
	await still("reach"+str(turn))
	dab(wave.STEP);point_event(wave.FORK,false)
	await still("fork"+str(turn))
	dab(wave.FORK);g._process(.47);g._process(.31)
	await still("turn"+str(turn))
	g._process(.53)
	check(g.world.get("landing_branch_free",false) and lamp.pick==2,"the wave moves the willow clear of the tray")
	await still("post"+str(turn))
	tap(KEY_ESCAPE);g.world.erase("landing_branch_free")
	lamp.open(g,"hook")
	var twig:Vector2=g.renderer.lamp_part(0,0,g.renderer.EDDY_FLOAT)
	point_event(twig,true)
	var pull:Vector2=g.renderer.twig_root(1)-g.renderer.twig_root(0)
	check(g.renderer.twig_root(1).x>=300 and g.renderer.twig_root(1).y>=300,"keep the fork off the post")
	point_event(twig+pull*.5,false)
	check(lamp.pulling and lamp.pull_amount>.4 and lamp.pull_amount<.6,"keep the hook on the moving wood")
	await still("pull"+str(turn))
	point_event(twig+Vector2(-231,2),true,false)
	g._process(.8)
	check(g.world.get("landing_branch_free",false) and not g.world.lamp,"turn the same wood with a hook")
	await still("hook"+str(turn))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for n in 2:
		restart("willow%d"%n)
		g.set_process(false)
		if n==1:g.picture.switch(g,true)
		await sample(n)
		if n==1:g.picture.switch(g,true)
		await close_session()
	print("WET_WILLOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
