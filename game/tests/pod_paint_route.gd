extends "res://tests/balsam_seeds_route.gd"

var paints:=0
var measures:={}
func painted()->void:
	paints+=1

func count_draws(label:String,action:Callable)->void:
	if not graphics:return
	g._process(0.)
	await process_frame
	await RenderingServer.frame_post_draw
	paints=0
	for i in 12:
		action.call(i)
		g._process(1./60.)
		await process_frame
		await RenderingServer.frame_post_draw
	measures[label]=paints

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("quiet-bud-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit")
	g.renderer.draw.connect(painted)
	pod();flow(.6)
	var p=g.seeds
	check(not p.animating(),"an untouched pod is idle")
	hover(Vector2(595,310));check(p.animating(),"moving the cloth wakes the scene")
	flow(.6);check(not p.animating(),"the cloth rests once it reaches the target")
	var still:=func(_i:int):pass
	var empty:=func(i:int):hover(Vector2(620.+i*3,120.))
	await count_draws("closed",still)
	await count_draws("sky",empty)
	await count_draws("point",func(i:int):hover(Vector2(402+i,136)))
	await capture("bud")
	await count_draws("cloth",func(i:int):hover(Vector2(610.+i*3,318.)))
	flow(1.);tap(KEY_E)
	check(p.animating(),"the burst starts animation")
	await count_draws("air",still)
	await capture("air")
	flow(3.)
	check(p.animating(),"seeds still glint on the stones")
	await count_draws("stones",still)
	drag_piece(Vector2(170,440),Vector2(930,439));flow(1.3)
	check(not p.animating(),"the last jump settles")
	check(g.seeds.stock(g.world)==5,"all five seeds caught")
	await count_draws("kept",still)
	await capture("kept")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	approach(g.seeds.PLACES[0]);tap(KEY_E);flow(.4)
	await count_draws("ground",empty)
	await count_draws("seed",func(i:int):hover(Vector2(107+i*.2,400)))
	tap(KEY_E)
	await count_draws("hand",empty)
	await capture("hand")
	tap(KEY_E)
	check(g.notes.has("balsam_by_home") and g.seeds.stock(g.world)==4,"active hand still plants normally")
	if graphics:
		for label in ["closed","sky","kept","ground"]:
			check(measures[label]==0,"no extra paints for "+label)
		for label in ["cloth","air","stones","hand"]:
			check(measures[label]==12,"all moving frames paint for "+label)
		check(measures.point==1 and measures.seed==1,"entering a highlight paints only once")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("POD_PAINT ",JSON.stringify({"draws":measures,"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
