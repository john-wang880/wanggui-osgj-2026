extends Node2D
const Names:=preload("res://map_names.gd")
const Ink := preload("res://local_map_ink.gd")
var reading_map := false
var fold := preload("res://local_map_fold.gd").new()
const Places=preload("res://places.gd")
const FONT=preload("res://assets/NotoSansSC-Regular.otf")
const PAPER=preload("res://assets/route_paper.webp")
const SIZE=Vector2(168,97)
const MAP_AREA=Rect2(9,28,150,60)
const OPEN_SIZE=Vector2(504,300)
const OPEN_AREA=Rect2(24,53,456,183)
const HOLD_SECONDS:=0.30
const INK=Color("#122f2a85")
const WATER=Color("#aab9a1b8")
const PATH_COLOR=Color("#f4d49a63")
const GOLD=Color("#ad5438")
const TEXT=Color("#393b30")
const JADE := Color("#123333ef")
const CREAM := Color("#ffebc1")
const BOUNDS={
	"court":Rect2(35,315,1460,505),
	"hinge":Rect2(0,170,1536,677),
	"quay":Rect2(5,187,1523,565),
	"shed":Rect2(5,252,1523,547),
	"loft":Rect2(50,308,1436,490),
	"mill":Rect2(0,176,1470,628),
	"street":Rect2(10,340,1508,547),"home":Rect2(44,364,710,660),
	"tea":Rect2(45,366,695,660),"alley":Rect2(16,254,1496,632),
	"market":Rect2(0,0,1536,1024),"marsh":Rect2(0,0,1536,900)
}
# Each landmark is attached to the same hotspot as its physical door or landmark.
const LEGENDS={
	"court":{"court_loft":["楼梯",Vector2(-4,13)],"court_market":["南市",Vector2(-20,13)]},
	"hinge":{"hinge_west":["茶廊",Vector2(-3,13)],"hinge_east":["染坊",Vector2(-19,13)],"board_ring":["墙环",Vector2(-16,-4)],"board_pin":["销",Vector2(-12,13)]},
	"quay":{"quay_board":["渠",Vector2(-1,13)],"quay_gate":["巷",Vector2(-4,-3)],"quay_west":["水街",Vector2(1,14)],"quay_tea":["茶铺",Vector2(-18,-6)],"quay_bench":["内埠",Vector2(-15,14)]},
	"shed":{"shed_west":["西渡",Vector2(-3,14)],"shed_east":["南市",Vector2(-23,13)],"shed_table":["修网台",Vector2(-19,-5)]},
	"loft":{"down_front":["坊前梯",Vector2(0,12)],"down_back":["后梯",Vector2(-20,13)],"loft_window":["窗",Vector2(7,0)]},
	"mill":{"mill_exit":["后巷",Vector2(4,13)],"sheet":["纸槽",Vector2(5,7)],"lightstand":["灯",Vector2(-3,-7)],"prow":["埠",Vector2(7,6)]},
	"market":{"into_shed_back":["棚",Vector2(-13,0)],"up_front":["楼",Vector2(-18,2)],"up_back":["梯",Vector2(-17,3)],"dye_pass":["网棚",Vector2(-16,11)],"north_w":["西岸",Vector2(-28,1)],"north_e":["东岸",Vector2(6,3)],"reed_w":["芦湾",Vector2(-29,2)],"gauge":["尺",Vector2(8,0)]},
	"marsh":{"wallgate":["堡门",Vector2(-25,1)],"quay_w":["西埠",Vector2(-29,3)],"blind":["棚",Vector2(7,7)],"quay_e":["东埠",Vector2(4,3)]},
	"street":{"to_quay":["内埠",Vector2(-12,-5)],"into_shed":["棚",Vector2(0,14)],"net_pass":["网棚",Vector2(-1,14)],"south_w":["南市",Vector2(4,10)],"south_e":["南市",Vector2(4,10)],"home":["家",Vector2(-6,-7)],"bridge":["柳桥",Vector2(-11,-8)],"tea":["茶铺",Vector2(-11,-7)],"lamp":["西渡",Vector2(-26,14)],"gate":["巷",Vector2(-4,17)]},
	"home":{"exit":["水街",Vector2(9,3)]},
	"tea":{"tea_quay":["内埠",Vector2(-15,15)],"exit":["水街",Vector2(10,4)],"backdoor":["后巷",Vector2(-32,4)]},
	"alley":{"reedgate":["北堤",Vector2(-8,17)],"gateback":["东岸",Vector2(-6,18)],"bolt":["茶铺",Vector2(-12,-8)],"landing":["检修道",Vector2(-17,-8)]}
}
# The expanded map names fixed features a walker can recognise from the path.
const LOCAL_NAMES={
	"street":{"ferry_board":"招船板","rack":"借用台","lamp":"西渡低阶","inlet":"北渠","south_w":"南市西岸","south_e":"南市东岸","into_shed":"船娘棚屋"},
	"home":{"chair":"饭桌","exit":"水街"}, "tea":{"kettle":"茶炉","exit":"水街"},
	"market":{"dyer":"晾布架","swatch_table":"样桌","southbridge":"石桥","reed_e":"芦湾东口","reed_w":"芦湾西口"},
	"alley":{"tracks":"窄阶"}, "marsh":{"winch":"西桩","net":"晒网架"},
	"mill":{"frame":"晾纸架","longboard":"接台"}, "shed":{"shed_boat":"船池"},
	"loft":{"measure_cart":"量布案"}, "quay":{"quay_bench":"工作埠"},
	"hinge":{"board_post":"绳桩"}, "court":{"yard_hook0":"西墙钩","yard_hook1":"东墙钩"}
}
var g
var expanded:=false
var bank:=""
var cached_expanded:=false
var first_fold:=false
var map_key_down:=false
var map_key_time:=0.0
var room:=""
var legends:Array[Dictionary]=[]
var gate_open:=false
var shortcut:=false
var factor:=1.0
var offset:=Vector2.ZERO
var mark_sprite:=Line2D.new()
var pointer:=Polygon2D.new()
var arrow:=Polygon2D.new()
var picker:=preload("res://local_map_picker.gd").new()
var pencil:=preload("res://map_pencil.gd").new()
var aiming:=false
var last_feedback:=""
var last_can_go:=false
var cached_open:=true
var mill_state:int=-1
var ramp_open:=false
var tow_open:=false
var pin:=Polygon2D.new()
var walking_route:=preload("res://walking_route.gd").new()
var trail_edge:=Line2D.new()
var trail:=Line2D.new()
var trail_revision:=-1
# On open paper let the road pass behind the inked place names. The
# folded map keeps its cached print and its existing moving trail.
var preview_route:=preload("res://map_stitches.gd").new()
var lettering:=Node2D.new()
var printout := preload("res://map_print.gd").new()

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	position=Vector2(941-SIZE.x,14)
	add_child(printout)
	pointer.polygon=PackedVector2Array([Vector2(0,-8),Vector2(5.8,5.8),Vector2(0,3.4),Vector2(-5.8,5.8)])
	pointer.color=Color("#fff4d9");pointer.antialiased=true
	arrow.polygon=PackedVector2Array([Vector2(0,-5.5),Vector2(3.9,3.7),Vector2(0,1.8),Vector2(-3.9,3.7)])
	arrow.color=GOLD;arrow.antialiased=true
	pin.polygon=PackedVector2Array([Vector2(0,-5),Vector2(4,0),Vector2(0,5),Vector2(-4,0)])
	trail_edge.width=3.2;trail_edge.default_color=Color("#fff4db");trail_edge.antialiased=true
	trail_edge.joint_mode=Line2D.LINE_JOINT_ROUND;add_child(trail_edge)
	trail.width=1.55;trail.default_color=Color("#286753");trail.antialiased=true
	trail.joint_mode=Line2D.LINE_JOINT_ROUND;add_child(trail)
	add_child(preview_route)
	add_child(lettering)
	lettering.draw.connect(paint_names)
	lettering.visible=false
	pin.color=Color("#215e49");pin.antialiased=true;add_child(pin)
	mark_sprite.width=1.7;mark_sprite.default_color=GOLD;mark_sprite.antialiased=true
	mark_sprite.points=PackedVector2Array([Vector2(-3,-4),Vector2(3,4),Vector2.ZERO,Vector2(-3,4),Vector2(3,-4)])
	add_child(mark_sprite);add_child(pointer);pointer.add_child(arrow)
	pencil.visible=false
	add_child(pencil)

