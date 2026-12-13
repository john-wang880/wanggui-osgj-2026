extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const BASE:=Vector2(539,408)
const FACE:=Rect2(559,369,124,62)
const GRASP:=Rect2(339,473,197,46)
const LENGTH:=132.
var pull:=0.
var grabbed:=false
var key_down:=false
var origin:=Vector2.ZERO

func available(g)->bool:
	return g.world.lit and not g.notes.has("fiber")

func release()->void:
	pull=0.
	grabbed=false
	key_down=false

func finish(g)->void:
	g.lamp_bench.cancel()
	g.lamp_fiber.open(g,true)

func tick(g,dt:float)->void:
	if not key_down:return
	pull=minf(1.,pull+dt*1.35)
	if pull>=1.:finish(g)

func pointer(g,e:InputEventMouse,at:Vector2)->bool:
	if not available(g) or g.lamp_bench.held!="":return false
	if e is InputEventMouseMotion:
		if not grabbed:return false
		pull=clampf((at.x-origin.x)/LENGTH,0.,1.)
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		if GRASP.has_point(at):
			finish(g)
			return true
		if not FACE.has_point(at):return false
		release()
		origin=at
		grabbed=true
		return true
	if not grabbed:return false
	if at.x-origin.x>=LENGTH*.85 or origin.distance_to(at)<8.:finish(g)
	else:release()
	return true

func draw(v,g)->void:
	# Slide the cut end out from behind the brass foot, exposing new
	# twists at the base instead of stretching the strands.
	var image:Texture2D=g.lamp_fiber.ROUGH
	var width:=127.+pull*LENGTH
	var span:=image.get_size()
	var visible:=span.x*width/274.
	var crop:=Rect2(span.x-visible,0,visible,span.y)
	var box:=Rect2(0,-31,width,62)
	v.draw_set_transform(BASE,-.05-pull*.04)
	v.draw_texture_rect_region(image,Rect2(box.position+Vector2(0,4),box.size),crop,Color("#1e120ac7"))
	v.draw_texture_rect_region(image,box,crop,Color("#ffdf9b") if g.world.lit else Color("#73533c"))
	v.draw_set_transform(Vector2.ZERO)
	if not available(g):return
	var tip:=BASE+Vector2(width-21,0).rotated(-.05-pull*.04)
	var far:=BASE+Vector2(247,-22)
	Ink.Light.wash(v,tip,Vector2(59,37),0.,Color("#ffc46c60"))
	if grabbed or key_down:
		if far.distance_to(tip)>20:v.draw_dashed_line(tip,far,Ink.HONEY,1.,5.)
		Ink.drop(v,far,Ink.HONEY,5.)
	Ink.ring(v,tip,Ink.HONEY)
