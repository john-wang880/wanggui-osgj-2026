extends RefCounted

static var HELM: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/sail_helm.webp")
static var CANVAS: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/indigo_sail.webp")
const TOGGLE:=Rect2(612,480,143,39)
const SHEET:=Rect2(349,488,180,36)
const MIN_TRIM:=12.0
const MAX_TRIM:=82.0

var raised:=false
var sheet:=26.0
var clean_leg:=true
var distance:=0.0
var wet_time:=0.0
var dragging:=false

func reset(state:Dictionary,owned:bool)->void:
	raised=owned and state.get("sailing",false)
	sheet=clampf(float(state.get("sheet",26)),MIN_TRIM,MAX_TRIM)
	clean_leg=state.get("without_oars",true);distance=clampf(float(state.get("under_sail",0)),0,4096)
	dragging=false;wet_time=0

func record(state:Dictionary)->void:
	state["sailing"]=raised;state["sheet"]=sheet
	state["without_oars"]=clean_leg;state["under_sail"]=distance

func wind(p:Vector2)->Vector2:
	return Vector2.RIGHT.rotated(-.17+.24*sin(p.y*.011)+.14*sin(p.x*.010))

func from_bow(skiff)->float:
	return rad_to_deg(acos(clampf(Vector2.UP.rotated(skiff.bearing).dot(-wind(skiff.pos)),-1,1)))

func sweet_spot(incidence:float)->float:
	return lerpf(MIN_TRIM,MAX_TRIM,clampf((incidence-32)/148,0,1))

func fullness(skiff)->float:
	var incidence:=from_bow(skiff)
	var ideal:=sweet_spot(incidence)
	var sheet_effect:=1.0-smoothstep(5,51,absf(sheet-ideal))
	return smoothstep(26,63,incidence)*sheet_effect

func advice(skiff)->String:
	if from_bow(skiff)<32:return "正迎着风，布贴回桅杆。斜转船头，试试从侧面借风。"
	if fullness(skiff)>.62:return "帆肚鼓圆了。船尾的水纹拉得越来越长。"
	if sheet<42:return "帆脚收得紧，布边直抖。顺风可以让绳再长一些。"
	return "布边正拍响。挪一挪帆脚，让布面兜起风。"

func toggle(g,skiff)->void:
	if skiff.course.pinned:skiff.course.clear()
	raised=not raised;dragging=false;skiff.held.clear();skiff.aim=Vector2.INF
	skiff.anchored=false
	skiff.words="" if raised else "帆落回船沿，双桨又够得到水了。"
	skiff.keep(g)

func drive(skiff,step:float)->void:
	wet_time+=step
	var w:=wind(skiff.pos)
	var forward:=Vector2.UP.rotated(skiff.bearing)
	var force:=fullness(skiff)
	var gust:=1.0+.11*sin(skiff.pos.x*.016+skiff.pos.y*.005)
	var target:=forward*141*force*gust+w*6
	skiff.velocity=skiff.velocity.lerp(target,1.0-exp(-step*1.35))
	# The hull sheds lateral slip faster than it loses forward speed.
	var across:=forward.orthogonal()
	skiff.velocity-=across*skiff.velocity.dot(across)*(1.0-exp(-step*6.))

func set_from_pointer(p:Vector2)->void:
	sheet=lerpf(MIN_TRIM,MAX_TRIM,clampf((p.x-SHEET.position.x-13)/(SHEET.size.x-26),0,1))

func pointer(g,skiff,e:InputEventMouse,p:Vector2)->bool:
	if dragging and e is InputEventMouseMotion:
		set_from_pointer(p);skiff.words="";return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if not e.pressed:
		if not dragging:return false
		set_from_pointer(p);dragging=false;skiff.keep(g);return true
	if TOGGLE.has_point(p):toggle(g,skiff);return true
	if raised and not skiff.deck.close and SHEET.grow(4).has_point(p):
		dragging=true;set_from_pointer(p);skiff.words="";skiff.anchored=false;return true
	return false

func cloth_point(head:Vector2,edge:Vector2,uv:Vector2,power:float,beat:float)->Vector2:
	var arc:=sin(PI*uv.x)
	var belly:=arc*(.45+.55*sin(PI*uv.y))*power
	var flutter:=sin(beat*11-uv.x*4+uv.y*1.7)*(1-power)*uv.x
	return head+edge*uv.x+Vector2(belly*minf(absf(edge.x)*.22,7)+flutter*1.4,
		36*uv.y+3*uv.x*(1-uv.y)-belly*6+flutter*3)

func mast_top(skiff)->Vector2:
	return skiff.pos+Vector2.UP.rotated(skiff.bearing)*7+Vector2(-2,-43)

