extends RefCounted

var marks:Array[Vector2]=[]
var pinned:=false
var tracing:=false
var stopped_at_bank:=false

func clear()->void:
	marks.clear();pinned=false;tracing=false;stopped_at_bank=false

func trace(skiff,at:Vector2,last:bool)->void:
	if stopped_at_bank or marks.size()>=64:return
	var start:Vector2=skiff.pos if marks.is_empty() else marks.back()
	var d:=start.distance_to(at)
	if d<(3.0 if last else 15.0):return
	var wet:=start
	var count:=ceili(d/4)
	for i in range(1,count+1):
		var p:=start.lerp(at,i/float(count))
		if not skiff.valid_water(p,skiff.inside_reach):
			stopped_at_bank=true
			if wet.distance_to(start)>=7:marks.append(wet)
			return
		wet=p
	marks.append(at)

func pointer(g,skiff,e:InputEventMouse,p:Vector2)->bool:
	var water:Rect2=Rect2(0,55,960,396)
	if e is InputEventMouseMotion and tracing:
		if water.has_point(p):trace(skiff,skiff.deck.camera(skiff).affine_inverse()*p,false)
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_RIGHT:return false
	if e.pressed:
		if not water.has_point(p) or skiff.sail.dragging or skiff.deck.grip!=0:return true
		skiff.brake(g);tracing=true
		trace(skiff,skiff.deck.camera(skiff).affine_inverse()*p,false)
		skiff.words="沿着水面画过去，松手便走。";return true
	if not tracing:return true
	if water.has_point(p):trace(skiff,skiff.deck.camera(skiff).affine_inverse()*p,true)
	tracing=false
	if not marks.is_empty():
		skiff.aim=marks.front();skiff.anchored=false
	skiff.words="水线画到浅滩就断了。沿开阔的水重新画一段吧。" if stopped_at_bank else ""
	return true

func advance()->Vector2:
	if not marks.is_empty():marks.pop_front()
	if not marks.is_empty():return marks.front()
	clear();return Vector2.INF

func draw(v,pos:Vector2)->void:
	if marks.is_empty():return
	var color:=Color("#f1ddb6cd" if tracing else "#dfd9afab")
	var start:=pos
	# Keep the dash spacing continuous around turns, even with dense pointer samples.
	var offset:=0.0
	for end:Vector2 in marks:
		var length:=start.distance_to(end)
		var d:=offset
		while d<length:
			v.draw_circle(start.move_toward(end,d),1.6,color,true,-1,true)
			d+=11.0
		offset=d-length
		start=end
	v.draw_arc(marks.back(),6.5,0,TAU,22,Color("#e7986e") if stopped_at_bank else color,1.6,true)