func map_point(world_point:Vector2)->Vector2:
	return offset+world_point*factor

func paper_rect() -> Rect2:
	if cached_expanded:
		return Rect2(11,41,OPEN_SIZE.x-22,207)
	return Rect2(Vector2(6,26),SIZE-Vector2(12,32))

func try_place(at:Vector2) -> bool:
	if not (expanded and cached_expanded and g.screen=="walk" and room==g.room):
		return false
	if not paper_rect().has_point(at):
		return false
	pencil.position=at
	pencil.visible=true
	picker.choose(g,(at-offset)/factor)
	return true

func aim_step(direction:Vector2,amount:float) -> void:
	if not fold.focused.is_empty() and not direction.is_zero_approx():
		fold.focused=""
		pencil.visible=true
		queue_redraw()
	var allowed:=paper_rect().grow(-1)
	pencil.position=(pencil.position+direction*amount).clamp(allowed.position,allowed.end)

func route_input(event:InputEvent) -> bool:
	if not (expanded and cached_expanded and g.screen=="walk"):
		return false
	if not event is InputEventKey:
		return false
	var key:Key=event.physical_keycode if event.physical_keycode!=KEY_NONE else event.keycode
	if key==KEY_TAB:
		if event.pressed and not event.echo:
			fold.focused=""
			aiming=not aiming
			pencil.visible=aiming
			if aiming:
				pencil.position=map_point(g.hero)
				aim_step(Vector2.ZERO,0)
			picker.feedback=""
			queue_redraw()
		return true
	if not aiming:return false
	if key in [KEY_J,KEY_K]:
		if event.pressed and not event.echo:fold.cycle(self,1 if key==KEY_K else -1)
		return true
	if key in [KEY_W,KEY_UP,KEY_A,KEY_LEFT,KEY_S,KEY_DOWN,KEY_D,KEY_RIGHT]:
		if event.pressed and not event.echo:
			var dir:=Vector2.DOWN
			match key:
				KEY_A,KEY_LEFT:dir=Vector2.LEFT
				KEY_D,KEY_RIGHT:dir=Vector2.RIGHT
				KEY_W,KEY_UP:dir=Vector2.UP
			aim_step(dir,2)
		return true
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]:
		if key==KEY_E and not event.pressed:return false
		if event.pressed and not event.echo:
			if g.local_spots.has(fold.focused):fold.select(self,fold.focused)
			else:try_place(pencil.position)
		return true
	if key==KEY_ESCAPE:
		if event.pressed and not event.echo:
			aiming=false;pencil.visible=false;queue_redraw()
		return true
	return false

