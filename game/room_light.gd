extends Node2D

# Localized washes in the hand-painted plates' world coordinates. They are cached
# as canvas commands between room changes and sit below the people and moving props.
const AMBER := Color(1.0, 0.74, 0.42)
const SKY := Color(0.71, 0.85, 0.85)
const CELADON := Color(0.53, 0.77, 0.76)
const UV_CORNERS := [Vector2(0,0), Vector2(1,0), Vector2(1,1), Vector2(0,1)]
static var brush: GradientTexture2D
var room: String
var hand_pool := false
var landing_seat := "bag"
var door_gap := 0.

func set_gap(angle:float)->void:
	var next:=clampf(angle,0.,.355)
	if door_gap==next:return
	door_gap=next
	queue_redraw()

func doorstep()->void:
	var fraction:=door_gap/.355
	var reach:=62.+fraction*133.
	var width:=3.+fraction*24.
	var edge:=Vector2(333,389)
	var end:=edge+Vector2(-reach*.19,reach)
	var span:=Vector2(width,0)
	draw_polygon(PackedVector2Array([edge-span*.44,edge+span*.44,end+span*1.5,end-span*1.5]),PackedColorArray([
		Color("#ffe79880"),Color("#fff3b694"),Color("#ffda7400"),Color("#ffda7400")]))
	pool(edge,Vector2(width*2.2+13,22.),0.,Color(AMBER,.41))
	for i in 6:
		var point:=edge.lerp(end,.09+.131*i)
		pool(point,Vector2(width*(.62+.16*(i%3)),2.+i*.42),-.042,Color(AMBER,.62-.075*i))


static func wash_texture() -> GradientTexture2D:
	if brush != null:
		return brush
	var stops := Gradient.new()
	stops.offsets = PackedFloat32Array([0.0, 0.18, 0.43, 0.70, 0.88, 1.0])
	stops.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.92), Color(1,1,1,0.59), Color(1,1,1,0.24), Color(1,1,1,0.06), Color(1,1,1,0)])
	brush = GradientTexture2D.new()
	brush.width = 128
	brush.height = 128
	brush.fill = GradientTexture2D.FILL_RADIAL
	brush.fill_from = Vector2(0.5,0.5)
	brush.fill_to = Vector2(1.0,0.5)
	brush.gradient = stops
	return brush

static func corners(at: Vector2, radii: Vector2, radians: float) -> PackedVector2Array:
	var axis := Vector2.from_angle(radians)
	var across := axis * radii.x
	var down := axis.orthogonal() * radii.y
	return PackedVector2Array([at-across-down, at+across-down, at+across+down, at-across+down])

static func wash(canvas: CanvasItem, at: Vector2, radii: Vector2, radians: float, tint: Color) -> void:
	canvas.draw_polygon(corners(at,radii,radians), PackedColorArray([tint]), PackedVector2Array(UV_CORNERS), wash_texture())

static func lantern(canvas: CanvasItem, at: Vector2, radius: float) -> void:
	wash(canvas, at, Vector2(radius, radius * 0.86), 0, Color(1.0,0.65,0.30,0.20))
	wash(canvas, at, Vector2(radius * 0.41, radius * 0.46), 0, Color(1.0,0.84,0.52,0.24))

func switch_to(id: String) -> void:
	if room != id:
		room = id
		queue_redraw()

func set_landing(seat: String) -> void:
	if landing_seat != seat:
		landing_seat = seat
		queue_redraw()

# A plate's washes share a brush. Keep their original order and diagonal
# so overlapping strokes blend just as they did as individual quads.
var vertices := PackedVector2Array()
var coords := PackedVector2Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()

func pool(at: Vector2, radii: Vector2, radians: float, tint: Color) -> void:
	var offset := vertices.size()
	vertices.append_array(corners(at,radii,radians))
	for i in [3,0,1,1,2,3]: indices.append(offset+i)
	for uv in UV_CORNERS:
		coords.append(uv)
		colors.append(tint)