func boom(skiff)->Vector2:
	var dir:=Vector2.UP.rotated(skiff.bearing)
	var lee:=1 if dir.cross(wind(skiff.pos))>=0 else -1
	var aft:=(-dir).rotated(-lee*deg_to_rad(sheet))
	var width:=aft.x*44
	if absf(width)<15:width=-15 if width<0 else 15
	return Vector2(width,aft.y*16)

func clew(skiff)->Vector2:
	return cloth_point(mast_top(skiff),boom(skiff),Vector2.ONE,fullness(skiff),wet_time)

func rig(v,g,skiff)->void:
	var dir:=Vector2.UP.rotated(skiff.bearing)
	var w:=wind(skiff.pos)
	var head:=mast_top(skiff)
	var edge:=boom(skiff)
	var power:=fullness(skiff)
	v.draw_line(skiff.pos+dir*7,head,Color("#986d43"),2.2,true)
	var canvas:=CANVAS
	for strip in 6:
		for row in 2:
			var uv:=Rect2(strip/6.0,row*.5,1.0/6.0,.5)
			var coords:=PackedVector2Array([uv.position,Vector2(uv.end.x,uv.position.y),uv.end,Vector2(uv.position.x,uv.end.y)])
			var points:=PackedVector2Array()
			for p in coords:points.append(cloth_point(head,edge,p,power,wet_time))
			v.draw_polygon(points,PackedColorArray([Color.WHITE]),coords,canvas)
	var clew:=cloth_point(head,edge,Vector2.ONE,power,wet_time)
	v.draw_line(clew,skiff.pos-dir*17,Color("#bb9f72"),1,true)
	var flag:=head+w*18+Vector2(0,sin(wet_time*6)*1.3)
	v.draw_colored_polygon(PackedVector2Array([head-Vector2(0,1),head+Vector2(0,4),flag]),Color("#d47b54"))
	if g.notes.has("skiff_swallow"):
		var mark:=cloth_point(head,edge,Vector2(.55,.50),power,wet_time)
		v.draw_polyline(PackedVector2Array([mark-Vector2(5,3),mark-Vector2(2,1),mark+Vector2(0,3),mark+Vector2(3,-1),mark+Vector2(5,-2)]),Color("#f1e5bf"),1.7,true)

func trim_line(v,skiff)->void:
	var a:=SHEET.position+Vector2(13,18)
	var b:=Vector2(SHEET.end.x-13,a.y)
	var gold:=Color("#ffdc91")
	var jade:=Color("#9cebcf")
	var windward:=from_bow(skiff)
	var center:=sweet_spot(windward)
	var filled:=fullness(skiff)>.86
	v.label_text(Vector2(a.x-34,a.y+5),"收",15,jade if windward>=32. and sheet>center+5. else v.DIM)
	v.label_text(Vector2(b.x+16,a.y+5),"放",15,jade if windward>=32. and sheet<center-5. else v.DIM)
	v.draw_line(a,b,Color("#8b633c"),4.,true)
	v.draw_line(a-Vector2(0,1),b-Vector2(0,1),Color("#d1bb8c"),1.,true)
	for i in 22:
		var rib:=a.lerp(b,(i+.5)/22.)
		v.draw_line(rib+Vector2(-1.9,2),rib+Vector2(1.9,-2),Color("#f1d79e99"),1.,true)
	# The white bird follows the trim used by the sail simulation.
	# Heading straight into the wind, turning is the only way to fill it.
	if windward>=32.:
		var marker:=a.lerp(b,inverse_lerp(MIN_TRIM,MAX_TRIM,center))
		var tint:=gold if filled else jade
		var low:=maxf(a.x,marker.x-16.)
		var high:=minf(b.x,marker.x+16.)
		v.draw_line(Vector2(low,a.y),Vector2(high,a.y),tint,3.,true)
		var tip:=marker-Vector2(0,10)
		for sign_ in [-1.,1.]:
			var wing:=Vector2(sign_,0)
			var middle:=tip+wing*6.-Vector2(0,4)
			v.draw_polyline(PackedVector2Array([tip,middle,tip+wing*13.-Vector2(0,5)]),tint,1.9,true)
	var knot:=a.lerp(b,inverse_lerp(MIN_TRIM,MAX_TRIM,sheet))
	if filled:preload("res://room_light.gd").wash(v,knot,Vector2(21,18),0.,Color(gold,.38))
	v.draw_circle(knot,8,Color("#132e2b"),true,-1,true)
	v.draw_arc(knot,7,0,TAU,28,gold if filled else Color("#e8d6ac"),2.,true)
	if filled:v.draw_circle(knot,3.,gold,true,-1,true)