func cancel_map_key()->void:
	fold.reset()
	aiming=false
	pencil.visible=false
	map_key_down=false
	map_key_time=0.0
	expanded=false

func map_key(pressed:bool)->void:
	if pressed:
		if g.screen=="walk" and not map_key_down:
			map_key_down=true
			picker.rejected=false
			picker.feedback=""
			map_key_time=0.0
		return
	if map_key_down and not expanded and g.screen=="walk":
		g.show_minimap=not g.show_minimap
		fold.keep_open=g.show_minimap
		g.persist()
		g.renderer.queue_redraw()
	cancel_map_key()

func sync(delta:=0.0)->void:
	if g.screen!="walk":
		if g.screen=="title":fold.keep_open=false;fold.still_time=0.
		cancel_map_key()
	elif map_key_down and not expanded:
		map_key_time+=delta
		expanded=map_key_time>=HOLD_SECONDS
	visible=g.screen=="walk" or g.warming_first_room
	if not visible:
		if picker.pending:picker.tick(g,false)
		return
	if room!=g.room:
		aiming=false;pencil.visible=false;fold.dragging=false;fold.focused=""
		picker.rejected=false;picker.feedback=""
	# Leave space for the first meal and a drawing held up to the scene.
	# Pinned routes and pencil marks always keep their real map coordinates.
	var drawing:bool=g.room in ["home","street","tea"] and g.wayslip.available(g) and g.wayslip.opened(g)
	var free:bool=g.guide_target.is_empty() and g.map_mark.get("room","")!=g.room and g.scene_walk.pin_id.is_empty()
	var first:bool=((g.show_first_steps and g.room=="home") or drawing) and free
	if fold.at_rest(self,delta,free and not first):first=true
	var open:bool=(g.show_minimap and not first) or expanded or fold.on_trip(g)
	var folded:bool=first and g.show_minimap and not open
	if folded!=first_fold:
		first_fold=folded
		g.renderer.queue_redraw()
		queue_redraw()
	var state:=int(g.world.get("frame_dry",false)) | (int(g.world.get("span",true))<<1) | (int(g.world.get("slope",true))<<2) | (int(g.world.get("clipped",false))<<3) | (int(g.world.get("cat_home",false))<<4) | (int(g.world.get("measure_parked",false))<<5) | (int(g.world.get("shed_net_up",false))<<6) | (int(g.world.get("quay_unlatched",false))<<7) | (int(Places.Hinge.locked(g.world))<<8) | (Places.Court.layout(g.world)<<9 if g.room=="court" else 0)
	var changed := false
	if expanded!=cached_expanded or room!=g.room or mill_state!=state or gate_open!=g.world.gate_open or shortcut!=g.world.shortcut or cached_open!=open or ramp_open!=bool(g.world.get("gangway",false)) or tow_open!=bool(g.world.get("towpath",false)):
		mill_state=state
		tow_open=g.world.get("towpath",false)
		ramp_open=g.world.get("gangway",false)
		room=g.room;gate_open=g.world.gate_open;shortcut=g.world.shortcut;cached_open=open
		cached_expanded=expanded
		lettering.visible=expanded
		position=Vector2(941-OPEN_SIZE.x,14) if expanded else Vector2(941-SIZE.x,14)
		var area:=OPEN_AREA if expanded else MAP_AREA
		var extent:Rect2=BOUNDS[room]
		factor=minf(area.size.x/extent.size.x,area.size.y/extent.size.y)
		offset=area.get_center()-extent.get_center()*factor
		# Keep names fixed as the player moves, even when a route is redrawn.
		legends.clear()
		if open:legends=Names.layout(self)
		trail_revision=-1
		changed=true
		queue_redraw()
	# The title belongs to the paper during a stroll. Changing banks
	# refreshes the same cached print, without redrawing it on each step.
	var name_:String=g.renderer.place_title() if room=="street" and (open or first_fold) and not expanded else ""
	if bank!=name_:
		bank=name_
		changed=true
		queue_redraw()
	# The mouse hint is part of the cached map. Reprint only on entering
	# or leaving its bounds, never for motion within the sheet.
	var pointing:bool=open and not expanded and fold.reading
	if reading_map!=pointing:
		reading_map=pointing
		changed=true
		queue_redraw()
	# Only the arrow and trail move while walking the long loft. Print its
	# timber and labels once, with the cart position in the existing key.
	var cache_room:bool=room=="loft" or (room=="street" and g.scene_view.street_print.page!=null)
	var stamp:bool=open and not expanded and cache_room
	printout.sync(self,stamp,changed)
	var target:Dictionary=g.guided_spot() if open and g.guide_target!="" else {}
	walking_route.update(g,target)
	picker.tick(g,map_key_down or expanded)
	var can_go:bool=expanded and fold.can_go(self)
	if last_can_go!=can_go or last_feedback!=picker.feedback:
		last_can_go=can_go
		last_feedback=picker.feedback
		if not aiming and g.guide_target==g.Mark.ID and g.map_mark.get("room","")==room:
			if pencil.position.distance_squared_to(map_point(g.map_mark.p))<4:pencil.visible=false
		queue_redraw()
	if aiming:
		var direction:=Input.get_vector("walk_w","walk_e","walk_n","walk_s")
		aim_step(direction,140.0*minf(delta,0.05))
	preview_route.sync(self)
	trail.visible=not target.is_empty() and not preview_route.visible
	trail_edge.visible=trail.visible
	if trail_revision!=walking_route.revision:
		var line:=PackedVector2Array()
		for p in walking_route.points:line.append(map_point(p))
		trail.points=line;trail_edge.points=line;trail_revision=walking_route.revision
	pin.visible=not target.is_empty()
	if pin.visible:pin.position=map_point(target.p)
	mark_sprite.visible=open and g.guide_target!=g.Mark.ID and g.map_mark.get("room","")==room
	if mark_sprite.visible:mark_sprite.position=map_point(g.map_mark.p)
	pointer.visible=open or first_fold
	if pointer.visible:
		pointer.position=fold.COMPASS if first_fold else map_point(g.drawn_hero)
		pointer.rotation=[PI,-PI/2,PI/2,0.0][g.facing]
		if first_fold and drawing:
			var door:String=g.wayslip.doorway(g)
			if door!="" and g.local_spots.has(door):
				var gap:Vector2=g.local_spots[door].p-g.drawn_hero
				if gap.length_squared()>1.:pointer.rotation=gap.angle()+PI*.5

