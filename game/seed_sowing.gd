extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const CREAM:=Color("#fff4d2")
const ACTION:=Rect2(771,477,164,44)
const RADIUS:=32.
const OFFSETS:=[Vector2(-35,1),Vector2(-15,14),Vector2(1,-1),Vector2(21,12),Vector2(36,-4)]
var dragging:=false
var held:=-1
var hover:=Vector2.INF

func reset()->void:
	held=-1
	dragging=false
	hover=Vector2.INF

func slot(p,i:int,count:int)->Vector2:
	var middle:Vector2=(OFFSETS[0]+OFFSETS[count-1])*.5
	return p.SOW_CLOTH.get_center()+OFFSETS[i]-Vector2(middle.x,0)

func closest(p,at:Vector2,count:int)->int:
	var best:=-1
	var gap:=INF
	for i in count:
		var d:=slot(p,i,count).distance_squared_to(at)
		if d<gap:best=i;gap=d
	return best

func over_soil(p,g,at:Vector2)->bool:
	return p.plant_pos(g).distance_squared_to(at)<RADIUS*RADIUS

func zone(p,g,at:Vector2)->int:
	if ACTION.has_point(at):return 1
	if p.BACK.has_point(at):return 2
	if p.SOW_CLOTH.has_point(at):return 3+closest(p,at,p.stock(g.world))
	return 0

func pointer(p,g,e:InputEvent,at:Vector2)->void:
	hover=at
	if e is InputEventMouseMotion:
		if p.picked:
			var on_label:bool=ACTION.has_point(at) or p.BACK.has_point(at)
			p.finger=p.plant_pos(g)+Vector2(0,-22) if on_label and not dragging else at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	dragging=false
	if p.picked and over_soil(p,g,at):p.sow(g);return
	if not e.pressed:return
	if p.BACK.has_point(at):p.sow_key(g,KEY_ESCAPE)
	elif ACTION.has_point(at):p.sow_key(g,KEY_E)
	elif p.SOW_CLOTH.has_point(at):
		if p.picked:
			p.picked=false;held=-1
		else:
			held=closest(p,at,p.stock(g.world))
			p.picked=held>=0;dragging=p.picked;p.finger=at

func draw(v,g,p)->void:
	var total:int=p.stock(g.world)
	var at:Vector2=p.plant_pos(g)
	var ready:bool=p.picked and over_soil(p,g,p.finger)
	var hand:Vector2=p.SOW_CLOTH.get_center()
	var color:=Ink.GREEN if ready else Ink.HONEY
	v.draw_rect(Rect2(0,0,960,540),Color("#08232556"))
	Ink.wash(v,Vector2(480,19),Vector2(226,64),.86)
	Ink.heading(v,p.NAMES[p.site],Vector2(480,42),CREAM)
	Ink.wash(v,Vector2(912,27),Vector2(140,52),.87)
	Ink.action(v,p.BACK,"Esc","收手",p.BACK.has_point(hover),CREAM)
	Light.wash(v,at,Vector2(53,43),0,Color(color,.24))
	for edge in [0.,PI]:
		v.draw_arc(at,RADIUS,edge+.29,edge+PI-.29,32,Ink.SHADOW,3.,true)
		v.draw_arc(at,RADIUS,edge+.29,edge+PI-.29,32,color,1.45,true)
		Ink.drop(v,at+Vector2(cos(edge)*RADIUS,0),color,4.)
	if p.picked and not ready:Ink.trail(v,p.finger,at,false)
	Ink.wash(v,hand+Vector2(-28,41),Vector2(232,102),.8)
	v.draw_texture_rect(p.CLOTH,p.SOW_CLOTH,false)
	var lit:=closest(p,hover,total) if not p.picked and p.SOW_CLOTH.has_point(hover) else -1
	for i in total:
		if p.picked and i==held:continue
		var pit:=slot(p,i,total)
		if i==lit:
			Light.wash(v,pit,Vector2(18,18),0,Color("#fff2b1c9"))
			pit.y-=4.
		p.draw_seed(v,pit,i*1.91,6.)
	var num:=total-int(p.picked)
	v.center(hand+Vector2(0,68),"帕里余下 %d 粒"%num if num>0 else "最后一粒",16,CREAM,true)
	Ink.wash(v,Vector2(52,533),Vector2(440,73),.92)
	var words:="拈一粒，放在粉蝶停过的石缝里。"
	if p.picked:
		if dragging:words="松手，把籽留在这儿。" if ready else "把籽拖进圈里，再松手。"
		else:words="点石缝或按 E 落籽。点手帕可以放回去。"
	v.label_text(Vector2(30,515),words,16,CREAM,true)
	Ink.wash(v,Vector2(891,517),Vector2(194,65),.93)
	Ink.action(v,ACTION,"E","落籽" if p.picked else "拈一粒",ACTION.has_point(hover),color)
	if p.picked:
		Light.wash(v,p.finger,Vector2(24,24),0,Color(color,.61))
		p.draw_seed(v,p.finger,-.48,8.)
