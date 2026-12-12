extends RefCounted
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const Chart:=preload("res://town_chart_art.gd")
const GREEN:=Color("#0b2224")
const WARM:=Color("#ffefac")
const PAGE:=Rect2(33,478,261,42)
const PETALS:=Rect2(552,478,161,42)
const REPEAT:=Rect2(566,484,127,48)

static func heading(v,pool)->void:
	Light.wash(v,Vector2(87,17),Vector2(193,92),0.,Color(GREEN,.95))
	Light.wash(v,Vector2(916,12),Vector2(184,80),0.,Color(GREEN,.94))
	Ink.heading(v,"捎花归" if pool.petals.active else "放纸船",Vector2(125,45),v.CREAM)
	Ink.action(v,pool.BACK,"Esc","起身",false,v.CREAM)

static func aim(v,pool)->void:
	var origin:Vector2=pool.boat
	if pool.drag.length()<12.:
		Ink.ring(v,origin+Vector2(0,24),WARM)
		return
	var direction:Vector2=pool.drag.normalized()
	var normal:=direction.orthogonal()
	var start:Vector2=pool.stroke()
	var length:float=clampf(pool.drag.length(),64.,123.)
	var tip:=origin+direction*length
	for i in 4:
		var f:=.38+.145*i
		var p:Vector2=origin.lerp(tip,f)
		v.draw_circle(p,3.,Color("#182c25af"),true,-1,true)
		v.draw_circle(p,1.8,WARM,true,-1,true)
	var arrow:=PackedVector2Array([tip-direction*10-normal*6,tip,tip-direction*10+normal*6])
	v.draw_polyline(arrow,Color("#183934"),4.,true)
	v.draw_polyline(arrow,WARM,2.1,true)
	Ink.drop(v,start,WARM,5.)
	for r in [10.,16.]:
		v.draw_arc(start,r,direction.angle()-1.03,direction.angle()+1.03,16,WARM,1.8,true)

static func draw(v,g,pool)->void:
	var waiting:bool=pool.phase==pool.Phase.IN_HAND
	var playing:bool=pool.phase==pool.Phase.AFLOAT
	var ready:bool=playing and pool.inside_sieve()
	heading(v,pool)
	if waiting:
		for side in [-1.,1.]:
			Ink.drop(v,pool.boat+Vector2(side*43,-4),WARM,5.)
	elif playing and not pool.resting:
		if pool.down.is_finite():aim(v,pool)
		if ready:
			var r:=67.+2.*sin(g.age*7.)
			for i in 4:
				v.draw_arc(pool.BASKET,r,i*PI*.5+.2,i*PI*.5+1.35,19,Ink.HONEY,2.25,true)
	Chart.mist(v,Rect2(0,384,960,93),Color(GREEN,0.),GREEN)
	v.draw_rect(Rect2(0,477,960,63),GREEN)
	var line:String=pool.words
	if line.is_empty() and pool.petals.active:line=pool.petals.hint()
	if line.is_empty():line="纸船顺着水纹走。豆子守着右边的竹筛。"
	if playing:
		if pool.resting:line="纸船停在这儿。点一下水面，接着放船。"
		elif pool.down.is_finite():line="朝想去的地方划。松开手，等水纹追上船尾。"
		elif ready:
			line="船进筛了。快叫豆子提起来！"
			if pool.petals.active and pool.petals.mask!=pool.petals.FULL:line="还有花瓣留在水里。现在提筛也能接住纸船。"
	v.label_text(Vector2(36,457),line,20,v.CREAM,true)
	var tip:="点一下石阶上的纸船。"
	if playing:tip="划船身或点水面   /   方向键选一侧，E 拨水"
	elif pool.offers_petals(g):
		tip="豆子问：「要不要再捎一船花？」"
		if pool.has_page(g):
			tip=""
			Ink.action(v,PAGE,"Tab","翻看夹着花的那页",false,Ink.HONEY)
		Ink.action(v,PETALS,"F","捎一船花",false,pool.petals.PINK)
	v.label_text(Vector2(36,508),tip,16,v.MINT)
	if playing and not pool.resting:Ink.action(v,REPEAT,"R","重放",false,v.MINT)
	if waiting:Ink.action(v,pool.HAND,"E","放纸船下水",false,Ink.HONEY)
	elif pool.resting:Ink.action(v,pool.HAND,"E","接着放船",false,Ink.HONEY)
	elif playing:Ink.action(v,pool.HAND,"空格","提筛",ready,Ink.HONEY)
	else:Ink.action(v,pool.HAND,"R","再放一次",false,Ink.HONEY)
