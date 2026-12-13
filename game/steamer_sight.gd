extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const DARK:=Color("#26140e")
const PAPER:=Color("#fff3d9")
const HONEY:=Color("#ffdc8d")
const COOL:=Color("#9ee4d6")
const HOT:=Color("#ffab75")

static func fire(v,s)->void:
	var stir:float=s.heat*(.89+.08*sin(s.clock*16.)+.03*sin(s.clock*7.))
	Ink.Light.wash(v,Vector2(475,374),Vector2(154,96),0,Color("#ff8223",stir*.4))
	for i in 5:
		var t:float=s.clock*(9.5+i*.71)+i*4.1
		var foot:=Vector2(475+13*i-26,383+sin(t*.43)*4.)
		var height:=(8.+stir*22.)*(1.+sin(t)*.29+.23*cos(i*1.6))
		var plume:=PackedVector2Array()
		for k in range(19):
			var u:=1.-absf(k-9.)/9.
			var offset:=sin(t+u*4.)*u*6.+4.*u*cos(t*.33)
			var wide:=7.*(1.-u*u)*(.87+.18*sin(u*TAU))
			plume.append(foot+Vector2(offset+wide*signf(k-9.),-height*u))
		v.draw_colored_polygon(plume,Color("#ff9127",.05+stir*.5))
		Ink.Light.wash(v,foot-Vector2(0,height*.28),Vector2(11,height*.92),sin(t)*.2,Color("#ffcc70",stir*.71))
	if s.fan or s.heat>.85:
		for i in 7:
			var rise:=fposmod(s.clock*(.8+i*.07)+i*.237,1.)
			var at:=Vector2(475+(i-3)*9+rise*11*sin(s.clock*4+i),385-rise*53.)
			v.draw_line(at,at+Vector2(1,4),Color(HONEY,1.-rise),1.45,true)

static func pin(v,point:Vector2,hot:bool,tint:Color)->void:
	if hot:Ink.ring(v,point,PAPER)
	Ink.drop(v,point,DARK,8.)
	Ink.drop(v,point,tint,5.)

# The four kernels on the stalk turn gold as the fish cooks.
static func ear(v,s)->void:
	var from:=Vector2(32,485)
	v.draw_line(from,from+Vector2(191,0),Color(HONEY,.54),1.,true)
	for i in 4:
		var start:=from+Vector2(118+i*19,0)
		var t:=clampf(s.cooked*4.-i,0.,1.)
		for side in [1.,-1.]:
			var tip:=start+Vector2(13,side*5.)
			var leaf:=PackedVector2Array([start,start+Vector2(5,side*5.),tip,start+Vector2(8,side)])
			v.draw_colored_polygon(leaf,Color("#90613b").lerp(HONEY,t))
	Ink.drop(v,from+Vector2(195,0),PAPER if s.cooked>=1. else HONEY,4.)

static func draw(v,s)->void:
	Mist.mist(v,Rect2(0,0,960,81),Color(DARK,.87),Color(DARK,0))
	Mist.mist(v,Rect2(0,392,960,90),Color(DARK,0),Color(DARK,.94))
	Mist.mist(v,Rect2(0,482,960,58),Color(DARK,.94),DARK)
	Ink.Light.wash(v,Vector2(84,24),Vector2(205,67),0,Color(DARK,.76))
	Ink.heading(v,"灶上蒸鱼",Vector2(110,41),HONEY)
	Ink.action(v,s.EXIT,"Esc","歇一会",s.EXIT.has_point(s.hover),PAPER)
	var done:bool=s.cooked>=1.
	var hot:bool=s.heat>.85 and not done
	var moving:bool=s.cover>.23 if done else s.cover<.6
	var tint:=HONEY if done else (HOT if hot else PAPER)
	var help:="按住灶口扇火，松手让火歇一歇。"
	var action:="扇火" if not s.fan else "松手歇火"
	if s.resting:
		help="点一下灶台，或按 E 继续。";action="继续"
	elif moving or s.dragging:
		var grip:Vector2=s.center()-Vector2(0,39)
		pin(v,grip,s.dragging or s.lid().has_point(s.hover),HONEY)
		var toward:=Vector2.LEFT if done else Vector2.RIGHT
		if moving:
			for i in 3:Ink.drop(v,grip+toward*(27+12*i),PAPER,4.-i*.7)
		help="把竹盖往左揭开　·　← 移盖" if done else "把竹盖往右拖到笼口　·　→ 移盖"
		if done:action="端上桌"
	elif done:
		pin(v,s.RIM,s.DISH.has_point(s.hover),HONEY)
		help="点盘里的鱼，把菜端上桌。";action="端上桌"
	else:
		if hot:help="先别扇，等笼盖不跳了再动手。"
		elif s.heat>=.49:help="别让这股细汽断了。稻穗一亮透，就能揭盖。"
		if not s.fan and s.heat<.49:pin(v,s.FIREBOX.get_center(),s.FIREBOX.has_point(s.hover),HONEY)
	Ink.drop(v,Vector2(32,464),tint,5.)
	v.label_text(Vector2(46,470),s.caption(),20,tint,true)
	ear(v,s)
	v.label_text(Vector2(31,516),help,16,COOL if hot else HONEY,true)
	if done and moving:Ink.action(v,s.ACTION,"←","揭开竹盖",false,HONEY)
	else:Ink.action(v,s.ACTION,"E",action,s.ACTION.has_point(s.hover) or s.fan,HONEY)
