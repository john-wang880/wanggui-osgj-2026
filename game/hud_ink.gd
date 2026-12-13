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
	# Knot, gathered neck and cord of a travelling purse.
	var tie := PackedVector2Array([at+Vector2(-6,-14),at+Vector2(-3,-10),at+Vector2(3,-10),at+Vector2(6,-14)])
	v.draw_polyline(tie,GOLD,1.4,true)
	var edge := PackedVector2Array([at+Vector2(-3,-10),at+Vector2(-9,-4),at+Vector2(-11,4),at+Vector2(-8,9),at+Vector2(0,11),at+Vector2(8,9),at+Vector2(11,4),at+Vector2(9,-4),at+Vector2(3,-10)])
	v.draw_polyline(edge,GOLD,1.3,true)
	v.center(at+Vector2(0,5),"Q",13,RICE,true)
	if not quiet:v.label_text(at+Vector2(17,6),"行囊",16,RICE,true)

static func lamp(v, at: Vector2) -> void:
	Light.wash(v,at-Vector2(0,3),Vector2(24,24),0,Color("#ffbe6345"))
	var points := PackedVector2Array()
	for p in [Vector2(1,-14),Vector2(1,-10),Vector2(4,-5),Vector2(3,-2),Vector2(0,0),Vector2(-3,-1),Vector2(-4,-5)]:
		points.append(at+p)
	v.draw_colored_polygon(points,Color("#ffd68a"))
	Ink.drop(v,at-Vector2(0,4),Color("#fffada"),3.6)
	var hull := PackedVector2Array([at+Vector2(-12,-2),at+Vector2(-6,3),at+Vector2(6,3),at+Vector2(12,-2)])
	v.draw_polyline(hull,GOLD,1.6,true)
	v.draw_multiline(PackedVector2Array([at+Vector2(-14,6),at+Vector2(10,6),at+Vector2(-6,9),at+Vector2(4,9),at+Vector2(7,9),at+Vector2(13,9)]),REED,1.15,true)

# A single open lozenge marks the focus. Keep the centre small so
# that the object under the cursor remains legible.
static func focus(v, at: Vector2) -> void:
	var points := PackedVector2Array()
	for side in [-1.,1.]:
		for end in [-1.,1.]:
			var tip := at+Vector2(side*12,0)
			points.append(tip)
			points.append(tip+Vector2(-side*7,end*6))
	v.draw_multiline(points,Color("#102323d9"),3.8,true)
	v.draw_multiline(points,GOLD,1.7,true)
	Ink.drop(v,at,Color("#102323da"),6)
	Ink.drop(v,at,Color("#fff1bd"),4)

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
