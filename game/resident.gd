extends "res://art_base.gd"
var kind:String
var facing:=-1
var frame:=-1
var size_factor:=2.0
var lamp:=false
static var figure_print: ShaderMaterial
var reflected := preload("res://wet_figure.gd").new()
var surface_room := ""
var previous_floor := Vector2(INF,INF)

func place_on_surface(room: String) -> void:
	if surface_room == room and previous_floor == position:
		return
	if room == "alley" or surface_room == "alley":
		scale = Vector2.ONE * (preload("res://alley_stair.gd").perspective(position.y) if room == "alley" else 1.0)
	surface_room = room
	previous_floor = position
	var damp := preload("res://rain_pools.gd").dampness(room,position)
	reflected.visible = damp > 0.015
	reflected.self_modulate.a = damp * 0.32

func _ready()->void:
	if figure_print == null:
		figure_print = ShaderMaterial.new()
		figure_print.shader = preload("res://figure_ink.gdshader")
	material = figure_print
	reflected.show_behind_parent = true
	reflected.visible = false
	reflected.set_kind(kind)
	add_child(reflected)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func pose(dir:int,step:int,lit:bool)->void:
	if dir==facing and step==frame and lit==lamp:return
	facing=dir;frame=step;lamp=lit
	queue_redraw()
	reflected.queue_redraw()

func _draw()->void:
	draw_person(kind,Vector2.ZERO,facing,frame,size_factor)
	if lamp:
		var p:=Vector2(14,-24)
		glow(p,55);draw_texture_rect(LAMP,Rect2(p-Vector2(5,4),Vector2(13,16)),false)

