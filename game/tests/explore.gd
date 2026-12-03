extends "res://tests/route.gd"
func pick_place(id:String)->void:
	tap(KEY_G)
	check(g.screen=="journal" and g.journal_page==1,"G opens route chart")
	var entries:Array=g.Guide.choices(g)
	for i in entries.size():
		if entries[g.chart_index]==id:break
		tap(KEY_S)
	tap(KEY_E);check(g.guide_target==id and g.screen=="walk","pin selected destination "+id)

func floor_sample(area:String)->int:
	var size:Vector2=g.Map.SIZE[area]
	var grid:=AStarGrid2D.new()
	grid.region=Rect2i(0,0,ceili(size.x/12),ceili(size.y/12));grid.update()
	var flags:={"gate_open":true,"gangway":true,"cat_home":true,"frame_dry":true,"clipped":true,"span":true,"slope":true}
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var v:=Vector2i(x,y);grid.set_point_solid(v,not g.Map.on_floor(area,Vector2(v)*12,flags))
	var start:=Vector2i((g.Map.SPAWN[area]/12).round())
	var todo:Array[Vector2i]=[start]
	var seen:Dictionary={start:true}
	var i:=0
	while i<todo.size():
		var at:=todo[i];i+=1
		for offset:Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var v:=at+offset
			if grid.region.has_point(v) and not grid.is_point_solid(v) and not seen.has(v):
				todo.append(v);seen[v]=true
	return seen.size()

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("explore-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	pick_place("gauge");check(g.guided_spot().id=="exit","directions start at home door")
	use("exit");check(g.guided_spot().id=="south_w","west bank wayfinding")
	use("south_w");check(g.room=="market" and g.can_stand(g.hero),"southern west entrance")
	choose_at("dyer","翻一下晾布");check(g.notes.has("dye") and g.world.get("dyeturn",false),"dyer's mark revealed")
	if walk(Vector2(744,420)):await capture("南市桥埠")
	choose_at("gauge","蹲下比一比水线")
	g._process(.1);check(g.guide_target=="" and g.notes.has("gauge") and not g.notes.has("tidepair"),"arrival and independent observation")
	use("north_e");check(g.room=="street" and g.hero.x>940,"alternate west to east crossing")
	use("south_e");use("reed_e");check(g.room=="marsh" and g.can_stand(g.hero),"east reed path")
	check(not g.can_stand(Vector2(459,484)) and not g.can_stand(Vector2(738,620)),"folded ramp blocks water gap")
	choose_at("blind","靠着棚柱静静看水面");g._process(1.1)
	await capture("芦湾听鸟棚");observe_first_egret();check(g.notes.has("egret"),"egret flight completed")
	choose_at("reeds","拨开芦根看水痕");check(g.notes.has("tidepair"),"two independent readings joined")
	choose_at("net","翻看网眼")
	choose_at("winch","收绳，放下浮桥跳板")
	check(g.can_stand(Vector2(459,484)) and not g.can_stand(Vector2(738,620)),"ramp only opens intended water crossing")
	if walk(Vector2(732,483)):await capture("芦湾浮桥")
	cleanup();spawn();tap(KEY_ENTER)
	check(g.room=="marsh" and g.world.get("gangway",false) and g.notes.has("tidepair") and g.can_stand(g.hero),"saved on floating bridge")
	use("quay_w");check(g.room=="market","west reed return")
	use("reed_w");choose_at("wallgate","解下绳扣，推开堡门");choose_at("wallgate","穿过沿墙小门")
	check(g.room=="alley" and not g.world.hook and not g.world.lamp and not g.world.gate_open,"early access to witness via embankment")
	choose_at("adu","问他从哪儿来")
	check(g.notes.has("report") and not g.notes.has("water"),"new order preserves evidence")
	pick_place("hide");check(g.guided_spot().id=="reedgate","open towpath used as return route")
	choose_at("reedgate","穿过沿墙小门");choose_at("wallgate","穿过沿墙小门")
	use("gateback");check(g.world.gate_open and g.notes.has("insidebar") and not g.notes.has("gate"),"opened from inside with honest journal")
	use("gateback");check(g.room=="street","exit to east street")
	use("tea");choose_at("teaman","说起两处水痕");check(g.told.get("tea_tide",false),"observation produces new tea conversation")
	tap(KEY_G);await capture("水乡路线图");tap(KEY_G)
	var cells:Dictionary={}
	for id in g.Map.NAMES:cells[id]=floor_sample(id)
	print("EXPLORATION_RESULT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"walk_px":roundi(meters),"keys":actions,"reachable_12px_cells":cells}))
	g.hush();await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout;quit(0 if failures.is_empty() else 1)

