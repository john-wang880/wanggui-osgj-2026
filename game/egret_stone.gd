extends Node2D

# This layer is between the fixtures and actors, so both the child and
# passers-by can cross the mark without a ring being painted over their faces.
const Paint := preload("res://egret_run_art.gd")
var ready_now := false
var shadow:RefCounted
var hero:Vector2
var beat := 0.
var breeze := PackedVector2Array()

func sync(g) -> void:
	var r=g.egret_run
	visible=r.active() and r.mode!=r.SCORE
	if not visible:
		if not breeze.is_empty():breeze.clear()
		return
	position=r.place(r.goal)
	ready_now=r.rising(g)
	beat=r.time
	shadow=r.shadow if r.mode==r.RUN else null
	hero=g.hero
	if r.tailwind>0 and g.moving and not r.frozen:
		if breeze.is_empty() or breeze[-1].distance_to(g.hero)>7:
			breeze.append(g.hero)
			if breeze.size()>12:breeze.remove_at(0)
	elif not r.frozen:breeze.clear()
	queue_redraw()

func _draw() -> void:
	if shadow:shadow.draw(self,hero,beat)
	var tint:=Paint.JADE if ready_now else Paint.WARM
	for i in range(1,breeze.size()):
		var u:=float(i)/breeze.size()
		var forward:=breeze[i-1].direction_to(breeze[i])
		var drift:=forward.orthogonal()*(17.-u*10.)
		var offset:=breeze[i]-position-Vector2(0,5+10*(1.-u))
		for side in [-1,1]:
			var p:Vector2=offset+drift*side
			draw_line(p,p-forward*6.,Color(Paint.JADE,u*.84),1.+u,true)
	if ready_now:
		Paint.Hud.Light.wash(self,Vector2.ZERO,Vector2(72,31),0,Color("#46ffd6c9"))
		for sign_ in [-1.,1.]:
			var d:float=sign_*(51.+sin(beat*8.)*4.)
			Paint.plume(self,Vector2(d,-8.),-.38,Paint.JADE)
	draw_set_transform(Vector2.ZERO,0.,Vector2(1.,.38))
	draw_circle(Vector2.ZERO,41.,Color("#15333265"))
	draw_arc(Vector2.ZERO,40.,0.,TAU,32,Paint.WASH,6.,true)
	draw_arc(Vector2.ZERO,40.,0.,TAU,32,tint,3.,true)
	draw_arc(Vector2.ZERO,46.+sin(beat*6.)*2.,0.,TAU,32,Color(tint,.72),1.8,true)
	Paint.plume(self,Vector2(0,-4+sin(beat*6.)*2.),-.44,tint)
