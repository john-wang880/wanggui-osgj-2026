extends SceneTree
# Route finding belongs exclusively to the test. The player build receives ordinary keyboard input.
var g
var dest:String
var failures:Array=[]
var meters:=0.0
var actions:=0
var here:=""
var chapter_file:String
var sized:bool=false
func _initialize()->void: call_deferred("run")
func spawn()->void:
	g=load("res://main.tscn").instantiate()
	g.save_path=chapter_file
	root.add_child(g)
	g.set_physics_process(false)
func key(code:Key,down:bool)->void:
	var event:=InputEventKey.new();event.keycode=code;event.physical_keycode=code;event.pressed=down
	Input.parse_input_event(event);Input.flush_buffered_events()
func tap(code:Key)->void:key(code,true);key(code,false);actions+=1
func check(ok:bool,message:String)->void:
	if not ok:
		failures.append(message)
		push_error("WALK QA "+message)
func move_to_point(target:Vector2)->bool:
	for axis in 2:
		var delta:float=target[axis]-g.hero[axis]
		if absf(delta)<.02:continue
		var code:Key=(KEY_D if delta>0 else KEY_A) if axis==0 else (KEY_S if delta>0 else KEY_W)
		key(code,true)
		for t in 90:
			var gap:float=absf(target[axis]-g.hero[axis])
			if gap<.02:break
			var before:Vector2=g.hero
			g._physics_process(minf(1.0/60.0,gap/g.SPEED))
			meters+=before.distance_to(g.hero)
			if g.room!=here or before.distance_to(g.hero)<.01:break
		key(code,false)
	return g.hero.distance_to(target)<1.0
func walk(target:Vector2,id:String="")->bool:
	here=g.room
	var grid:=AStarGrid2D.new()
	var dim:Vector2=g.Map.SIZE[here]
	grid.region=Rect2i(0,0,ceili(dim.x/12),ceili(dim.y/12))
	grid.cell_size=Vector2(12,12);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
	var start:=Vector2i((g.hero/12.0).round())
	var ends:Array=[]
	for y in grid.region.size.y:
		for x in grid.region.size.x:
			var cell:=Vector2i(x,y)
			var p:=Vector2(cell)*12
			if not (g.can_stand(p) and g.can_stand(p+Vector2(6,0)) and g.can_stand(p-Vector2(6,0)) and g.can_stand(p+Vector2(0,6)) and g.can_stand(p-Vector2(0,6))):
				grid.set_point_solid(cell);continue
			if p.distance_to(target)>(56.0 if id!="" else 10.0):continue
			if id in ["tea","home"] and p.y<420:continue
			if id=="exit" and p.y>946:continue
			if id!="":
				var match_id:=""
				var dist:=INF
				for b in g.hotspots:
					if p.distance_to(b.p)<dist:dist=p.distance_to(b.p);match_id=b.id
				if id!=match_id:continue
			ends.append(cell)
	ends.sort_custom(func(a,b):return (Vector2(a)*12).distance_to(target)<(Vector2(b)*12).distance_to(target))
	if grid.is_point_solid(start):
		for delta in [Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT]:
			if not grid.is_point_solid(start+delta):start+=delta;break
	for finish in ends:
		var points:=grid.get_point_path(start,finish)
		if points.is_empty():continue
		for p in points:
			if not move_to_point(p):
				check(false,"collision on the route to "+id+" at "+str(g.hero)+" goal "+str(p));return false
		return true
	check(false,"no path in "+here+" to "+id+" target "+str(target));return false
func approach(id:String)->bool:
	for b in g.hotspots:
		if b.id==id:
			if not walk(b.p,id):return false
			check(g.closest().get("id","")==id,"focus "+id)
			return failures.is_empty()
	check(false,"no such object "+id);return false
func finish_talk()->void:
	for i in 8:
		if g.screen!="talk":return
		tap(KEY_E)
	check(false,"dialogue did not close")
func use(id:String)->void:
	if not failures.is_empty() or not approach(id):return
	tap(KEY_E)
	finish_talk()
func ticks(n:int)->void:
	for i in n:g._physics_process(1.0/60)

