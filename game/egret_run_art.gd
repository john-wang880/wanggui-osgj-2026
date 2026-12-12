extends RefCounted

const Bird := preload("res://skiff_egret.gd")
const Ink := preload("res://glance_ink.gd")
const WASH := Color("#0a2728ed")
const WARM := Color("#ffe3a7")
const SNOW := Color("#fff5d9")
const JADE := Color("#adebd0")
const RUST := Color("#943e30")

static func marker(g,race) -> Vector2:
	var p:Vector2=(race.place(race.goal)-g.cam)*g.zoom_factor
	return p.clamp(Vector2(54,116),Vector2(904,407))

static func plume(v,p:Vector2,angle:float,tint:Color) -> void:
	v.draw_set_transform(p,angle)
	v.draw_colored_polygon(PackedVector2Array([Vector2(-14,3),Vector2(-8,-1),Vector2(-2,-3),Vector2(11,-1),Vector2(5,3),Vector2(3,2),Vector2(4,4),Vector2(-4,5)]),tint)
	v.draw_line(Vector2(-17,5),Vector2(7,-1),Color("#905a35"),1.,true)
	v.draw_set_transform(Vector2.ZERO)

static func bird(v,g,r) -> void:
	var n:int=r.stops().size()-1
	var end:bool=r.time>=r.limit()
	if r.mode!=r.RUN or end:
		var ground:Vector2=(r.place(n if end else 0)-g.cam)*g.zoom_factor
		var point:=ground+Vector2(45,-14)
		v.draw_texture_rect(Bird.STANDING,Rect2(point.x-18,point.y-60,36,61),false)
		return
	var here:float=r.lengths[-1]*r.time/r.limit()
	var i:=1
	while i<n and r.lengths[i]<here:i+=1
	var t:float=inverse_lerp(r.lengths[i-1],r.lengths[i],here)
	var a:Vector2=r.place(i-1)
	var b:Vector2=r.place(i)
	var surface:Vector2=(a.lerp(b,t)-g.cam)*g.zoom_factor
	var height:=75.+32.*sin(PI*t)+3.*sin(r.time*10.)
	var center:=surface+Vector2(32.*cos(t*PI),-height)
	var frame:int=Bird.WING_ORDER[floori(r.time*7.)%4]
	var src:=Rect2(300*frame,0,300,300)
	var scale:=1. if b.x>a.x else -1.
	v.draw_set_transform(surface,0.,Vector2(scale,.21))
	v.draw_texture_rect_region(Bird.WINGS,Rect2(-42,-44,84,84),src,Color("#1a393c6c"))
	v.draw_set_transform(center,0.,Vector2(scale,1.))
	v.draw_texture_rect_region(Bird.WINGS,Rect2(-42,-44,84,84),src)
	v.draw_set_transform(Vector2.ZERO)

static func stone(v,g,r) -> void:
	var p:=marker(g,r)
	var at:Vector2=(r.place(r.goal)-g.cam)*g.zoom_factor
	var ready:bool=r.rising(g)
	var accent:=JADE if ready else WARM
	var tag:=p
	if p.is_equal_approx(at):
		tag.y-=49
		var head:Vector2=(g.drawn_hero-g.cam)*g.zoom_factor-Vector2(0,53)
		if absf(tag.x-head.x)<76 and absf(tag.y-head.y)<59:
			tag.x+=86 if tag.x<800 else -86
	else:
		var dir:=p.direction_to(at)
		var wing:=dir*10.
		var arrow:=p+dir*Vector2(43,24)
		var stroke:=PackedVector2Array([arrow-wing.rotated(.7),arrow,arrow-wing.rotated(-.7)])
		v.draw_polyline(stroke,WASH,6.,true)
		v.draw_polyline(stroke,accent,3.,true)
		tag-=dir*17.
	v.draw_texture_rect(g.pocket.WASH,Rect2(tag-Vector2(46,17),Vector2(92,34)),false)
	v.center(tag+Vector2(0,6),r.stops()[r.goal],17,accent,true)

