extends RefCounted

static var HULL: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/skiff_at_oars.webp")
static var BLADE: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/skiff_blade.webp")
const SWITCH:=Rect2(716,3,78,51)
const MAGNIFY:=2.48

# Only the near hull is wide enough to show the original grain.
# The linework on the much smaller sail and oars still needs mipmaps.
var detail:CanvasTexture

func hull_at_scale(image:Texture2D)->Texture2D:
	if not close or scale_factor<2.35:
		detail=null
		return image
	if not detail:
		detail=CanvasTexture.new()
		detail.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if detail.diffuse_texture!=image:detail.diffuse_texture=image
	return detail

var close:=false
var scale_factor:=1.0
var grip:=0 # Port and starboard are -1 and 1. The sail sheet is 2.
var start:=Vector2.ZERO
var axis:=Vector2.ZERO
var beginning:=0.0
var pull:=0.0

func reset(on_deck:bool)->void:
	detail=null
	close=on_deck
	scale_factor=MAGNIFY if close else 1.0
	cancel()

func cancel()->void:
	grip=0;pull=0

func switch(g)->void:
	close=not close;cancel()
	g.world["skiff_close_view"]=close;g.persist()

func tick(dt:float)->void:
	scale_factor=move_toward(scale_factor,MAGNIFY if close else 1.0,dt*4.3)

func camera(skiff)->Transform2D:
	var size:=Vector2(960,451)/scale_factor
	var center:Vector2=skiff.pos+skiff.velocity.limit_length(95)*.24
	var origin:=(center-size*.5).clamp(Vector2.ZERO,Vector2(960,451)-size)
	return Transform2D(0,Vector2.ONE*scale_factor,0,-origin*scale_factor)

func oar(skiff,side:int)->Transform2D:
	var sweep:=.60-(pull/30.0 if grip==side else 0.0)*.85
	var socket:Vector2=skiff.pos+Vector2(side*9.7,8.9).rotated(skiff.bearing)
	return Transform2D(skiff.bearing-side*sweep,Vector2(-side,1),0,socket)

func tip(skiff,side:int)->Vector2:
	return oar(skiff,side)*Vector2(-9.6,17.0)

func pointer(g,skiff,e:InputEventMouse,p:Vector2)->bool:
	if grip!=0:
		if not (e is InputEventMouseMotion or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT)):return false
		pull=clampf((p-start).dot(axis)/scale_factor,-28,30)
		if grip==2:
			skiff.sail.sheet=clampf(beginning-pull*2.4,skiff.sail.MIN_TRIM,skiff.sail.MAX_TRIM)
		if e is InputEventMouseButton and not e.pressed:
			if grip!=2 and absf(pull)>=5:
				skiff.bearing=wrapf(skiff.bearing-grip*pull*.012,-PI,PI)
				skiff.stroke(g,pull*2.8)
			cancel();skiff.keep(g)
		return true
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if SWITCH.has_point(p):switch(g);return true
	if not close or p.y<56 or p.y>=451:return false
	var frame:=camera(skiff)
	if skiff.sail.raised:
		if p.distance_to(frame*skiff.sail.clew(skiff))<20:
			grip=2;beginning=skiff.sail.sheet
	else:
		for side in [-1,1]:
			if p.distance_to(frame*tip(skiff,side))<23:
				grip=side;break
	if grip==0:return false
	start=p;axis=Vector2.DOWN.rotated(skiff.bearing)
	skiff.held.clear();skiff.words=""
	if grip==2:skiff.anchored=false
	else:
		skiff.course.clear()
		skiff.aim=Vector2.INF
	return true

func draw_oars(v,skiff,frame:Transform2D)->void:
	for side in [-1,1]:
		v.draw_set_transform_matrix(frame*oar(skiff,side))
		v.draw_texture_rect(BLADE,Rect2(-11.18,-.84,12.09,19.5),false)
	v.draw_set_transform_matrix(frame)

func handles(v,skiff,frame:Transform2D)->void:
	if not close:return
	v.draw_set_transform(Vector2.ZERO)
	if skiff.sail.raised:
		var knot:Vector2=frame*skiff.sail.clew(skiff)
		v.draw_circle(knot,3.5,Color("#aa8858"))
		v.draw_arc(knot,5.2,0,TAU,18,Color("#ebd19b"),1.4,true)
	elif skiff.anchored or grip!=0:
		for side in [-1,1]:
			var end:=frame*tip(skiff,side)
			v.draw_set_transform(end,skiff.bearing,Vector2(1,.47))
			v.draw_arc(Vector2.ZERO,10 if grip!=side else 14,.12,PI-.12,18,Color("#e5e6bdc9"),1.4,true)
		v.draw_set_transform(Vector2.ZERO)
