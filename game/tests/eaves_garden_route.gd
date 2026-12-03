extends "res://tests/witness_chart_route.gd"

func flow(seconds:float)->void:
	for n in ceili(seconds*60):g._process(1./60.)

func drag_piece(a:Vector2,b:Vector2)->void:
	mouse(a,true)
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*b;root.push_input(e,true)
	mouse(b,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("balsam-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	check(g.room=="street" and g.local_spots.has("eaves_flower"),"a new player finds the balsam on the first doorstep")
	approach("eaves_flower")
	await capture("出门就能看见的凤仙瓦盆")
	tap(KEY_E);check(g.screen=="eaves_garden","step up to the actual pot")
	var garden=g.garden
	flow(5.5);check(garden.soil(g)==0 and garden.miss_at.is_finite(),"the wrong-way gutter drains to the paving")
	await capture("两截竹槽还未接通")
	var tip:=Vector2(455,garden.line_y(0,455))
	drag_piece(tip,Vector2(455,195));check(garden.slopes[0]>.1,"lifting or lowering the actual end tilts the upper gutter")
	flow(5.6);check(garden.soil(g)==0,"one correctly tipped gutter still misses the flower")
	var upper:float=garden.slopes[0]
	tap(KEY_ESCAPE);await reenter();approach("eaves_flower");tap(KEY_E);garden=g.garden
	check(absf(garden.slopes[0]-upper)<.001 and garden.soil(g)==0,"resume a half-built run without receiving unearned water")
	tap(KEY_S);tap(KEY_R);check(garden.slopes[1]<0,"keyboard reverses the lower gutter")
	key(KEY_A,true);flow(.51);key(KEY_A,false)
	check(garden.xs[1]>593 and garden.xs[1]<614,"keyboard moves a real section along the wall")
	flow(7);check(garden.soil(g)==0,"a connected second gutter runs back onto the stones when pointing away")
	tap(KEY_R)
	for n in 900:
		g._process(1./60.)
		if garden.soil(g)>=2:break
	check(garden.soil(g)>0 and garden.soil(g)<garden.NEED,"the first drops go into the pot only after traversing both sections")
	await capture("檐水沿着两截竹槽落进花盆")
	tap(KEY_ESCAPE);flow(4.8)
	check(g.notes.has("balsam_eaves") and garden.soil(g)==garden.NEED,"the arranged gutters keep watering while the child stands in the lane")
	await reenter();garden=g.garden
	check(garden.soil(g)==garden.NEED and g.notes.has("balsam_eaves"),"the watered pot persists on a new instance")
	use("home");question_at("mother","问娘门边的凤仙是谁种的")
	check(g.speaker=="阿芸" and g.lines[0].contains("石缝"),"ask who transplanted the watered balsam")
	finish_talk()
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("EAVES_GARDEN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
