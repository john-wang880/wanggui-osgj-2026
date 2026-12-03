extends "res://tests/loft_route.gd"

func selected()->String:
	return g.Guide.choices(g)[g.chart_index]

func click_at(at:Vector2)->void:
	var projected:Vector2=g.renderer.get_global_transform_with_canvas()*at
	for press in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT;event.pressed=press;event.position=projected;event.global_position=projected
		root.push_input(event,true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("map-reader.cfg")
	spawn();tap(KEY_ENTER);use("exit");use("south_w");walk(Vector2(336,465));checkpoint(".start")
	var foot:Vector2=g.hero;tap(KEY_G);check(g.screen=="journal" and g.journal_page==1,"opened town map")
	check(selected()=="market","unmarked map opens at own bank");click_at(g.Guide.CHART.market);check(selected()=="market","click selects own bank without committing")
	tap(KEY_RIGHT);check(selected()=="gauge","east from the dye yard selects the eastern river gauge")
	tap(KEY_LEFT);check(selected()=="market","west returns to the dye yard")
	var ids:Array=g.Guide.choices(g)
	var available:=0
	for id in ids:
		if id in ["",g.Mark.ID]:continue
		click_at(g.Guide.CHART[id]);check(selected()==id,"all revealed locations clickable including "+str(id));available+=1
	click_at(g.Guide.CHART.tea+Vector2(8,15));check(selected()=="tea" and g.guide_target=="","caption selects tea shop by name")
	var approach:Array=g.Chart.first_road(g,"tea")
	check(approach==["market","gauge","east"] and "南市石桥" in g.Chart.opening_step(g,"tea",approach),"trace the actual first crossing before pinning")
	await capture("01_水街图选桥东茶铺")
	click_at(g.Chart.CONFIRM.get_center());check(g.screen=="walk" and g.guide_target=="tea" and g.hero==foot,"click to pin, feet remain still")
	tap(KEY_G);check(selected()=="tea","reopen on the pinned location")
	await capture("02_茶铺绣着路旗")
	tap(KEY_F);check(selected()==g.Mark.ID,"left mark at feet")
	click_at(g.Guide.CHART.shed);click_at(g.Guide.CHART.market+Vector2(-8,-8))
	check(selected()==g.Mark.ID,"personal pencil mark can be clicked independently")
	await capture("03_找到亲手标下的位置");tap(KEY_E);check(g.guide_target==g.Mark.ID,"pin pencil mark")
	tap(KEY_G);tap(KEY_X);check(g.map_mark.is_empty() and selected()=="","erase just this personal mark")
	click_at(g.Guide.CHART.loft);click_at(g.Chart.CLEAR_BUTTON.get_center());check(selected()=="","free exploration available by mouse")
	tap(KEY_E);check(g.guide_target=="" and g.screen=="walk","clear direction")
	tap(KEY_G);click_at(g.Guide.CHART.east);tap(KEY_E);check(g.guide_target=="east" and g.guided_spot().id=="north_e","eastern waterfront is an actual goal")
	g.persist();g.writer.poll(true);cleanup();spawn();tap(KEY_ENTER);tap(KEY_G)
	check(selected()=="east","existing route loaded on illustrated map")
	var i:int=g.chart_index;tap(KEY_S);tap(KEY_W);check(g.chart_index==i,"list controls preserved")
	tap(KEY_A);check(g.journal_page==0,"letter A still switches to journal");tap(KEY_D);check(g.journal_page==1,"letter D returns to map");tap(KEY_ESCAPE)
	g.hush();await create_timer(.18).timeout;cleanup();await create_timer(.18).timeout
	print("CHART ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"selectable":available}));quit(0 if failures.is_empty() else 1)
