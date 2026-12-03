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
var target:=""
var target_point:=Vector2.INF
var points:=PackedVector2Array()
var last_start:=Vector2.INF
var revision:=0
var built:=false
var direct:=false

func clear_route()->void:
	target="";last_start=Vector2.INF;direct=false
	if not points.is_empty():points.clear();revision+=1

func configure(g)->void:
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
	if area==g.room and layout==key:return
	area=g.room;layout=key;clear_route()
	var extent:Vector2=g.Map.SIZE[area]
	columns=ceili(extent.x/CELL);rows=ceili(extent.y/CELL)
	grid.region=Rect2i(0,0,columns,rows);grid.cell_size=Vector2(CELL,CELL)
	grid.offset=Vector2(CELL*.5,CELL*.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update();next_cell=0;built=false
	components.resize(columns*rows);components.fill(-1)
	people.clear()
	for b in g.hotspots:
		if b.person and not (b.id=="father" and g.walking_with_father()):people.append(b.p)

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
		var other:=p.distance_squared_to(item.p)
		if item.person and other<22*22:return false
		if item.id!=id and other<range_sq:return false
	return true

func clear_line(g,a:Vector2,b:Vector2,step:=6.0)->bool:
	var samples:=maxi(1,ceili(a.distance_to(b)/step))
	for i in range(1,samples+1):
		if not foot_ok(g,a.lerp(b,float(i)/samples)):return false
	return true

# Both the pointer and the display use the same clear links between the exact
# world coordinates and the navigation grid. Testing a point never clears the
# route currently on screen.
func can_reach_foot(g,foot:Vector2)->bool:
	if not built or area!=g.room or not foot_ok(g,foot):return false
	var starts:=free_cells(g,g.hero,29)
	if starts.is_empty():return false
	var group:=connected_root(starts[0].y*columns+starts[0].x)
	for cell in free_cells(g,foot,29):
		if connected_root(cell.y*columns+cell.x)==group:return true
	return false

func solve(g,b:Dictionary)->void:
	last_start=g.hero
	var starts:=free_cells(g,g.hero,29)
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
			out.append(g.hero)
			var anchor:Vector2=g.hero
			for i in range(1,turns.size()):
				if not clear_line(g,anchor,turns[i]):
					if out[-1]!=turns[i-1]:out.append(turns[i-1])
					anchor=turns[i-1]
			if out[-1]!=turns[-1]:out.append(turns[-1])
			if exact and out[-1]!=b.p:out.append(b.p)
			break
	points=out;revision+=1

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
	if id==g.Mark.ID and g.map_mark.get("from_map",false) and (changed or direct):
		if direct and g.hero.distance_squared_to(last_start)<16.0:return
		if clear_line(g,g.hero,b.p,2.0):
			direct=true;last_start=g.hero
			points=PackedVector2Array([g.hero,b.p]);revision+=1
			return
		if direct:
			direct=false;points.clear();revision+=1;last_start=Vector2.INF
	if not built:return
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
	else:solve(g,b)
