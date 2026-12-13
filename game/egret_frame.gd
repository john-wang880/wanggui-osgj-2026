extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Chart := preload("res://town_chart_art.gd")
const WATER := Color("#0a2425")
const VEIL := Color("#0e242455")
const SHEET := Color("#fff1ce")
const SEEK := Rect2(594,16,175,36)
const REACH := 157.

static func near(b) -> bool:
	return b.bird.subject().distance_squared_to(b.pos)<=REACH*REACH

static func outline(pad,b) -> Rect2:
	return pad.camera()*b.bird.silhouette()

static func framed(pad,b) -> bool:
	return near(b) and pad.FRAME.encloses(outline(pad,b))

static func approach(b) -> bool:
	return not near(b) and not b.sail.raised and b.bird.pose()!=2

static func seek(pad,g) -> void:
	var b=g.skiff
	if pad.drag:return
	if near(b):
		pad.eye=b.bird.subject()
		pad.bound(g)
		pad.words=""
	elif approach(b):
		pad.leave(g)
		b.bird.look(g,b)

static func pointing(v,box:Rect2,subject:Vector2) -> void:
	# Keep the feather on the sight line to the bird, even beyond the screen.
	var half := box.size*.5
	var to := subject-box.get_center()
	var tip := box.get_center()+to/maxf(.01,maxf(absf(to.x)/half.x,absf(to.y)/half.y))
	var along := to.normalized()
	var side := along.orthogonal()
	Ink.Light.wash(v,tip,Vector2(44,31),0.,Color("#072825be"))
	for sign_ in [-1,1]:
		var spread:Vector2 = side*sign_
		var wing := PackedVector2Array([tip+along*13,tip-along*13+spread*11,tip-along*6])
		v.draw_colored_polygon(wing,Ink.HONEY if sign_==1 else SHEET)

static func rim(v,box:Rect2,ready:bool) -> void:
	var tint := Ink.HONEY if ready else SHEET
	v.draw_rect(Rect2(0,0,960,box.position.y),VEIL)
	v.draw_rect(Rect2(0,box.end.y,960,451-box.end.y),VEIL)
	v.draw_rect(Rect2(0,box.position.y,box.position.x,box.size.y),VEIL)
	v.draw_rect(Rect2(box.end.x,box.position.y,960-box.end.x,box.size.y),VEIL)
	for dx in [-1.,1.]:
		for dy in [-1.,1.]:
			var d:=Vector2(dx,dy)
			var p:=box.get_center()+d*box.size*.5
			var corner:=PackedVector2Array([p-Vector2(dx*36,0),p,p-Vector2(0,dy*36)])
			v.draw_polyline(corner,Ink.SHADOW,4,true)
			v.draw_polyline(corner,tint,2,true)
			if ready:
				Ink.Light.wash(v,p,Vector2(39,38),0.,Color("#f7ce7955"))
				Ink.drop(v,p-d*7,Ink.SHADOW,5.)
				Ink.drop(v,p-d*7,Ink.HONEY,4.)

static func draw(v,g,pad) -> void:
	var b=g.skiff
	var ready := framed(pad,b)
	var place:Vector2 = pad.camera()*b.bird.subject()
	var box:Rect2 = pad.FRAME
	rim(v,box,ready)
	if not box.encloses(outline(pad,b)):pointing(v,box,place)
	Chart.mist(v,Rect2(0,0,960,76),Color(WATER,.9),Color(WATER,0.))
	Ink.heading(v,"白 鹭",Vector2(111,40),SHEET)
	if near(b) or approach(b):
		Ink.action(v,SEEK,"F","对准鸟影" if near(b) else "划近些",SEEK.has_point(pad.hover),SHEET)
	Ink.action(v,pad.CLOSE,"Esc","放下",pad.CLOSE.has_point(pad.hover),SHEET)
	Chart.mist(v,Rect2(0,404,960,47),Color(WATER,0.),WATER)
	v.draw_rect(Rect2(0,451,960,89),WATER)
	var line := "往羽尖指的方向挪一挪，让白鹭落进框里。"
	if ready:
		line=["它一只脚立在水里。要不要等它低头？","嘴尖上，有一尾银亮的小鱼！","两只翅膀都展开了。"][b.bird.pose()]
	elif not near(b):
		line="离得太远，先放下本子，往它那边划一段。"
		if b.bird.pose()==2:line="它飞远了。等它落下，再跟过去。"
		elif b.sail.raised:line="风把船带远了。放下本子，按 F 收帆再靠近。"
	if pad.asleep:line="本子搁在膝上。点一下，接着画。"
	v.label_text(Vector2(31,480),line,18,v.CREAM,true)
	v.label_text(Vector2(32,516),"轻点白鹭起稿　·　拖动画面或用方向键挪框" if ready else "拖动画面或用方向键挪框",14,v.MINT)
	if not pad.pages(g).is_empty():
		Ink.action(v,pad.OTHER,"Tab","翻看旧画",pad.OTHER.has_point(pad.hover),SHEET)
	if ready:
		Ink.action(v,pad.ACTION,"E","起稿",true,Ink.HONEY)
		Ink.wash(v,Vector2(480,387),Vector2(153,37),.76)
		Ink.heading(v,pad.NAMES[b.bird.pose()],Vector2(480,396),SHEET)
