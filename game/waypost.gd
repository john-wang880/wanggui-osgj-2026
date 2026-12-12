extends RefCounted

# Each board is joined to an existing walk target. A sign can stand to one
# side of the actual crossing, e.g. on the dry bank above a stair.
const BOARDS := {
	"street": {
		"to_quay": ["内埠", Vector2(974,408)],
		"into_shed": ["修网角", Vector2(48,558)],
		"net_pass": ["去染坊", Vector2(40,491)],
		"south_w": ["南市西埠", Vector2(451,798)],
		"south_e": ["南市东埠", Vector2(1036,826)]
	},
	"market": {
		"up_front": ["上楼廊", Vector2(180,347)],
		"up_back": ["染坊后梯", Vector2(116,746)],
		"north_w": ["西岸", Vector2(478,220)],
		"north_e": ["东岸", Vector2(1020,65)],
		"reed_w": ["芦湾西口", Vector2(252,972)],
		"reed_e": ["芦湾东口", Vector2(1320,970)],
		"market_court": ["晒廊", Vector2(232,566)],
		"market_board": ["后渠", Vector2(382,201)],
		"into_shed_back": ["棚屋后埠", Vector2(65,800)],
		"dye_pass": ["西岸网棚", Vector2(166,452)]
	},
	"shed": {"shed_west": ["西渡", Vector2(52,590)], "shed_east": ["南市", Vector2(1485,711)]},
	"hinge": {"hinge_west": ["茶铺后廊", Vector2(58,547)], "hinge_east": ["染坊外院", Vector2(1471,545)]},
	"marsh": {"quay_w": ["南市西埠", Vector2(122,67)], "quay_e": ["南市东埠", Vector2(1450,131)]},
	"loft": {
		"down_front": ["坊前梯", Vector2(146,725)],
		"down_back": ["南埠后梯", Vector2(1391,714)],
		"loft_court": ["晒廊", Vector2(1417,390)]
	},
	"quay": {"quay_board": ["后渠北廊", Vector2(1484,382)]},
	"alley": {"reedgate": ["北堤小门", Vector2(1440,672)]},
	"tea": {"tea_quay": ["内埠侧门", Vector2(678,844)]},
	"mill": {"mill_exit": ["后巷", Vector2(82,560)]}
}

static func visible(g, id: String) -> bool:
	if not BOARDS.has(g.room) or not BOARDS[g.room].has(id): return false
	return id not in ["net_pass","dye_pass"] or g.world.get("cat_home",false)

static func face(room: String, id: String) -> Rect2:
	var data: Array = BOARDS[room][id]
	var half: float = data[0].length()*7.0+10
	return Rect2(data[1]-Vector2(half,49), Vector2(half*2,25))

static func hit(g, at: Vector2) -> String:
	if BOARDS.has(g.room):
		for id in BOARDS[g.room]:
			if visible(g,id) and g.local_spots.has(id) and face(g.room,id).grow(4).has_point(at):
				return id
	return ""

const PLANK := preload("res://assets/boarding_plank.webp")
const GILT := Color("#ffe9b8")
const DARK := Color("#30221c")

static func draw(v, id: String) -> void:
	if not visible(v.g,id): return
	var data: Array = BOARDS[v.g.room][id]
	var at: Vector2 = data[1]
	var box := face(v.g.room,id)
	var mid := box.get_center()
	var half := box.size.x*.5
	# Two overlapping planks, a flush brass nail and a red braided cord.
	v.draw_set_transform(at,0,Vector2(1,.22))
	v.draw_circle(Vector2.ZERO,12,Color("#26171047"),true,-1,true)
	v.draw_circle(Vector2.ZERO,6,Color("#190f1368"),true,-1,true)
	v.draw_set_transform(Vector2.ZERO)
	v.timber(at,mid-Vector2(0,17),6)
	v.draw_line(at-Vector2(0,20),at-Vector2(0,30),Color("#2b1b15a4"),7)
	v.draw_texture_rect_region(PLANK,box,Rect2(204,4,86,81),Color("#b8a393"))
	v.draw_rect(box,Color("#372315"),false,1.1,true)
	v.draw_line(box.position+Vector2(1,1),Vector2(box.end.x-1,box.position.y+1),Color("#f9d198"),1.4,true)
	v.draw_line(Vector2(box.position.x,box.end.y),box.end,Color("#241814ba"),2,true)
	for side in [-1,1]:
		var nail := mid+Vector2((half-4)*side,0)
		v.draw_circle(nail,1.9,DARK,true,-1,true)
		v.draw_circle(nail-Vector2(.3,.6),1.2,Color("#fbd287"),true,-1,true)
	v.center(mid+Vector2(0,6),data[0],14,Color("#29180e"),true)
	v.center(mid+Vector2(0,5),data[0],14,GILT,true)
	var knot := at-Vector2(-2,20)
	v.draw_line(knot-Vector2(6,1),knot+Vector2(2,1),Color("#822921"),4,true)
	v.draw_line(knot-Vector2(6,2),knot+Vector2(2,0),Color("#fb8959"),1.5,true)
	v.draw_colored_polygon(PackedVector2Array([knot,knot+Vector2(9,10),knot+Vector2(5,9),knot+Vector2(4,14)]),Color("#a73726"))
	v.draw_circle(knot,2.3,Color("#dc5631"),true,-1,true)

static func gleam(v, g, id: String, hot: bool) -> void:
	var box := face(g.room,id)
	var at: Vector2 = (box.get_center()-g.cam)*g.zoom_factor
	var half: Vector2 = box.size*.5*g.zoom_factor
	if hot:
		v.draw_rect(Rect2(at-half,half*2).grow(1),GILT,false,1.8,true)
	# Keep the lettering free. This small inverted leaf sits over the post.
	var top := at-Vector2(0,half.y+8)
	for side in [-1,1]:
		var line := PackedVector2Array([top,top+Vector2(side*5,-4),top+Vector2(side*15,-6)])
		v.draw_polyline(line,Color("#25201bc9"),4,true)
		v.draw_polyline(line,GILT,1.6,true)
	v.draw_circle(top-Vector2(0,6),3.8,DARK,true,-1,true)
	v.draw_circle(top-Vector2(0,6),2.5,Color("#ffce78"),true,-1,true)
