extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Light := preload("res://room_light.gd")
const GOLD := Color("#f8d697")
const REED := Color("#a2d7c8")
const RICE := Color("#fff1d4")

# The soft edge extends beyond the text, leaving the corners open to the
# painting. All four corners reuse the same cached radial texture.
const Seal:=preload("res://map_seals.gd")

static func named_stop(g,tracking:bool)->String:
	var id:String=g.map_mark.get("landmark","")
	if id.is_empty() or g.map_mark.get("room","")!=g.room:return ""
	if tracking:return id if g.guide_target==g.Mark.ID else ""
	if g.notice_time<=0 or g.map_arrival!=id or not g.guide_target.is_empty():return ""
	return id

static func heading(v, width: float, second_line: bool) -> void:
	var centre := Vector2(width*.40,34 if second_line else 22)
	Ink.wash(v,centre,Vector2(width*.89+34,67 if second_line else 51),.84)

static func actions(v, right: float, two_rows: bool) -> void:
	Ink.wash(v,Vector2(right*.41,501 if two_rows else 515),Vector2(right*.87+32,76 if two_rows else 51),.86)

static func bag(v, start: float, quiet:=false) -> void:
	var width := 960.-start
	Ink.wash(v,Vector2(960.-width*.37,515),Vector2(width*.90+30,50),.85)
	var at := Vector2(868 if quiet else 841,507)
	token(v,5,at)
	v.center(at+Vector2(0,5),"Q",13,RICE,true)
	if not quiet:v.label_text(at+Vector2(21,6),"行囊",16,RICE,true)

static func lamp(v, at: Vector2) -> void:
	Light.wash(v,at-Vector2(0,3),Vector2(24,24),0,Color("#ffbe6345"))
	token(v,4,at)

# Each mark has a clear margin, including the little tassel on the
# purse. The labels stay as text so a binding can change independently.
const TOKENS:=preload("res://assets/walk_tokens.svg")
const CELL:=120.
static func token(v,index:int,at:Vector2,span:=40.)->void:
	var extent:=Vector2(span,span)
	v.draw_texture_rect_region(TOKENS,Rect2(at-extent*.5,extent),Rect2(CELL*index,0,CELL,CELL))

# Keep the centre open. A clip or a flower can be only a few pixels wide.
const WILLOW:=preload("res://assets/willow_focus.svg")
static func focus(v, at: Vector2) -> void:
	v.draw_texture_rect(WILLOW,Rect2(at-Vector2(23,14),Vector2(46,28)),false)

static func underline(v, left: Vector2, width: float) -> void:
	var end := left+Vector2(width,0)
	v.draw_colored_polygon(PackedVector2Array([left-Vector2(0,.6),left+Vector2(0,.6),end]),Color("#edce8fb0"))
	Ink.drop(v,left-Vector2(5,0),GOLD,2.5)

# Short labels have the same paper fibres as the speech callouts. A fine
# gold seam joins each label to the object, without a large opaque halo.
static func tag(v, box: Rect2, highlight := false) -> void:
	var tint := Color("#143736fa") if highlight else Color("#0a2425f1")
	v.draw_texture_rect(v.g.piling.PAPER,box,false,tint)
	var left := box.position.x + 6
	var right := box.end.x - 7
	var y := box.end.y-2
	v.draw_colored_polygon(PackedVector2Array([Vector2(left,y-.5),Vector2(left,y+.5),Vector2(right,y)]), GOLD if highlight else Color("#dfb879b5"))
	Ink.drop(v,Vector2(box.position.x+1,box.get_center().y),GOLD,4)

# Keep the corners and the ground between the player and an object visible.
# The notice inherits the walk canvas' lifetime, with no per-frame tween.
static func notice(v,words:String)->void:
	if words.is_empty():return
	var at:=Vector2(480,434)
	var size:=17
	var half:float=v.SERIF.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
	while half>410. and size>12:
		size-=1
		half=v.SERIF.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
	Ink.wash(v,at,Vector2(half*1.52+52,37),.94)
	for side in [-1.,1.]:
		var seed:Vector2=at+Vector2((half+12.)*side,0)
		var tip:=seed+Vector2(21.*side,0)
		v.draw_colored_polygon(PackedVector2Array([seed-Vector2(0,.8),seed+Vector2(0,.8),tip]),Color("#efcd85c7"))
		Ink.drop(v,seed,GOLD,3.2)
	v.label_text(at+Vector2(-half,6),words,size,RICE,true)
