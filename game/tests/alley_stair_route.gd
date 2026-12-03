extends "res://tests/west_pointer_route.gd"

func stride(code:Key,frames:int)->void:
	key(code,true)
	for i in frames:g._physics_process(1.0/60);g._process(1.0/60)
	key(code,false)

func go_to(p:Vector2)->void:
	g._process(.6)
	point_world(p)
	check(g.hero.distance_to(p)<.5,"place a foot on the visible stone at "+str(p))

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("back-stairs-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");use("south_w");use("reed_e")
	choose_at("wallgate","解下绳扣，推开堡门");choose_at("wallgate","穿过沿墙小门")
	check(g.room=="alley","enter the actual alley through the marsh gate")
	go_to(Vector2(1292,560));go_to(Vector2(1301,503))
	key(KEY_SHIFT,true);stride(KEY_W,7);key(KEY_SHIFT,false)
	check("鞋底一滑" in g.notice and g.hero.y>480 and not g.world.get("mill_high_stair",false),"sprinting into wet stone loses a tread at "+str(g.hero)+" "+g.notice)
	stride(KEY_W,15)
	check(g.hero.y<479 and g.room=="alley","ordinary walking finds grip on the same wet stone")
	go_to(Vector2(1281,442));go_to(Vector2(1282,405))
	key(KEY_SHIFT,true);stride(KEY_W,10);key(KEY_SHIFT,false)
	check(g.hero.y<389,"a dry strip beside the second patch can be run")
	await capture("沿墙湿脚印与反光的窄阶")
	var mid:Vector2=g.hero
	tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步");g._process(.6)
	check(g.hero.distance_to(mid)<.2 and g.room=="alley","resume halfway up the real staircase")
	check(g.scene_view.hero_actor.scale.y<.85 and not g.can_stand(Vector2(1210,390)) and not g.can_stand(Vector2(1349,407)),"walkers recede between the impassable walls")
	go_to(Vector2(1253,335));go_to(Vector2(1249,306))
	await capture("墙头后快要露出的纸坊")
	stride(KEY_W,8);check(g.room=="mill" and g.seen_end and g.notes.has("mill_stair"),"stepping through the upper turn enters the mill")
	choose_at("mill_exit","沿窄阶回后巷");check(g.room=="alley" and g.hero==g.Map.Stair.RETURN_FOOT,"the return starts above the climb")
	go_to(Vector2(1252,350));go_to(Vector2(1270,423));go_to(Vector2(1292,546));go_to(Vector2(1284,609))
	choose_at("landing","沿脚印走到检修道口");choose_at("mill_exit","沿窄阶回后巷")
	check(g.room=="alley" and g.hero==Vector2(1267,587) and g.notes.count("mill_stair")==1,"the original accessible entrance still returns to its landing")
	g.writer.poll(true);g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("ALLEY_STAIR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
