extends "res://tests/balsam_seeds_route.gd"

func follow_wing(i:int)->void:
	var p=g.seeds
	var at:Vector2=p.Wing.at(p.FEET[i],g.age,i)
	click_book((at-g.cam)*g.zoom_factor)
	for j in 650:
		if not g.scene_walk.destination.is_finite():break
		g._physics_process(.016);g._process(.016)
	check(g.screen=="balsam_sow" and p.site==i,"click a moving butterfly to sow at "+str(i))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wing-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	var p=g.seeds
	check(not p.butterfly(g,0) and not p.butterfly(g,1),"empty hands leave the paving quiet")
	pod()
	hover(Vector2(605,355));flow(.35);click_book(p.POD_RECT.get_center());flow(2.8)
	for i in 5:
		if p.marks[i]==p.STONE:click_book(p.ground(i))
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);flow(.45)
	for i in 2:
		check(p.butterfly(g,i),"a collected seed opens a patch")
		check(g.renderer.focus_point(g.local_spots[p.PLACES[i]])==p.FEET[i],"the glint is on the earth")
		for sample in 96:
			g.age=sample/21.
			var at:Vector2=p.Wing.at(p.FEET[i],g.age,i)
			var target:String=g.scene_walk.target_at(g,at)
			if target!=p.PLACES[i]:
				check(false,"flight obscured by "+target+" at "+str(at))
				break
	g.age=1.24
	await capture("first")
	follow_wing(0)
	check(not p.butterfly(g,0),"the kerchief takes focus")
	tap(KEY_E);tap(KEY_E);flow(.33)
	check(not p.butterfly(g,0) and p.butterfly(g,1),"only the far bank remains")
	await capture("tile")
	await reenter();p=g.seeds
	check(not p.butterfly(g,0) and p.butterfly(g,1),"the far bank survives a restart")
	walk(Vector2(982,520));flow(.4)
	g.age=4.21
	await capture("tea")
	follow_wing(1)
	tap(KEY_E);tap(KEY_ESCAPE)
	check(p.butterfly(g,1) and p.stock(g.world)==4,"cancel without losing the signal or seed")
	tap(KEY_E);tap(KEY_E);tap(KEY_E)
	check(p.stock(g.world)==3 and not p.butterfly(g,1) and not p.butterfly(g,0),"two plantings, three left")
	await capture("both")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SEED_BUTTERFLY ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