func window_pool(at: Vector2, span: float, slant: float, hue: Color) -> void:
	pool(at + Vector2(0,8), Vector2(span,span*0.67), slant, Color(hue,0.19))
	var axis := Vector2.from_angle(slant)
	for n in range(-1,2):
		var strip := at + axis * float(n) * span * 0.29
		pool(strip, Vector2(span*0.114,span*0.53), slant+0.07, Color(hue,0.19))

# All the foot shadows share the floor brush, behind both people and props.
func dining_shadows() -> void:
	var dark := Color("#1d2225")
	var table:Vector2=preload("res://supper_place.gd").TABLE
	var bench:Vector2=preload("res://supper_place.gd").BENCH
	pool(table+Vector2(5,-9),Vector2(94,32),.06,Color(dark,.41))
	pool(bench+Vector2(2,-3),Vector2(42,13),.06,Color(dark,.39))
	for foot in [table+Vector2(-53,0),table+Vector2(11,0),table+Vector2(40,0),table+Vector2(54,0),bench+Vector2(-24,0),bench+Vector2(24,0)]:
		pool(foot,Vector2(11,3),.03,Color(dark,.66))
		pool(foot+Vector2(8,4),Vector2(17,4),.42,Color(dark,.26))
	pool(bench-Vector2(17,24),Vector2(78,46),.27,Color(AMBER,.12))

func wet_stone(at: Vector2, reach: float, hue: Color) -> void:
	pool(at, Vector2(reach,reach*0.47), -0.035, Color(hue,0.13))
	# Short discontinuous strokes follow the flattened image of the lamp on the stone.
	for i in 5:
		var dx := [-0.18,0.07,-0.28,0.20,-0.04]
		var length := [0.23,0.15,0.31,0.19,0.10]
		var mark := at + Vector2(reach * dx[i], (i-2) * reach * 0.1)
		pool(mark, Vector2(reach * length[i],1.5 + i * 0.24), -0.028, Color(hue,0.30))

func ripple_light(at: Vector2, size_factor: float, hue: Color) -> void:
	pool(at, Vector2(21,75)*size_factor, 0.04, Color(hue,0.10))
	var drift := [0.0,-6.0,3.0,7.0,-3.0,2.0,9.0]
	var width := [7.0,11.0,5.0,13.0,8.0,16.0,6.0]
	for i in 7:
		var center := at + Vector2(drift[i], (i-3)*10.5) * size_factor
		pool(center, Vector2(width[i],1.8+i*0.12)*size_factor, -0.035, Color(hue,0.34))

# The two indoor paintings are narrower than the camera. These recessed
# shutters live outside the walkable room, in the same cached light layer.
const LATTICE:=preload("res://assets/tea_lattice.svg")
const WIDTH:=768.

func side_windows(warm:bool)->void:
	var grain:=preload("res://room_paintings.gd").fetch(room)
	var gold:=Color("#edbc72") if warm else Color("#b4e6cc")
	for face in [-1.,1.]:
		var edge:=WIDTH if face>0 else 0.
		var center:float=edge+face*34.
		draw_set_transform(Vector2(edge,0),0,Vector2(face,1))
		# The narrow strip just below the room's far beam is timber.
		draw_texture_rect_region(grain,Rect2(0,0,68,1024),Rect2(4 if not warm else 772,242,23,726),Color("#75665f"))
		for bay in 3:
			var y:=67.+bay*304.
			draw_texture_rect_region(LATTICE,Rect2(6,y,76,297),Rect2(11,16,158,224),Color("#948171"))
			draw_texture_rect_region(LATTICE,Rect2(5,y+291,76,21),Rect2(11,227,158,15),Color("#83655a"))
			draw_line(Vector2(7,y+298),Vector2(65,y+298),Color("#c686514a"),1.2,true)
		draw_texture_rect_region(grain,Rect2(-1,0,13,1024),Rect2(4,0,19,1024),Color("#6f5b4d"))
		draw_rect(Rect2(0,0,72,1024),Color("#07171c62"))
		draw_line(Vector2(9,0),Vector2(9,1024),Color("#130f13af"),2.8)
		draw_line(Vector2(12,0),Vector2(12,1024),Color("#88563980"),1.)
		draw_set_transform(Vector2.ZERO)
		for y in [278,581,881]:
			pool(Vector2(center,y),Vector2(38,122),0.,Color(gold,.23 if warm else .18))
		pool(Vector2(edge+face*82.,487),Vector2(64,1002),0.,Color("#061519d9"))
	# Narrow strips of window light fall across the empty boards near
	# the threshold. The far end softens before it reaches the actor.
	var run:=Vector2(1.,.29 if warm else -.31)
	var base:=Vector2(512 if warm else 209,780)
	for band in 2:
		for slat in 4:
			var at:=base+Vector2(0,band*69+slat*15)
			pool(at,Vector2(164,6.2),run.angle(),Color(gold,.22))
	pool(base+Vector2(0,53),Vector2(188,107),run.angle(),Color(gold,.12))

