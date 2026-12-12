extends RefCounted

const Plates:=preload("res://painting_cache.gd")
const NOTE:="ran_with_egret"
const RED:=Color("#963e2c")
const GOLD:=Color("#ffdeb0")
const RICE:=Color("#fff4d8")
const RULE:=Color("#98613f77")
const PAPER:=Rect2(142,80,676,380)
const ART:=Rect2(164,102,261,335)
const READ:=Rect2(465,335,315,45)
const AGAIN:=Rect2(456,390,172,44)
const LEAVE:=Rect2(650,390,140,44)

static func turn(g,r) -> void:
	if not g.notes.has(NOTE):return
	r.close(g)
	g.play_foley(g.repair_drawer.RUSTLE)
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find(NOTE)

static func scene(v,card:Rect2) -> void:
	var bridge:=Plates.fetch("res://assets/tea_sight_bridge.webp")
	var bird:=Plates.fetch("res://assets/egret_flying.webp")
	var crop:Rect2=v.photo_crop(Rect2(Vector2.ZERO,bridge.get_size()),card)
	v.draw_texture_rect_region(bridge,card,crop,Color("#bfccc1"))
	var large:=card.size.y>140.
	var size:=Vector2(227,213) if large else Vector2(78,73)
	var center:=card.get_center()+Vector2(8,-35) if large else card.get_center()
	v.draw_texture_rect(bird,Rect2(center-size*.5,size),false)

static func scoreboard(v,g,r) -> void:
	var slip=g.wayslip
	var pen:Color=slip.PEN
	var wins:bool=r.time<=r.limit()
	v.draw_rect(Rect2(0,0,960,540),Color("#06191bc2"))
	slip.Ink.paper(v,slip,PAPER)
	v.draw_rect(ART.grow(4),Color("#b38c5b"))
	v.draw_rect(ART.grow(3),RICE)
	scene(v,ART)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(ART.position,Vector2(231,68)),false)
	v.label_text(ART.position+Vector2(17,35),"柳 桥 水 街",17,RICE,true)
	# A small lacquer seal at the hinge between the print and the letter.
	var seal:=Vector2(422,366)
	v.draw_set_transform(seal,-.08)
	v.draw_rect(Rect2(-17,-25,34,50),RED)
	v.draw_rect(Rect2(-15,-23,30,46),GOLD,false,1.2,true)
	v.center(Vector2(0,-4),"望",19,RICE,true)
	v.center(Vector2(0,17),"归",19,RICE,true)
	v.draw_set_transform(Vector2.ZERO)
	v.label_text(Vector2(464,133),"与 鹭 同 归   ·   "+str(r.stops()[0])+"出发",16,RED,true)
	v.label_text(Vector2(462,184),"先到家了" if wins else "白鹭先到",34,pen,true)
	v.label_text(Vector2(465,220),"这回换我给你留半边屋檐。" if wins else "它收着翅膀，在檐下等了我一会儿。",17,pen,true)
	v.draw_line(Vector2(466,240),Vector2(779,240),RULE,1.,true)
	v.label_text(Vector2(465,271),"阿澄  %.2f 秒"%r.time,18,RED,true)
	v.label_text(Vector2(635,271),"白鹭  %.2f 秒"%r.limit(),18,pen,true)
	var line:="最快  %.2f 秒"%r.best(g)
	if r.shadow.best>0.:
		var gap:float=r.time-r.shadow.best
		if absf(gap)<.005:line+="     追平纪录"
		else:line+=("     快了 %.2f 秒" if gap<0. else "     慢了 %.2f 秒")%absf(gap)
	elif r.record:line+="     新纪录"
	v.label_text(Vector2(466,308),line,16,pen,true)
	if g.notes.has(NOTE):
		v.draw_texture_rect(slip.PAPER,READ,false,Color("#2b5657"))
		v.center(READ.get_center()+Vector2(0,6),"Tab    翻到白鹭那一页",17,RICE,true)
	else:
		v.draw_line(Vector2(466,346),Vector2(779,346),RULE,1.,true)
		v.label_text(Vector2(466,375),"青羽亮起时松手，再按住接着跑。",16,pen,true)
	v.center(AGAIN.get_center()+Vector2(0,6),"R   再跑一回",18,RED,true)
	v.center(LEAVE.get_center()+Vector2(0,6),"E   收起",18,pen,true)