func map_rect(v:Node2D,r:Rect2,c:Color)->void:
	v.draw_rect(Rect2(map_point(r.position),r.size*factor),c)

# Pre-filtered copies of the same background paintings keep rooflines legible at map scale.
static var map_paintings:Texture2D
const MAP_CELLS = {"home":Vector2(0,0), "tea":Vector2(384,0), "street":Vector2(768,0), "alley":Vector2(1152,0),
	"market":Vector2(0,256), "marsh":Vector2(384,256), "mill":Vector2(768,256), "shed":Vector2(1152,256),
	"quay":Vector2(0,512), "hinge":Vector2(384,512), "loft":Vector2(768,512), "court":Vector2(1152,512)}

func draw_painted_map(v:Node2D,paper:Rect2)->void:
	var visible_world := Rect2((paper.position-offset)/factor,paper.size/factor)
	var extent := visible_world.intersection(Rect2(Vector2.ZERO,Places.SIZE[room]))
	if not extent.has_area():return
	var source := Rect2(Vector2(MAP_CELLS[room])+extent.position*0.25,extent.size*0.25)
	var target := Rect2(map_point(extent.position),extent.size*factor)
	if not map_paintings:map_paintings=load("res://assets/map_paintings.webp")
	v.draw_texture_rect_region(map_paintings,target,source,Color("#f4ebd8d4"),false,true)

