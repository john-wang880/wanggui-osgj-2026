extends RefCounted

# The family illustration captures the moment before father turns his
# bowl over. Seat the live bowl in his hands in each crop of the painting.
const RICE:=preload("res://assets/rice_wrap_rice.webp")
static var front_fingers:=PackedVector2Array([
	Vector2(734,573),Vector2(744,539),Vector2(756,537),
	Vector2(772,551),Vector2(807,581),Vector2(810,586),
	Vector2(807,591),Vector2(796,591),Vector2(808,595),
	Vector2(810,604),Vector2(749,609)])
static var side_fingers:=PackedVector2Array([
	Vector2(874,563),Vector2(892,546),Vector2(906,574),
	Vector2(893,604),Vector2(875,599),Vector2(877,583)])

static var shade:=PackedVector2Array([
	Vector2(796,576),Vector2(872,576),Vector2(881,593),
	Vector2(873,598),Vector2(846,603),Vector2(805,603)])
static var hand_layers:Array=[]
static var original_size:=Vector2.ZERO

static func prepare(size:Vector2)->void:
	if size==original_size:return
	original_size=size
	hand_layers.clear()
	for shape in [shade,front_fingers,side_fingers]:
		var uv:=PackedVector2Array()
		var offset:=Vector2(0,28) if shape==shade else Vector2.ZERO
		for point in shape:uv.append((point+offset)/size)
		hand_layers.append(uv)

static func paint(v,g,illustration:Texture2D,crop:Rect2)->void:
	var frame:Rect2=g.serving.PHOTO
	v.draw_texture_rect_region(illustration,frame,crop)
	prepare(illustration.get_size())
	var zoom:=frame.size/crop.size
	var ceramic:CanvasTexture=g.pocket.icon(g.returned_bite.BOWL)
	v.draw_set_transform(-crop.position*zoom,0.,zoom)
	v.draw_polygon(shade,PackedColorArray([Color("#646885")]),hand_layers[0],illustration)
	v.draw_texture_rect(ceramic,Rect2(754,519,141,89),false,Color("#18152e91"))
	v.draw_texture_rect(ceramic,Rect2(754,515,141,90),false,Color("#c8e4e2"))
	v.draw_texture_rect(g.pocket.icon(RICE),Rect2(767,514,115,42),false,Color(1.,1.09,1.23))
	v.draw_polygon(front_fingers,PackedColorArray([Color.WHITE]),hand_layers[1],illustration)
	v.draw_polygon(side_fingers,PackedColorArray([Color.WHITE]),hand_layers[2],illustration)
	v.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
