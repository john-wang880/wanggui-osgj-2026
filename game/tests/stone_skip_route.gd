extends "res://tests/eaves_garden_route.gd"

func pointer_move(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at;root.push_input(e,true)

func settle()->void:
	for i in 800:
		if not g.skipping.flying:return
		g._process(1./120.)
	check(false,"the last stone settles")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("skipping-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	var bowl=g.skipping
	approach(bowl.ID);g._process(.5)
	check(g.scene_walk.target_at(g,bowl.PROP.get_center())==bowl.ID,"a first-time player can point at the actual little heap of stones")
	point_world(bowl.PROP.get_center());check(g.screen=="stone_skip","the player faces the upriver arch from the stone ledge")
	await capture("从西岸石阶挑一片薄青石")
	var target:=Vector2(590,206)
	mouse(bowl.SHELF[0],true);pointer_move(target);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(target,false)
	check(not bowl.flying and not g.world.has("skip_best"),"focus loss cannot release a held stone or grant a record")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	drag_piece(bowl.SHELF[2],target);settle()
	check(bowl.skips==0 and not bowl.passed and not g.notes.has("skipping_arch"),"a round stone makes a single plunging splash without a rebound")
	click_book(bowl.SHELF[1]);check(bowl.selected==1 and not bowl.flying,"stone can also be selected with a tap")
	click_book(target);settle()
	check(bowl.skips>=2 and not bowl.passed,"a flat limestone piece travels farther yet settles just short of the arch")
	drag_piece(bowl.SHELF[0],Vector2(250,202));settle()
	check(bowl.words.contains("桥脚") and not g.notes.has("skipping_arch"),"a strong but misdirected cast genuinely meets the bridge")
	tap(KEY_1)
	for i in 22:tap(KEY_RIGHT)
	tap(KEY_SPACE);flow(.4)
	check(bowl.flying and bowl.skips>=1,"keyboard can pick and throw after an actual aim adjustment")
	var depth:float=bowl.depth
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);flow(1)
	check(is_equal_approx(depth,bowl.depth),"a flying stone pauses when the player leaves the window")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	for i in 160:
		g._process(1./120.)
		if bowl.skips>=2:break
	await capture("石片贴水弹向拱洞")
	settle()
	check(bowl.passed and g.notes.has("skipping_arch") and int(g.world.get("skip_best",0))>=4,"steering the cast through the real arch earns a witnessed event and a best throw")
	var best:int=g.world.get("skip_best",0);tap(KEY_ESCAPE);await reenter()
	check(g.notes.count("skipping_arch")==1 and g.world.get("skip_best",0)==best,"the night remembers the echo and the actual record")
	approach(bowl.ID);tap(KEY_E);bowl=g.skipping
	drag_piece(bowl.SHELF[0],Vector2(290,426));settle()
	check(bowl.skips<best and int(g.world.get("skip_best",0))==best,"a short cast does not erase a better one")
	tap(KEY_ESCAPE);question_at("boatwoman","问沈娘听得见桥洞里的水漂吗")
	check(g.screen=="talk" and g.lines[0].contains("石片掠水"),"the ferrier recognizes the echo and can point out the different knock")
	finish_talk();g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("STONE_SKIP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
