extends RefCounted

const SERIF := preload("res://assets/NotoSerifSC-SemiBold.otf")
const Chart := preload("res://town_chart_art.gd")
const Ink := preload("res://glance_ink.gd")
const MINT := Color("#a5ddcd")
const BRASS := Color("#f6d299")
const PAPER := Color("#fff1d3")
const RED := Color("#ffaf86")
static var landmark: GradientTexture2D

static func spot(v, large: bool, at: Vector2) -> void:
	if not landmark:
		landmark = Chart.stamp([0.,.27,.48,.66,1.],[PAPER,PAPER,Color("#283936"),Color("#283936"),Color("#28393600")])
	var size := Vector2(11,11) if large else Vector2(8.5,8.5)
	v.draw_texture_rect(landmark,Rect2(at-size*.5,size),false)

static func title(m, at: Vector2, label: String, size: int, tint := PAPER) -> void:
	m.draw_string(SERIF,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

static func rim(m, rect: Rect2, tint: Color) -> void:
	m.draw_rect(rect,tint,false,1.)
	for x in [rect.position.x,rect.end.x]:
		for y in [rect.position.y,rect.end.y]:
			var dx := 1 if x==rect.position.x else -1
			var dy := 1 if y==rect.position.y else -1
			m.draw_rect(Rect2(Vector2(x,y)+Vector2(dx*2,dy*2)-Vector2.ONE*1.5,Vector2(3,3)),BRASS)

static func sheet(m,v) -> void:
	var large: bool=m.cached_expanded
	if m.first_fold:
		Ink.wash(v,Vector2(102,10),Vector2(143,53),.92)
		v.draw_texture_rect(preload("res://assets/river_compass.svg"),Rect2(m.fold.COMPASS-Vector2(24,24),Vector2(48,48)),false)
		title(v,Vector2(52,24),m.bank if not m.bank.is_empty() else m.Places.NAMES[m.room],15)
		title(v,Vector2(120,23),"按住 M",13,MINT)
		return
	if not m.cached_open:
		Ink.wash(v,Vector2(146,10),Vector2(85,44),.84)
		title(v,Vector2(104,19),"M  地图",14)
		return
	var paper: Rect2=m.paper_rect()
	var name: String=m.Places.NAMES[m.room]
	if large:
		v.draw_texture_rect(m.PAPER,Rect2(Vector2(2,4),m.OPEN_SIZE),false,Color("#211b167b"))
		v.draw_texture_rect(m.PAPER,Rect2(Vector2.ZERO,m.OPEN_SIZE),false,Color("#0b292bfb"))
	else:
		v.draw_texture_rect(preload("res://assets/reed_chart.svg"),Rect2(-8,-8,184,113),false)
	v.draw_rect(paper,Color("#183b3a"))
	if large:m.Names.banks(m,paper)
	m.draw_painted_map(v,paper)
	if not large:
		title(v,Vector2(17,19),m.bank if not m.bank.is_empty() else name,15)
		if m.reading_map:
			title(v,Vector2(90,18),"点开地图",14,BRASS)
		else:
			title(v,Vector2(95,18),"按住",14,MINT)
			v.draw_arc(Vector2(137,13),9.5,0,TAU,32,BRASS,1.,true)
			title(v,Vector2(131,18),"M",13,BRASS)
		return
	rim(v,paper.grow(1),Color("#eecb88b3"))
	Ink.drop(v,Vector2(21,21),BRASS,6.)
	title(v,Vector2(36,28),name,19,BRASS)
	var edge := 48.+SERIF.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
	v.draw_line(Vector2(edge,21),Vector2(354,21),Color("#dbbe873f"),1.)
	title(v,Vector2(390,26),"Esc  收图" if m.fold.latched else "松开 M 收图",15,BRASS if m.fold.CLOSE.has_point(m.fold.hover) else PAPER)
	var words: String=m.picker.feedback
	var id:String=m.fold.preview(m)
	if m.aiming and not id.is_empty():words="J / K 换地名    E 落签   ·   "+m.g.Mark.landmark_name(m.g,id)
	elif not id.is_empty():words="点地名落签   ·   "+m.g.Mark.landmark_name(m.g,id)
	elif m.fold.dragging: words="松手落签，移出图外取消"
	elif m.aiming: words="J / K 地名    方向键移笔    E 落签"
	elif words=="": words="点地名或拖动落签    Tab 用键盘" if m.fold.latched else "点按或拖动落签    Tab 用键盘"
	var tint := RED if m.picker.rejected and not m.fold.dragging and not m.aiming and id.is_empty() else PAPER
	if not id.is_empty() and m.preview_route.id==id:
		if m.preview_route.blocked:
			words=m.g.Mark.landmark_name(m.g,id)+"   ·   从这边走不过去"
			tint=RED
		elif m.preview_route.waiting:
			words=m.g.Mark.landmark_name(m.g,id)+"   ·   正在找路……"
	if m.fold.can_go(m):
		if not m.aiming:
			var near: String=m.g.map_mark.get("near","")
			if not m.fold.confirmed(m).is_empty():words="再点「"+near+"」就动身"
			else:words = "落签处  ·  "+near if near!="" else "选好了落脚处。"
		var hot: bool = m.fold.GO.has_point(m.fold.hover)
		var place: Vector2 = m.fold.GO.get_center()
		if hot: preload("res://room_light.gd").wash(v,place,Vector2(106,34),0,Color("#ffd68845"))
		v.draw_arc(place-Vector2(48,1),12,0,TAU,36,BRASS,1.3,true)
		title(v,place-Vector2(54,-4),"O",15,BRASS)
		title(v,place-Vector2(26,-5),"走到这里",17,PAPER if hot else BRASS)
	elif not m.aiming and not m.fold.dragging:
		var origin:=Vector2(385,277)
		v.draw_colored_polygon(PackedVector2Array([origin+Vector2(0,-8),origin+Vector2(6,6),origin+Vector2(0,3),origin+Vector2(-6,6)]),PAPER)
		v.draw_colored_polygon(PackedVector2Array([origin+Vector2(0,-5),origin+Vector2(4,4),origin+Vector2(0,1),origin+Vector2(-4,4)]),m.GOLD)
		title(v,Vector2(401,282),"我在这里",14,MINT)
	title(v,Vector2(19,282),words,16,tint)
