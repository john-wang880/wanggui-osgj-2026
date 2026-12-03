extends "res://tests/explore.gd"

var displayed:=0
var worst_update_us:=0

func draw_path(spot:Dictionary)->PackedVector2Array:
	var nav=g.minimap.walking_route
	for i in 1500:
		var t:=Time.get_ticks_usec()
		nav.update(g,spot)
		worst_update_us=maxi(worst_update_us,Time.get_ticks_usec()-t)
		if nav.built and nav.last_start!=Vector2.INF:break
	check(nav.built,"incremental grid finished")
	return nav.points.duplicate()

func verify(line:PackedVector2Array,spot:Dictionary)->float:
	check(line.size()>1,"plotted path to "+str(spot.id)+" in "+g.room)
	if line.size()<2:return 0
	check(line[0].distance_to(g.hero)<1,"path starts at the player")
	check(line[-1].distance_to(spot.p)<78,"path ends within actual interaction range")
	var nav=g.minimap.walking_route
	check(nav.can_use_here(g,line[-1],spot.p,spot.id),"end selects the intended object")
	var length:=0.0
	for i in range(1,line.size()):
		length+=line[i].distance_to(line[i-1])
		check(nav.clear_line(g,line[i-1],line[i]),"line stays on current floor in "+g.room)
	displayed+=1
	return length

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("guide-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	pick_place("gauge");verify(draw_path(g.guided_spot()),g.guided_spot())
	use("exit");pick_place("tea")
	var street:=draw_path(g.guided_spot());var span:=verify(street,g.guided_spot())
	check(span>730,"going east uses the bridge")
	g._process(.1);await capture("沿柳桥过河")
	var small_scale:float=g.minimap.factor
	var old_route:PackedVector2Array=g.minimap.trail.points.duplicate()
	key(KEY_M,true);g._process(.32)
	check(g.minimap.expanded and g.minimap.factor>small_scale*1.8,"held map shows the street in greater detail")
	check(g.minimap.trail.points!=old_route and g.minimap.trail.points[-1].distance_to(g.minimap.map_point(street[-1]))<1,"route line reprojects in the larger map")
	var start:Vector2=g.hero
	key(KEY_D,true);ticks(4);key(KEY_D,false)
	check(g.hero.distance_to(start)>3,"WASD remains active with map held")
	g._process(.016);await capture("长按地图看桥西岔口")
	key(KEY_M,false);g._process(.016)
	check(g.show_minimap and not g.minimap.expanded and is_equal_approx(g.minimap.factor,small_scale),"release returns to original map and scale")
	tap(KEY_M);key(KEY_M,true);g._process(.32)
	check(not g.show_minimap and g.minimap.expanded and g.minimap.pointer.visible,"can peek from a folded map")
	tap(KEY_ESCAPE);g._process(.016);key(KEY_M,false);tap(KEY_ESCAPE);g._process(.016)
	check(not g.minimap.expanded and not g.show_minimap and not g.minimap.pointer.visible,"pause cancels held map without changing the stored preference")
	tap(KEY_M);g._process(.016)
	g.enter("marsh",Vector2(398,479),2);pick_place("hide")
	var around:=verify(draw_path(g.guided_spot()),g.guided_spot());g._process(.1)
	check(g.Hints.first_leg(g,g.guided_spot()).contains("西"),"closed ramp says to walk west first despite destination to the east")
	await capture("浮桥收起时")
	choose_at("winch","收绳，放下浮桥跳板")
	var across:=verify(draw_path(g.guided_spot()),g.guided_spot());g._process(.1)
	check(around>across+180,"lowered pontoon shortens the route")
	check(g.Hints.first_leg(g,g.guided_spot()).contains("东"),"open ramp directions now point east")
	await capture("浮桥放下后")
	tap(KEY_M);g._process(.1);check(not g.minimap.trail.visible and not g.minimap.pin.visible,"M folds both trail and marker")
	tap(KEY_M);g.enter("mill",Vector2(102,578),2)
	var blocked:=draw_path(g.local_spots.sheet);check(blocked.is_empty(),"closed service step gives no misleading line")
	choose_at("frame","把空框立到墙根干印处")
	verify(draw_path(g.local_spots.sheet),g.local_spots.sheet)
	pick_place("");g._process(.1);check(not g.minimap.trail.visible and g.minimap.walking_route.points.is_empty(),"free exploration clears the line")
	print("GUIDE_PATH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"routes":displayed,"around_pond":roundi(around),"across_pontoon":roundi(across),"max_update_us":worst_update_us}))
	g.hush();await create_timer(.3).timeout;cleanup();await create_timer(.2).timeout
	quit(0 if failures.is_empty() else 1)
