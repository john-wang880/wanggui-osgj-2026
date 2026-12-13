extends SceneTree

# Exercise the normal physics loop with silent oars and no disk writes.
var world := {}
var misses := []
var accepted := []

func play_foley(_audio):pass
func persist():pass

func run_leg(b,origin:Vector2,angle:float,goal:Vector2,p:Vector2,dt:float) -> int:
	b.pos = origin
	b.bearing = angle
	b.pulse = 1.
	b.velocity = Vector2.ZERO
	b.oar_time = 0.
	var turn = b.atlas.bend
	turn.adjust(b,goal,p)
	if not turn.clear_path:return 0
	turn.start(b)
	for i in ceili(30./dt):
		b.update(self,dt)
		if b.anchored: break
	if not b.anchored or b.pos!=goal or b.course.pinned or b.aim.is_finite():
		misses.append([origin,p,b.pos])
	return 1

func _initialize():
	var b = preload("res://river_skiff.gd").new()
	b.inside_reach = true
	for outward in [true,false]:
		var origin:Vector2 = Vector2(134,378) if outward else b.Reach.LADDER
		var goal:Vector2 = b.Reach.LADDER if outward else b.gate()
		var angle := 1.14 if outward else -1.95
		var count := 0
		for x in range(40,900,20):
			for y in range(87,435,20):
				count+=run_leg(b,origin,angle,goal,Vector2(x,y),.05 if count%2==0 else .033)
		accepted.append(count)
	var ok:bool=misses.is_empty() and accepted.min()>=270
	print("SKIFF_CURRENT ",JSON.stringify({"passed":ok,"both_ways":accepted,"misses":misses.slice(0,5)}))
	quit(0 if ok else 1)
