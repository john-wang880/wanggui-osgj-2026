extends RefCounted

const Hud := preload("res://hud_ink.gd")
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

static func name_box(g,r) -> Rect2:
	var p:=marker(g,r)
	var at:Vector2=(r.place(r.goal)-g.cam)*g.zoom_factor
	var tag:=p
	if p.is_equal_approx(at):
		tag.y-=49
		var head:Vector2=(g.drawn_hero-g.cam)*g.zoom_factor-Vector2(0,53)
		if absf(tag.x-head.x)<76 and absf(tag.y-head.y)<59:
			tag.x+=86 if tag.x<800 else -86
	else:tag-=p.direction_to(at)*17.
	return Rect2(tag-Vector2(45,18),Vector2(90,36))

static func stone(v,g,r) -> void:
	var p:=marker(g,r)
	var at:Vector2=(r.place(r.goal)-g.cam)*g.zoom_factor
	var ready:bool=r.rising(g)
	var accent:=JADE if ready else WARM
	var box:=name_box(g,r)
	var tag:=box.get_center()
	if not p.is_equal_approx(at):
		var dir:=p.direction_to(at)
		var wing:=dir*10.
		var arrow:=p+dir*Vector2(43,24)
		var stroke:=PackedVector2Array([arrow-wing.rotated(.7),arrow,arrow-wing.rotated(-.7)])
		v.draw_polyline(stroke,WASH,6.,true)
		v.draw_polyline(stroke,accent,3.,true)
	elif absf(tag.x-p.x)>60:
		var end:=tag-Vector2(signf(tag.x-p.x)*36,-10)
		v.draw_line(p+Vector2(0,-12),end,WASH,2.5,true)
		v.draw_line(p+Vector2(0,-12),end,accent,1.,true)
	Ink.wash(v,tag,Vector2(74,32),.93)
	if ready:
		Hud.Light.wash(v,tag,Vector2(68,31),0.,Color("#47ffbc42"))
		plume(v,tag-Vector2(24,0),-.42,JADE)
	v.center(tag+Vector2(9 if ready else 0,6),r.stops()[r.goal],17,accent,true)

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
	if r.shadow.best>0.:
		var gap:float=r.time-r.shadow.best
		if absf(gap)<.005:line+="    追平纪录"
		else:line+=("    快了 %.2f 秒" if gap<0. else "    慢了 %.2f 秒")%absf(gap)
	elif r.record:line+="    新纪录"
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
	progress(v,g,r)
	if r.mode!=r.APPROACH:r.shadow.hud(v)
	var words:="按住空格或这里连跑    ·    青羽亮起时松手借风"
	if r.mode==r.APPROACH:words="先到"+str(r.stops()[0])+"旁   ·   按住空格跟上"
	if r.mode==r.RUN:
		if r.rising(g):words="松手借风" if r.following() else "点青羽或按空格借风"
		elif r.breathing>0.:words="缓口气，等金圈变青"
		elif r.tailwind>0. and r.boosted==r.goal:words="顺风！"
		elif r.following():words="连跑中   ·   等青羽亮起"
		elif g.scene_walk.destination==r.place(r.goal):words="等金圈变青，再按空格借风"
		else:words="按住空格连跑   ·   点金圈跑向"+str(r.stops()[r.goal])
	if r.frozen:words="暂停中   ·   按空格继续"
	var center:Vector2=r.ACTION.get_center()
	var accent:=JADE if r.rising(g) else SNOW
	Ink.wash(v,center,Vector2(maxf(175.,words.length()*14.+76.),54),.88)
	v.center(center+Vector2(0,6),words,18,accent,true)
	if r.rising(g) and not r.frozen:
		var half:=words.length()*9.+22.
		for side in [-1.,1.]:plume(v,center+Vector2(side*half,0),-.41,JADE)
	Ink.wash(v,Vector2(65,509),Vector2(147,65),.85)
	Ink.action(v,r.EXIT,"Esc","收起",false,SNOW)

static func progress(v,g,r) -> void:
	var start:=Vector2(32,66)
	var full:=244.
	var length:float=r.lengths[-1]
	var bird_x:=full*minf(1.,r.time/r.limit())
	var ratio:=0.
	if r.goal>0:
		var b:Vector2=r.place(r.goal)
		var leg:Vector2=b-r.place(r.goal-1)
		var along:=clampf(1.+(g.hero-b).dot(leg)/leg.length_squared(),0.,1.)
		ratio=lerpf(r.lengths[r.goal-1],r.lengths[r.goal],along)/length
	Ink.wash(v,Vector2(123,31),Vector2(286,98),.9)
	if r.mode==r.RUN:
		v.label_text(Vector2(27,35),"阿澄  %.1f 秒"%r.time,17,WARM,true)
		v.label_text(Vector2(165,35),"白鹭  %.1f 秒"%r.limit(),17,SNOW,true)
	else:
		v.label_text(Vector2(27,36),"与鹭同归",21,SNOW,true)
		v.label_text(Vector2(203,35),"去起点" if r.mode==r.APPROACH else "迈步起跑",16,WARM,true)
	v.draw_line(start,start+Vector2(full,0),Color("#c4e3dd8c"),1.25,true)
	v.draw_line(start,start+Vector2(full*ratio,0),WARM,2.,true)
	for i in r.stops().size():
		var pin:=start+Vector2(full*r.lengths[i]/length,0)
		Ink.drop(v,pin,WARM if i<r.goal else Color("#a1c8be"),4.)
	var player:=start+Vector2(full*ratio,0)
	Hud.Light.wash(v,player,Vector2(23,23),0,Color("#ffc64a9a"))
	Ink.drop(v,player,Color("#ffcb73"),8.)
	Ink.drop(v,player,SNOW,4.)
	plume(v,start+Vector2(bird_x,-13),-.3,SNOW)
