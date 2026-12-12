extends RefCounted

# The local chart shares the game's foot-level collision. Sampling is spread across
# frames and runs only while the player has pinned a destination.
const CELL:=14
const BUILD_US:=850
const MAX_APPROACH:=72.0
const CLEARANCE:=2.5
var area:=""
var layout:=-1
var grid:=AStarGrid2D.new()
var next_cell:=0
var columns:=0
var rows:=0
var components:=PackedInt32Array()
var people:=PackedVector2Array()
var people_source:Array=[]
var skipping:=""
var links:=preload("res://walkable_links.gd").new()
var target:=""
var target_point:=Vector2.INF
var points:=PackedVector2Array()
var last_start:=Vector2.INF
var revision:=0
var built:=false
var direct:=false
var short_route:=false

func clear_route()->void:
	target="";last_start=Vector2.INF;direct=false;short_route=false
	if not points.is_empty():points.clear();revision+=1

func configure(g,omit_person:="")->void:
	var key:=0
	match g.room:
		"court":key=g.Map.Court.layout(g.world)
		"hinge":key=int(g.board.locked(g.world)) | (int(g.board.helping(g.world))<<1)
		"tea":key=int(g.board.helping(g.world))
		"shed":key=int(g.world.get("shed_net_up",false))
		"loft":key=int(g.world.get("measure_parked",false))
		"street":key=int(g.world.get("gate_open",false)) | (int(g.world.get("cat_home",false))<<1)
		"marsh":key=int(g.world.get("gangway",false))
		"mill":key=int(g.world.get("frame_dry",false)) | (int(g.world.get("span",true))<<1) | (int(g.world.get("slope",true))<<2) | (int(g.world.get("clipped",false))<<3)
	key|=int(g.world.get("crew",false))<<4 | int(g.world.get("rescued",false))<<5 | int(g.world.get("father_home",false))<<6 | int(g.world.get("walking_home",false))<<7
	if g.room in ["street","tea"]:
		key|=int(g.world.get("sketch_site","")=="board_west")<<8 | int(g.world.get("sketch_site","")=="board_tea")<<9
	if area==g.room and layout==key and skipping==omit_person and is_same(people_source,g.hotspots):return
	skipping=omit_person
	var current_people:=PackedVector2Array()
	for b in g.hotspots:
		if not b.person or b.id==omit_person:continue
		if b.id=="father" and g.walking_with_father():continue
		if b.id=="mother" and g.mother_walk.hand.lets_pass(g):continue
		current_people.append(b.p)
	people_source=g.hotspots
	if area==g.room and layout==key and current_people==people:return
	people=current_people
	area=g.room;layout=key;clear_route()
	links.configure(g)
	var extent:Vector2=g.Map.SIZE[area]
	columns=ceili(extent.x/CELL);rows=ceili(extent.y/CELL)
	grid.region=Rect2i(0,0,columns,rows);grid.cell_size=Vector2(CELL,CELL)
	grid.offset=Vector2(CELL*.5,CELL*.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update();next_cell=0;built=false
	components.resize(columns*rows);components.fill(-1)

func foot_ok(g,p:Vector2)->bool:
	if not g.Map.on_floor(area,p,g.world):return false
	for person in people:
		if p.distance_squared_to(person)<21*21:return false
	return true

func connected_root(i:int)->int:
	while components[i]!=i:
		components[i]=components[components[i]]
		i=components[i]
	return i

func link_cell(i:int,x:int)->void:
	var left:=connected_root(i-1) if x>0 and components[i-1]>=0 else -1
	var up:=connected_root(i-columns) if i>=columns and components[i-columns]>=0 else -1
	components[i]=left if left>=0 else (up if up>=0 else i)
	if left>=0 and up>=0 and left!=up:components[up]=left

func fill_slice(g)->void:
	var until:=Time.get_ticks_usec()+BUILD_US
	while next_cell<columns*rows:
		var id:=Vector2i(next_cell%columns,floori(float(next_cell)/columns))
		var p:=grid.get_point_position(id)
		var usable:=foot_ok(g,p) and foot_ok(g,p+Vector2(CLEARANCE,0)) and foot_ok(g,p-Vector2(CLEARANCE,0)) and foot_ok(g,p+Vector2(0,CLEARANCE)) and foot_ok(g,p-Vector2(0,CLEARANCE))
		grid.set_point_solid(id,not usable)
		if usable:link_cell(next_cell,id.x)
		next_cell+=1
		if next_cell%24==0 and Time.get_ticks_usec()>=until:return
	built=true

func free_cells(g,at:Vector2,radius:float,object_id:String="")->Array[Vector2i]:
	var centre:=Vector2i((at/float(CELL)).floor())
	var reach:=ceili(radius/CELL)
	var result:Array[Vector2i]=[]
	for y in range(centre.y-reach,centre.y+reach+1):
		for x in range(centre.x-reach,centre.x+reach+1):
			var id:=Vector2i(x,y)
			if not grid.region.has_point(id) or grid.is_point_solid(id):continue
			var p:=grid.get_point_position(id)
			if p.distance_squared_to(at)>radius*radius:continue
			if object_id.is_empty():
				if not clear_line(g,at,p):continue
			elif not can_use_here(g,p,at,object_id):continue
			result.append(id)
	result.sort_custom(func(a,b):return grid.get_point_position(a).distance_squared_to(at)<grid.get_point_position(b).distance_squared_to(at))
	return result

func can_use_here(g,p:Vector2,at:Vector2,id:String)->bool:
	var range_sq:=p.distance_squared_to(at)
	for item in g.hotspots:
		if item.id=="father" and g.walking_with_father():continue
		if item.id=="mother" and id!="mother" and g.mother_walk.hand.lets_pass(g):continue
		var other:=p.distance_squared_to(item.p)
		if item.person and other<22*22:return false
		if item.id!=id and other<range_sq:return false
	return true

func clear_line(g,a:Vector2,b:Vector2,_step:=6.0)->bool:
	return links.clear(g,a,b,people)

# Both the pointer and the display use the same clear links between the exact
# world coordinates and the navigation grid. Testing a point never clears the
# route currently on screen.
func can_reach_foot(g,foot:Vector2)->bool:
	return not find_path(g,{"id":g.Mark.ID,"p":foot}).is_empty() if area==g.room else false

func find_path(g,b:Dictionary,origin:=Vector2.INF)->PackedVector2Array:
	if not built:return PackedVector2Array()
	if not origin.is_finite():origin=g.hero
	var starts:=free_cells(g,origin,29)
	var exact:bool=b.id==g.Mark.ID
	var ends:Array[Vector2i]=[]
	if exact:
		if foot_ok(g,b.p):ends=free_cells(g,b.p,29)
	else:ends=free_cells(g,b.p,MAX_APPROACH,b.id)
	var out:=PackedVector2Array()
	if not starts.is_empty() and not ends.is_empty():
		var start:Vector2i=starts[0]
		var group:=connected_root(start.y*columns+start.x)
		# Doors on either bank may border disconnected islands. Try distinct
		# approach cells until we find one the player can actually reach.
		for cell in ends:
			if connected_root(cell.y*columns+cell.x)!=group:continue
			var path:=grid.get_point_path(start,cell)
			if path.is_empty():continue
			var turns:=PackedVector2Array([path[0]])
			for i in range(1,path.size()-1):
				if path[i]-path[i-1]!=path[i+1]-path[i]:turns.append(path[i])
			if turns[-1]!=path[-1]:turns.append(path[-1])
			out.append(origin)
			var anchor:Vector2=origin
			for i in range(1,turns.size()):
				if not clear_line(g,anchor,turns[i]):
					if out[-1]!=turns[i-1]:out.append(turns[i-1])
					anchor=turns[i-1]
			if out[-1]!=turns[-1]:out.append(turns[-1])
			if exact and out[-1]!=b.p:out.append(b.p)
			if valid_path(g,out):return out
			# A sharp corner of a blocker may graze a diagonal grid edge. Keep
			# the full chain if its transitions work, or try another approach.
			out=PackedVector2Array([origin])
			out.append_array(path)
			if exact:out.append(b.p)
			if valid_path(g,out):return out
			out.clear()
	return out

func valid_path(g,path:PackedVector2Array)->bool:
	for i in range(1,path.size()):
		if not clear_line(g,path[i-1],path[i]):return false
	return not path.is_empty()

func solve(g,b:Dictionary)->void:
	last_start=g.hero;short_route=false;direct=false
	points=find_path(g,b);revision+=1

func use_mark_path(id:String,path:PackedVector2Array,is_short:bool)->void:
	points=path
	target=id;target_point=points[-1];last_start=points[0]
	direct=is_short and points.size()==2;short_route=is_short;revision+=1

# The two front doors share a straight lane across Willow Bridge. Try
# actual foot-level links while the more expensive grid is still filling.
func early_path(g, b: Dictionary) -> PackedVector2Array:
	# Nearby people have a clear approach on the same bank surprisingly
	# often. Check both the footpath and the remaining reach before offering it.
	if b.get("person", false) and g.hero.distance_squared_to(b.p) < 480 * 480:
		# Stand beside the speaker when possible so the two faces stay visible.
		var side: Vector2 = b.p + Vector2(-48 if g.hero.x < b.p.x else 48, 0)
		for foot: Vector2 in [side, b.p.move_toward(g.hero, 32)]:
			if not can_use_here(g, foot, b.p, b.id) or not clear_line(g, foot, b.p.move_toward(foot, 23)): continue
			if clear_line(g, g.hero, foot): return PackedVector2Array([g.hero, foot])
	# A nearby prop often has a clear approach before the whole bank has
	# been sampled. Check interaction priority as well as floor and people.
	if not b.get("person",false) and g.hero.distance_squared_to(b.p) < 310*310:
		for distance in [27., 12., 0.]:
			var spot: Vector2 = b.p.move_toward(g.hero,distance)
			if not can_use_here(g,spot,b.p,b.id) or not foot_ok(g,spot): continue
			if clear_line(g,g.hero,spot): return PackedVector2Array([g.hero,spot])
	# The three western walks share the paved lane between the net
	# shed and the bridge. Check each segment against today's floor and
	# passers-by, and leave the grid as fallback for an obstructed corner.
	if g.room=="street" and b.id in ["scoop_post","into_shed","rack"] and g.hero.x<580:
		for distance in [25.,0.]:
			var landing:Vector2=b.p.move_toward(g.hero,distance)
			if not can_use_here(g,landing,b.p,b.id) or not foot_ok(g,landing):continue
			var fast:=links.short_path(g,g.hero,landing,people)
			if not fast.is_empty():return fast
			var lane:=PackedVector2Array([g.hero,Vector2(498,543),landing])
			if valid_path(g,lane):return lane
	if g.room=="shed" and b.id=="shed_table":
		# Go up the west steps before heading across the back of the pool.
		var landing:Vector2=b.p+Vector2(0,38)
		var lane:=PackedVector2Array([g.hero,Vector2(126,389),landing])
		if can_use_here(g,landing,b.p,b.id) and valid_path(g,lane):return lane
	if g.room in ["home", "tea"]:
		var foot: Vector2 = b.p.move_toward(g.hero, 46)
		if can_use_here(g, foot, b.p, b.id) and clear_line(g, g.hero, foot):
			return PackedVector2Array([g.hero, foot])
	if g.room == "street" and b.id in ["tea", "home"]:
		var foot: Vector2 = b.p + Vector2(0, 48)
		var bridge: Vector2 = g.local_spots.bridge.p
		if not can_use_here(g, foot, b.p, b.id): return PackedVector2Array()
		if clear_line(g, g.hero, foot): return PackedVector2Array([g.hero, foot])
		var lane := PackedVector2Array([g.hero, Vector2(g.hero.x, bridge.y), Vector2(foot.x, bridge.y), foot])
		if valid_path(g, lane): return lane
	return PackedVector2Array()

func update(g,b:Dictionary)->void:
	if b.is_empty():
		if target!="":clear_route()
		return
	configure(g)
	var id:String=b.id
	var changed:bool=id!=target or target_point!=b.p
	if changed:
		clear_route();target=id;target_point=b.p
	if not built:fill_slice(g)
	if id==g.Mark.ID and g.map_mark.get("from_map",false) and (changed or short_route):
		if short_route:
			if g.hero==last_start:return
			# Join the furthest remaining corner that can still be walked to.
			for i in range(points.size()-1,0,-1):
				if links.clear(g,g.hero,points[i],people):
					var joined:=points.slice(i-1)
					joined[0]=g.hero
					use_mark_path(id,joined,true)
					return
		var found:=links.short_path(g,g.hero,b.p,people)
		if not found.is_empty():
			use_mark_path(id,found,true)
			return
		if short_route:
			short_route=false;direct=false;points.clear();revision+=1;last_start=Vector2.INF
	if changed and not built and id != g.Mark.ID:
		points = early_path(g, b)
		if not points.is_empty():
			last_start = g.hero
			revision += 1
	if not built and points.is_empty(): return
	if last_start==Vector2.INF:
		solve(g,b);return
	if g.hero.distance_squared_to(last_start)<20*20:return
	if points.size()<2:
		if g.hero.distance_squared_to(last_start)>48*48:solve(g,b)
		return
	# Trim corners already reached and keep the first segment attached to the
	# player. An actual detour triggers a fresh route.
	while points.size()>2 and g.hero.distance_squared_to(points[1])<22*22:
		points.remove_at(0)
	if Geometry2D.get_closest_point_to_segment(g.hero,points[0],points[1]).distance_squared_to(g.hero)<24*24 and clear_line(g,g.hero,points[1]):
		points[0]=g.hero;last_start=g.hero;revision+=1
	elif built: solve(g,b)
	else:
		points.clear()
		last_start = Vector2.INF
		revision += 1