func paint_names()->void:
	if cached_expanded:Names.draw(self,lettering)

func _draw()->void:
	if not printout.visible:paint(self)
	if cached_expanded:lettering.queue_redraw()

func paint(v:Node2D)->void:
	if room=="":return
	Ink.sheet(self,v)
	if not cached_open:return
	if room=="court":
		map_rect(v,Places.Court.FLOOR,PATH_COLOR);map_rect(v,Places.Court.VAT,WATER)
		var open_lanes:=Places.Court.layout(g.world)
		if not (open_lanes&1):map_rect(v,Places.Court.CLOTH,INK)
		if not (open_lanes&2):map_rect(v,Places.Court.BASKETS,INK)
	elif room=="quay":
		for strip:Rect2 in Places.Quay.FLOOR:map_rect(v,strip,PATH_COLOR)
		map_rect(v,Places.Quay.BENCH,INK)
	elif room=="shed":
		for strip:Rect2 in Places.Shed.FLOOR:map_rect(v,strip,PATH_COLOR)
		var mesh:=PackedVector2Array()
		for p in Places.Shed.obstruction(g.world):mesh.append(map_point(p))
		v.draw_colored_polygon(mesh,INK)
	elif room=="loft":
		map_rect(v,Places.Loft.FLOOR,PATH_COLOR)
		for rack:Rect2 in Places.Loft.RACKS:map_rect(v,rack,INK)
		map_rect(v,Places.Loft.cart(g.world),INK)
	elif room=="mill":
		for r:Rect2 in Places.Mill.floor_rects(g.world):map_rect(v,r,PATH_COLOR)
	elif room=="alley":
		for r:Rect2 in Places.ALLEY_ZONES:map_rect(v,r,PATH_COLOR)
	else:
		for poly:PackedVector2Array in Places.floors[room]:
			var outline:=PackedVector2Array()
			for p in poly:outline.append(map_point(p))
			v.draw_colored_polygon(outline,PATH_COLOR)
	if room=="hinge" and Places.Hinge.locked(g.world):map_rect(v,Places.Hinge.DECK,GOLD)
	if room=="marsh":
		map_rect(v,Places.South.RAFT,PATH_COLOR)
		if ramp_open:map_rect(v,Places.South.RAMP,GOLD)
	if room=="market":
		map_rect(v,Places.South.TABLE,INK);map_rect(v,Places.South.TEA_TABLE,INK)
	if room=="home" and cached_expanded:
		map_rect(v,Places.Supper.TABLE_FEET,INK)
		map_rect(v,Places.Supper.BENCH_FEET,INK)
	if room=="street":
		map_rect(v,Rect2(939,352,41,91),PATH_COLOR)
		if not g.world.get("cat_home",false):map_rect(v,Places.Wharf.SHELF,INK)
		map_rect(v,Places.WEST_STEPS,PATH_COLOR)
		if gate_open:map_rect(v,Places.GATE,PATH_COLOR)
	if not cached_expanded:Names.draw(self,v)