func _draw() -> void:
	if hand_pool:
		wash(self, Vector2(12,0), Vector2(47,11), -0.07, Color(1.0,0.72,0.39,0.22))
		return
	match room:
		"home":
			side_windows(false)
			window_pool(Vector2(335,449),105,0.31,SKY)
			pool(Vector2(452,451), Vector2(78,61), 0.12, Color(AMBER,0.18))
			dining_shadows()
		"tea":
			side_windows(true)
			window_pool(Vector2(259,442),98,0.31,SKY)
			pool(Vector2(211,446), Vector2(75,56), 0.15, Color(AMBER,0.18))
		"street":
			wet_stone(Vector2(324,434),90,AMBER)
			if door_gap>0.:doorstep()
			wet_stone(Vector2(1225,441),83,AMBER)
			ripple_light(Vector2(654,656),0.74,AMBER)
			ripple_light(Vector2(737,328),0.61,AMBER)
		"alley":
			wet_stone(Vector2(452,573),78,AMBER)
			wet_stone(Vector2(986,564),60,AMBER)
			ripple_light(Vector2(524,862),0.62,CELADON)
		"market":
			wet_stone(Vector2(289,571),68,AMBER)
			wet_stone(Vector2(1324,553),82,AMBER)
			ripple_light(Vector2(672,737),1.15,AMBER)
		"marsh":
			wet_stone(Vector2(311,693),107,SKY)
			ripple_light(Vector2(1075,329),1.03,AMBER)
			ripple_light(Vector2(541,520),0.85,CELADON)
		"mill":
			wet_stone(Vector2(635,402),77,SKY)
			wet_stone(Vector2(945,457),58,AMBER)
			ripple_light(Vector2(382,840),0.68,CELADON)
			if landing_seat == "low":
				pool(Vector2(1197,704), Vector2(65,13), 0.075, Color(AMBER,0.40))
				ripple_light(Vector2(1223,753),0.48,AMBER)
			elif landing_seat == "high":
				pool(Vector2(1168,582), Vector2(48,26), -0.12, Color(AMBER,0.30))
		"shed":
			window_pool(Vector2(938,315),91,0.05,AMBER)
			wet_stone(Vector2(929,380),73,AMBER)
			ripple_light(Vector2(911,858),0.94,AMBER)
		"quay":
			wet_stone(Vector2(520,346),91,AMBER)
			wet_stone(Vector2(1330,361),76,SKY)
			ripple_light(Vector2(389,819),1.1,AMBER)
			ripple_light(Vector2(1126,869),0.68,CELADON)
		"loft":
			window_pool(Vector2(314,347),96,-0.23,SKY)
			window_pool(Vector2(954,360),115,-0.20,SKY)
		"hinge":
			wet_stone(Vector2(260,402),114,AMBER)
			wet_stone(Vector2(1225,404),92,SKY)
			ripple_light(Vector2(786,708),1.23,CELADON)
		"court":
			window_pool(Vector2(1385,435),111,-0.21,SKY)
			wet_stone(Vector2(190,552),91,SKY)
			wet_stone(Vector2(808,810),76,AMBER)
	if not vertices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,vertices,colors,coords,
			PackedInt32Array(),PackedFloat32Array(),wash_texture().get_rid())
		vertices.clear()
		coords.clear()
		colors.clear()
		indices.clear()
