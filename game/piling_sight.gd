extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Quay:=preload("res://quay_ink.gd")
const STROKE:=Rect2(752,478,179,49)

# Work on the same split charcoal mask as a freehand stroke. Locating a
# break must never darken it, including on a half-finished sheet from disk.
static func gap(p,g)->Vector2i:
	var marks:Array=p.masks(g)
	for row in [p.row,1-p.row]:
		for i in p.PIECES:
			if (int(marks[row])&(1<<i))==0:return Vector2i(row,i)
	return Vector2i(-1,-1)

static func locate(p,g,shade:=false)->void:
	if p.lifted or not p.mounted or p.ready(g) or p.rubbing or p.direction!=0:return
	var start:=gap(p,g)
	if start.x<0:return
	p.row=start.x
	var pitch:float=p.SHEET.size.x/p.PIECES
	var x:float=p.SHEET.position.x+(start.y+.5)*pitch
	p.set_pen(x)
	p.message="炭头底下，白印还断着。"
	if not shade:return
	p.message=""
	p.touch(g,p.pen)
	for i in range(start.y+1,mini(start.y+5,p.PIECES)):
		x+=pitch
		p.stroke(g,Vector2(x,p.groove(p.row,x)))
	g.persist()

static func command(p,g)->String:
	if p.lifted:return "合上拓片" if p.return_to=="journal" else "收好拓片"
	if not p.mounted:return "贴上薄纸"
	return "揭下拓片" if p.ready(g) else "找断口"

static func actions(v,p,g)->void:
	var t=p.thread
	var help:String=p.message
	var hint:=""
	if p.lifted:
		Ink.wash(v,p.CLOSE.get_center(),Vector2(142,78),.8)
		Ink.action(v,p.CLOSE,"Esc","合起",p.CLOSE.has_point(p.hover),Quay.PAPER)
		if t.may_ask(g):
			Ink.action(v,t.ASK,"O","拿给沈娘看",t.ASK.has_point(p.hover),Quay.GOLD)
		if help=="":
			if g.notes.has("piling_twist"):help="反捻的红丝，是爹给自家粗缆留的记号。"
			elif t.found(g):help="两股麻反着捻，缝里夹着一根细细的红丝。"
			else:help="宽印里翘着一截麻头。"
		if not t.found(g):hint="捏住它往右抽　·　也可以按住 D"
	else:
		Quay.heading(v,"西渡 · 空桩",p.CLOSE,"离开",p.hover)
		if not p.mounted:
			if help=="":help="这根桩上，缆绳磨过的地方凹了下去。"
			hint="摸摸凹处，或把左边的薄纸拖到桩上。"
			if p.holding_paper:
				help="把两道旧痕都盖住。"
				hint="松手贴纸。"
			else:
				for row in 2:
					var x:float=clampf(p.hover.x,303.,640.) if p.SHEET.has_point(p.hover) else 315.
					var point:=Vector2(x,p.groove(row,x))
					var hot:bool=absf(point.y-p.hover.y)<24. and p.SHEET.has_point(p.hover)
					if hot:Ink.ring(v,point,Quay.CREAM)
					Ink.drop(v,point,Quay.NIGHT,6.)
					Ink.drop(v,point,Quay.CREAM,4.)
		elif p.ready(g):
			help="两道缆痕都齐了。"
			hint="捏住右边的纸角，往左揭。"
		else:
			if help=="":help="沿着凹处擦，一粗一细的印子就出来了。"
			hint="拖动炭头　·　上下换槽，左右横擦"
			Ink.action(v,STROKE,"空格","擦一段",STROKE.has_point(p.hover),Quay.GOLD)
	if p.return_to=="walk" and g.world.get("piling_lines_lent",false):
		var button:Rect2=g.piling_lines.ENTRY
		Ink.wash(v,button.get_center(),Vector2(140,62),.9)
		Ink.action(v,button,"Y","拿绳样试槽",button.has_point(p.hover),Quay.BLUE)
	Ink.action(v,p.ACTION,"E",command(p,g),p.ACTION.has_point(p.hover),Quay.GOLD)
	var y:=508 if hint=="" else 486
	Ink.drop(v,Vector2(205,y-6),Quay.GOLD,5.)
	var size_:=19
	while size_>14 and v.SERIF.get_string_size(help,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x>509.:size_-=1
	v.label_text(Vector2(218,y),help,size_,Quay.PAPER,true)
	if not hint.is_empty():v.label_text(Vector2(219,518),hint,16,Quay.GOLD,true)
