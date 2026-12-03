extends "res://art_base.gd"
var kind:String
var facing:=-1
var frame:=-1
var size_factor:=2.0
var lamp:=false
static var figure_print: ShaderMaterial

func _ready()->void:
	if figure_print == null:
		figure_print = ShaderMaterial.new()
		figure_print.shader = preload("res://figure_ink.gdshader")
	material = figure_print
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func pose(dir:int,step:int,lit:bool)->void:
	if dir==facing and step==frame and lit==lamp:return
	facing=dir;frame=step;lamp=lit
	queue_redraw()

func _draw()->void:
	draw_person(kind,Vector2.ZERO,facing,frame,size_factor)
	if lamp:
		var p:=Vector2(14,-24)
		glow(p,55);draw_texture_rect(LAMP,Rect2(p-Vector2(5,4),Vector2(13,16)),false)

