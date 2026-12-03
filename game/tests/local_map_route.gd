extends "res://tests/hinge_route.gd"

var clicked := 0

func expand_map() -> void:
	key(KEY_M,true)
	g._process(.34)
	check(g.minimap.expanded and g.minimap.cached_expanded,"held M opens local paper")

func fold_map() -> void:
	key(KEY_M,false)
	g._process(.016)

func click_world(foot:Vector2) -> void:
	var map=g.minimap
	var local:Vector2=map.map_point(foot)
	var screen_point:Vector2=map.get_global_transform_with_canvas()*local
	for pressed in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=screen_point;event.global_position=screen_point;event.pressed=pressed
		root.push_input(event,true)
	clicked+=1

func settle() -> void:
	for i in 1200:
		if not g.minimap.picker.pending:return
		g.minimap.sync(.016)
	check(false,"local pencil did not finish checking the route")

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("local")
	use("exit")
	var origin:Vector2=g.hero
	var bridge:=Vector2(744.25,516.5)
	tap(KEY_M)
	check(not g.show_minimap,"start from folded local paper")
	expand_map()
	var nearby:Vector2=origin+Vector2(36,0)
	click_world(nearby)
	check(not g.minimap.walking_route.built and not g.minimap.picker.pending and g.map_mark.get("p",Vector2.INF).distance_to(nearby)<.002,"cold clear floor accepts a pencil mark in the input frame")
	g.minimap.sync(.016)
	check(g.minimap.walking_route.direct and g.minimap.walking_route.points.size()==2,"a straight trail is visible before the local grid is complete")
	click_world(bridge)
	fold_map();settle()
	check(not g.show_minimap and not g.minimap.expanded,"release preserves original folded state")
	check(g.map_mark.get("p",Vector2.INF).distance_to(bridge)<.002 and g.map_mark.room=="street" and g.guide_target==g.Mark.ID,"cold click records the exact picked bridge foot")
	check(g.hero==origin and g.map_mark.get("from_map",false) and g.notes==["night"],"marking paper neither moves feet nor discovers a fact")
	check(g.Mark.detail(g).contains("图上"),"remote mark names its source")
	check(g.map_mark.near=="柳桥" and g.Mark.at_point(g,Vector2(519,717),true).near=="西渡低阶","map pins use visible place names, not interaction verbs")
	check(g.Mark.landmark_name(g,"gate").is_empty() and g.Mark.landmark_name(g,"net_pass").is_empty(),"shut shortcuts have no landmark label")
	use("home")
	check(g.guided_spot().id=="exit","other rooms navigate to a real doorway")
	reload_here()
	check(not g.show_minimap and g.guide_target==g.Mark.ID and g.map_mark.get("from_map",false) and g.guided_spot().id=="exit","saved remote pin resumes across rooms with map folded")
	use("exit")
	tap(KEY_M)
	var path:=draw_path(g.guided_spot())
	check(path.size()>1 and path[-1].distance_to(bridge)<.002,"return to the picked coordinate along actual floor")
	for i in range(1,path.size()):
		check(g.minimap.walking_route.clear_line(g,path[i-1],path[i]),"walking trail stays over the bridge")
	var first_mark:Dictionary=g.map_mark.duplicate()
	expand_map()
	for bad in [Vector2(710,700),Vector2(1150,352)]:
		check(not g.can_stand(bad),"water or building is genuinely blocked")
		click_world(bad);settle()
		check(g.map_mark==first_mark and g.guide_target==g.Mark.ID,"bad click preserves the prior mark and route")
	fold_map()
	walk(bridge)
	g._process(.08)
	check(g.guide_target=="" and g.map_mark==first_mark,"physical arrival clears only the active guidance")
	expand_map()
	var standing:Vector2=g.hero
	tap(KEY_TAB)
	check(g.screen=="walk" and g.minimap.aiming,"Tab enters pencil mode on the local paper")
	key(KEY_D,true)
	for i in 3:
		g._physics_process(1.0/60);g.minimap.sync(1.0/60)
	key(KEY_D,false)
	for i in 3:tap(KEY_RIGHT)
	var expected:Vector2=(g.minimap.pencil.position-g.minimap.offset)/g.minimap.factor
	tap(KEY_ENTER);settle()
	check(g.hero==standing and g.map_mark.get("p",Vector2.INF).distance_to(expected)<.002 and g.guide_target==g.Mark.ID,"keyboard pencil selects an exact new foot while the character stands still")
	tap(KEY_TAB);check(not g.minimap.aiming,"Tab returns controls to walking")
	await capture("键盘在柳桥上选落脚处")
	fold_map()
	pick_place("tea")
	use("to_quay");use("quay_board")
	check(g.room=="hinge" and not g.board.locked(g.world),"reach the west bank with the bridge raised")
	var kept:Dictionary=g.map_mark.duplicate()
	var far_bank:=Vector2(1056,516)
	expand_map()
	check(not g.can_stand(Vector2(778,514)) and g.can_stand(far_bank),"gap lies between two legal banks")
	click_world(Vector2(778,514));settle()
	click_world(far_bank);settle()
	check(g.map_mark==kept and g.guide_target=="tea","raised deck and detached bank both preserve a different active destination")
	await capture("收起踏板时隔岸无法落签")
	fold_map()
	use("hinge_west");use("quay_west");use("south_e");use("market_board")
	check(g.room=="hinge" and g.hero.x>g.board.EAST,"re-enter from the dye side with the board still raised")
	expand_map();click_world(far_bank);settle();fold_map()
	check(g.guide_target==g.Mark.ID and g.Mark.other_bank_exit(g)=="","east bank reachable from its own entrance")
	use("hinge_east")
	check(g.guided_spot().id=="market_board","in market the pin points to the east entrance")
	use("north_w")
	check(g.guided_spot().id=="south_w","street directs a closed east-bank pin towards market")
	use("to_quay");use("quay_board")
	check(g.guided_spot().id=="hinge_west" and g.Hints.pin_step(g).contains("绕过去"),"wrong bank leads back to the nearest exit to go around")
	use("hinge_west");use("quay_tea")
	choose_at("teaman","请茶伯到后渠扶绳")
	use("tea_quay");use("quay_board")
	use("board_helper");g._process(1.1);push_pin(true)
	check(g.guided_spot().id==g.Mark.ID,"opened deck removes the detour for the existing mark")
	expand_map();click_world(far_bank);settle()
	check(g.map_mark.get("p",Vector2.INF).distance_to(far_bank)<.002 and g.guide_target==g.Mark.ID,"same opposite bank accepts the pin when the wooden deck is physically secured")
	fold_map()
	var across:=draw_path(g.guided_spot())
	check(across.size()>1 and across[-1].distance_to(far_bank)<.002,"exact route respects the lowered board")
	walk(far_bank);g._process(.05)
	check(g.guide_target=="" and g.world.get("board_crossed",false),"walk across the real bridge to reach the local pin")
	use("hinge_east");use("market_court")
	var vat_foot:=Vector2(1272,480)
	expand_map();click_world(vat_foot);settle();fold_map()
	check(g.guide_target==g.Mark.ID and g.Mark.other_bank_exit(g)=="","courtyard mark on this side of the vat")
	use("court_market")
	check(g.guided_spot().id=="market_court","market points back to east side of closed court")
	use("up_front")
	check(g.guided_spot().id!="loft_court","upstairs path avoids the blocked side of the vat")
	use("loft_court")
	check(g.guided_spot().id=="court_loft","wrong side of the vat leads back to the stairs")
	use("yard_hem")
	check(g.Map.Court.layout(g.world)!=0 and g.guided_spot().id==g.Mark.ID,"lifting the cloth restores an actual route through the court")
	g.hush();g.writer.poll(true);await create_timer(.15).timeout;cleanup();await create_timer(.15).timeout
	print("LOCAL_MAP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"clicks":clicked,"keys":actions,"walk_px":roundi(meters)}))
	quit(0 if failures.is_empty() else 1)
