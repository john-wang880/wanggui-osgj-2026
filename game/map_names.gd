extends RefCounted

const Seal:=preload("res://map_seals.gd")
const Ink:=preload("res://glance_ink.gd")
const FACE:=preload("res://assets/NotoSerifSC-SemiBold.otf")
const NEEDLE:=preload("res://assets/river_compass.svg")
const BIRD:=preload("res://assets/egret_flying.webp")
const CREAM:=Color("#fff6d4")
const GOLD:=Color("#ffdda4")

# Narrow rooms leave space on the two margins. Keep the path itself to scale.
static func banks(m,paper:Rect2)->void:
	var inset:float=m.offset.x-paper.position.x
	if inset<16.:return
	var y:=paper.get_center().y
	for sign_ in [-1.,1.]:
		var x:float=paper.get_center().x+sign_*(paper.size.x-inset)*.5
		var side:=Rect2(x-inset*.5,paper.position.y,inset,paper.size.y)
		m.draw_texture_rect(m.PAPER,side,false,Color("#112b2bce"))
		if inset<60.:continue
		for step in [-1.,1.]:
			m.draw_line(Vector2(x,y+step*81),Vector2(x,y+step*50),Color("#cbbf8373"),1.)
			Ink.drop(m,Vector2(x,y+step*44),Color("#e5c988be"),3.7)
		var size_:=minf(inset*.8,78.)
		var at:=Vector2(x,y)
		if sign_<0.:
			m.draw_texture_rect(NEEDLE,Rect2(at-Vector2.ONE*size_*.5,Vector2.ONE*size_),false,Color(1,1,1,.86))
			m.draw_string(FACE,Vector2(x-12,y+5),"北",HORIZONTAL_ALIGNMENT_CENTER,24,14,GOLD)
		else:
			var span:=BIRD.get_size()*size_/BIRD.get_width()
			m.draw_texture_rect(BIRD,Rect2(at-span*.5,span),false,Color("#e0d3a7b8"))

static func layout(m)->Array[Dictionary]:
	var labels:Array[Dictionary]=[]
	var used:Array[Rect2]=[]
	var area:Rect2=m.paper_rect().grow(-3)
	if m.cached_expanded:
		used.append(Rect2(m.map_point(m.g.hero)-Vector2(8,8),Vector2(16,16)))
	for b in m.g.hotspots:
		var name_:String=m.g.Mark.landmark_name(m.g,b.id,m.cached_expanded)
		if name_.is_empty():continue
		var pt:Vector2=m.map_point(b.p)
		var margin:=Vector2.ONE*Seal.radius(b.id,m.cached_expanded)
		used.append(Rect2(pt-margin,margin*2.))
		if not m.cached_expanded and m.room=="street" and b.id not in ["home","bridge","tea","lamp"]:name_=""
		labels.append({"id":b.id,"title":name_,"point":pt,"box":Rect2()})
	# Reserve every landmark first, including pins that come later in walk order.
	for entry in labels:
		if entry.title.is_empty():continue
		var size_:=15 if m.cached_expanded else 12
		var width:=ceilf(FACE.get_string_size(entry.title,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x)
		var span:=Vector2(width+6.,size_+6.)
		var at:Vector2=entry.point
		var side:=Vector2((span.x+13.)*.5,0)
		var up:=Vector2(0,(span.y+14.)*.5)
		var best:=INF
		var choice:=Rect2()
		for delta:Vector2 in [-up,up,side,-side,side-up*.72,-side-up*.72,side+up*.72,-side+up*.72,up*1.9,-up*1.9]:
			var corner:Vector2=(at+delta-span*.5).round().clamp(area.position,area.end-span)
			var box:=Rect2(corner,span)
			var score:=box.get_center().distance_squared_to(at)
			# Leave the open water between the two piers clear for precise drops.
			if m.room=="street" and at.y>area.get_center().y and (at.x-area.get_center().x)*delta.x<0:
				score+=span.x*span.x
			if score>=best or used.any(func(other:Rect2)->bool:return other.intersects(box)):continue
			best=score
			choice=box
		# Tight corners such as the market entry need a longer leader line.
		if best==INF and m.cached_expanded:
			for dy in range(-60,61,10):
				for dx in range(-90,91,10):
					var offset:=Vector2(dx,dy)
					if offset.length_squared()>=best:continue
					var box:=Rect2((at+offset-span*.5).round(),span)
					if not area.encloses(box):continue
					if used.any(func(other:Rect2)->bool:return other.intersects(box)):continue
					best=offset.length_squared()
					choice=box
		if choice.has_area():
			used.append(choice)
			entry.box=choice
	return labels

static func draw(m,v)->void:
	var labels:Array[Dictionary]=m.legends
	var hover:String=m.fold.preview(m)
	var size_:=15 if m.cached_expanded else 12
	for entry in labels:
		var box:Rect2=entry.box
		if not box.has_area():continue
		var at:=box.get_center()
		Ink.wash(v,at,Vector2(box.size.x*.74+5.,box.size.y*.86),.55)
		var pos:Vector2=(at+Vector2(-box.size.x*.5+3.,size_*.35)).round()
		v.draw_string_outline(FACE,pos,entry.title,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,3,Color("#102422ed"))
		var hot:bool=entry.id==hover
		v.draw_string(FACE,pos,entry.title,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,GOLD if hot else CREAM)
		if hot:
			var start:=Vector2(box.position.x+3.,box.end.y)
			v.draw_line(start,start+Vector2(box.size.x-6.,0),GOLD,1.5,true)
		var end:Vector2=entry.point.clamp(box.position,box.end)
		if end.distance_squared_to(entry.point)>100.:
			v.draw_line(entry.point,end,GOLD,1.,true)
	for entry in labels:
		var pos:Vector2=entry.point
		if m.cached_expanded and Seal.SIGNS.has(entry.id):
			Seal.emblem(v,pos,entry.id,entry.id==hover)
		elif m.cached_expanded and entry.id in ["exit","sheet","shed_table","southbridge","loft_window","winch","yard_hook0","board_post"]:
			Ink.drop(v,pos,Ink.SHADOW,7.)
			Ink.drop(v,pos,GOLD,5.4)
			Ink.drop(v,pos,Color("#934728"),3.)
		else:m.Ink.spot(v,m.cached_expanded,pos)
