extends RefCounted

const Wash := preload("res://glance_ink.gd")
const Map := preload("res://town_chart_art.gd")
const NIGHT := Color("#0c2627")
const HONEY := Color("#ffe0a1")
const GREEN := Color("#99e3cd")
const PALE := Color("#ffefd4")

static func score(v,s) -> void:
	Wash.wash(v,Vector2(141,30),Vector2(247,56),.94)
	v.label_text(Vector2(21,42),"柳桥",23,PALE,true)
	v.draw_line(Vector2(87,30),Vector2(162,30),Color("#ffdd9873"),1.)
	for i in 3:
		var at:=Vector2(94+31*i,30)
		var filled:bool=i<s.order.size()
		var color:=HONEY if filled else Color("#cddac795")
		var hot:bool=(i==s.index or (s.index<0 and filled and s.order[i]==s.pickup and s.glow>0.))
		v.draw_circle(at,11,NIGHT,true,-1,true)
		if hot:
			Wash.Light.wash(v,at,Vector2(26,26),0.,Color("#ffcc736a"))
			v.draw_arc(at,14,-PI*.45,PI*1.2,32,HONEY,1.35,true)
		v.draw_arc(at,10,0,TAU,28,color,1.,true)
		if not filled:
			Wash.drop(v,at,color,3.6)
			continue
		match s.order[i]:
			s.RING:v.draw_arc(at,5,0,TAU,20,color,2.,true)
			s.WATER:
				for y in [-3.,1.]:
					v.draw_arc(at+Vector2(0,y-3),6,.45,PI-.45,14,GREEN,1.65,true)
			s.WOOD:
				for x in [-2.,3.]:
					v.draw_line(at+Vector2(x-1,5),at+Vector2(x+1,-5),color,2.,true)
	var label:="伏栏听水" if s.order.is_empty() else ("R　停下" if s.index>=0 else "R　再听")
	v.label_text(Vector2(188,38),label,17,HONEY if s.hover or s.index>=0 else PALE,true)

static func rings(v,rail,s,cam:float) -> void:
	var id:int=-1
	var progress:=0.
	if s.index>=0:
		id=s.order[s.index]
		progress=(s.clock-.42)/(s.LENGTH[id]-.42)
		if progress<0. or progress>1.:return
	elif s.glow>0.:
		id=s.pickup
		progress=1.-s.glow/1.65
	elif rail.held and s.nearby>=0 and s.rested<s.HOLD:
		id=s.nearby
		progress=.55*s.rested/s.HOLD
	if id<0:return
	var at:Vector2=s.spot(rail,id)-Vector2(cam,0)
	var tint:=GREEN if id==s.WATER else HONEY
	v.draw_set_transform(at,0.,Vector2(1,.32))
	for i in 3:
		var t:=progress-i*.12
		if t<0.:continue
		v.draw_arc(Vector2.ZERO,9+t*101,-.5,PI+.7,36,Color(tint,.95*(1.-t)),2.5,true)
	v.draw_set_transform(Vector2.ZERO)
	if s.index<0 and s.glow<=0.:return
	var tag:=at+Vector2(0,57)
	Wash.wash(v,tag,Vector2(63,26),.85)
	v.center(tag+Vector2(0,6),s.WORD[id],20,tint,true)

static func thought(g,r,s) -> String:
	if s.index>=0:return s.NAME[s.order[s.index]]+"。"
	if s.glow>0. and s.order.size()==3:return "闭上眼睛，我也能从桥这头走到那头了。"
	if r.words!="":return r.words
	if not r.held:
		if g.table_echo.offer(g):return "娘听得出，哪一声是柳桥吗？"
		if g.notes.has("rail_pair"):return "趁木片还靠在东头那根桩上，过去试试。"
		return "贴着石栏听一会儿。能听出几种声音？"
	if absf(r.ear-r.POST.x)<97.:
		return "又一下。别松手。" if r.first_at>0 else "石栏在震。先别挪手。"
	if s.nearby==s.RING:return "铜环轻轻碰在桩上。"
	if s.nearby==s.WATER:return "这里水流得急，石头凉了一截。"
	return "右边有动静。" if r.ear<r.POST.x else "刚才左手边那块石头，震得更清楚。"

static func draw(v,g,r,s) -> void:
	rings(v,r,s,r.offset())
	score(v,s)
	Wash.wash(v,Vector2(840,30),Vector2(264,52),.92)
	v.center(g.rail_sieve.INVITE.get_center()+Vector2(0,6),"N　桥边竹筛",16,PALE)
	v.center(r.BACK.get_center()+Vector2(0,6),"Esc　停下" if s.index>=0 else "Esc　起身",16,PALE)
	Map.mist(v,Rect2(0,451,960,49),Color(NIGHT,0),NIGHT)
	v.rect(0,500,960,40,NIGHT)
	v.label_text(Vector2(27,498),thought(g,r,s),19,PALE,true)
	var control:="按住石栏左右拖动　·　方向键移动，按住空格听" if s.index<0 else "按 R 停下　·　按住石栏接着听"
	v.label_text(Vector2(28,526),control,15,v.MINT)
	if g.table_echo.offer(g):
		var at:Vector2=g.table_echo.HOME.get_center()
		v.draw_arc(at-Vector2(74,0),13,0,TAU,36,HONEY,1.3,true)
		v.center(at-Vector2(74,-5),"O",16,HONEY,true)
		v.center(at+Vector2(13,6),"回家敲给娘听",17,PALE,true)
	if g.notes.has("rail_pair") and s.index<0:
		v.wick_cursor(r.FOLLOW.position+Vector2(40,29))
		v.center(r.FOLLOW.get_center()+Vector2(14,6),"E　去桩边看看",17,HONEY,true)
