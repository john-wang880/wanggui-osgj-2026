extends RefCounted

const BENCH=Vector2(303,709)
const TABLE=Vector2(552,511)
const TABLE_FEET=Rect2(499,476,103,35)
const BENCH_FEET=Rect2(282,690,42,20)

# Older slots could stop on the boards where the furniture now stands.
static func clear_foot(g,foot:Vector2)->Vector2:
	for box:Rect2 in [TABLE_FEET,BENCH_FEET]:
		if not box.has_point(foot):continue
		var candidates:=[Vector2(foot.x,box.end.y+4),Vector2(foot.x,box.position.y-4),
			Vector2(box.position.x-4,foot.y),Vector2(box.end.x+4,foot.y)]
		var spots:Array=g.Map.objects("home",g.world)
		var nearest:Vector2=g.Map.SPAWN.home
		var distance:=INF
		for p:Vector2 in candidates:
			if not g.Map.on_floor("home",p,g.world):continue
			if spots.any(func(b):return b.person and p.distance_squared_to(b.p)<25*25):continue
			if p.distance_squared_to(foot)<distance:
				nearest=p;distance=p.distance_squared_to(foot)
		return nearest
	return foot

static func where(world:Dictionary)->String:
	if world.get("father_home",false):return "table"
	return world.get("rice_place","bench")

static func handle(g,id:String)->bool:
	var place:=where(g.world)
	if id=="rice_bench":
		if place=="bench":
			g.world["rice_place"]="hand"
			g.alert("碗底沾着一滴洗碗水。")
		elif place=="hand":
			g.world.erase("rice_place")
			g.alert("饭碗稳稳落在矮凳上。")
		else:return false
	elif id=="chair" and place=="hand":
		g.world["rice_place"]="table"
		g.fact("rice_saved")
		# The empty bench is the only hotspot that disappears. Keep the room and its residents.
		g.hotspots.erase(g.local_spots["rice_bench"])
		g.local_spots.erase("rice_bench")
		g.alert("阿澄把碗扣好，筷尖朝里。")
	else:return false
	g.persist()
	return true