static func scoreboard(v,g,r) -> void:
	v.draw_rect(Rect2(0,0,960,540),Color("#081e2277"))
	var box:=Rect2(238,107,484,313)
	g.wayslip.Ink.paper(v,g.wayslip,box)
	var wins:bool=r.time<=r.limit()
	var pen:Color=g.wayslip.PEN
	v.center(Vector2(480,160),"与 鹭 同 归",27,pen,true)
	for sign_ in [-1,1]:
		v.draw_line(Vector2(480+sign_*83,150),Vector2(480+sign_*177,150),Color("#92704099"),1.)
		Ink.drop(v,Vector2(480+sign_*177,150),RUST,4.)
	v.draw_texture_rect_region(Bird.WINGS,Rect2(277,180,90,90),Rect2(0,0,300,300))
	v.center(Vector2(509,214),"我先到了，给你留半边屋檐。" if wins else "檐下的白鹭已等了我一会儿。",18,pen,true)
	v.center(Vector2(506,255),"阿澄  %.2f 秒      白鹭  %.2f 秒" % [r.time,r.limit()],18,RUST,true)
	var line:String=r.stops()[0]+"出发    ·    最快 %.2f 秒" % r.best(g)
	if r.record:line+="    新纪录"
	v.center(Vector2(480,305),line,16,pen,true)
	v.draw_line(Vector2(297,329),Vector2(663,329),Color("#92704077"),1.)
	v.center(r.AGAIN.get_center()+Vector2(0,6),"R  再跑一回",18,RUST,true)
	v.center(r.LEAVE.get_center()+Vector2(0,6),"E  收起",18,pen,true)

static func draw(v,g,r) -> void:
	if r.mode==r.SCORE:
		scoreboard(v,g,r)
		return
	bird(v,g,r)
	stone(v,g,r)
	var x:=33.
	v.draw_texture_rect(g.pocket.WASH,Rect2(10,11,296,75),false)
	v.label_text(Vector2(x,42),"与鹭同归",20,SNOW,true)
	var line: String="去起点" if r.mode==r.APPROACH else ("迈步起跑" if r.mode==r.READY else "%.1f 秒" % r.time)
	v.label_text(Vector2(204,42),line,16,WARM,true)
	if r.mode==r.RUN:
		v.draw_texture_rect(g.pocket.WASH,Rect2(780,15,164,43),false)
		v.center(Vector2(862,43),"白鹭  %.1f 秒" % r.limit(),16,SNOW,true)
	v.draw_line(Vector2(x,63),Vector2(279,63),Color("#fff6d798"),1.)
	for i in r.stops().size():
		var p:=Vector2(x+246.*r.lengths[i]/r.lengths[-1],63)
		Ink.drop(v,p,WARM if i<r.goal else Color("#9aaca2"),5.)
	plume(v,Vector2(x+246.*minf(1.,r.time/r.limit()),58),-.38,SNOW)
	var words:="空格或点金圈起跑   ·   变青时借风"
	if r.mode==r.APPROACH:words="先到"+str(r.stops()[0])+"旁   ·   空格跟上"
	if r.mode==r.RUN:
		if r.rising(g):words="空格   借风冲刺"
		elif r.breathing>0.:words="缓口气，等金圈变青"
		elif r.tailwind>0. and r.boosted==r.goal:words="顺风！"
		elif g.scene_walk.destination==r.place(r.goal):words="等金圈变青，再按空格借风"
		else:words="点金圈或按空格   ·   跑向"+str(r.stops()[r.goal])
	if r.frozen:words="暂停中   ·   按空格继续"
	v.draw_texture_rect(g.pocket.WASH,r.ACTION,false)
	v.center(r.ACTION.get_center()+Vector2(0,6),words,18,JADE if r.rising(g) else SNOW,true)
	v.draw_texture_rect(g.pocket.WASH,r.EXIT,false)
	v.center(r.EXIT.get_center()+Vector2(0,5),"Esc  收起",15,SNOW)
