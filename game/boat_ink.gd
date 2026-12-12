extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const Chart:=preload("res://town_chart_art.gd")
const Fish:=preload("res://watermark_ink.gd")
const PAPER:=preload("res://assets/piling_paper.webp")
const TABLE:=Color("#0a2224")
const SHEEN:=Color("#fff3d398")
const CORNERS:=[Vector2(.05,.06),Vector2(.95,.06),Vector2(.95,.94),Vector2(.05,.94)]
static var engraved:=PackedVector2Array()
const GRAIN:=Color("#6241215e")
const FOLD:=Color("#805f39bb")

# Map the paper fibres once per panel, letting the paper's grain turn
# with the fold instead of sprinkling unrelated strokes on every frame.
static func face(v,points:PackedVector2Array,base:Color,over:=false)->void:
	var shade:=PackedColorArray()
	var uv:=PackedVector2Array()
	for p in points:
		uv.append(CORNERS[uv.size()])
		var value:=clampf((443.-p.x)*.00051+(272.-p.y)*.00086,-.19,.17)
		shade.append(base.lightened(value) if value>0 else base.darkened(-value))
	v.draw_polygon(points,shade,uv,PAPER)
	if over:v.draw_polyline(points,SHEEN,1.,false)

static func fish(v,at:Vector2,size:Vector2,rotation:float,ink:Color)->void:
	v.draw_set_transform(at,rotation,size)
	if engraved.is_empty():
		for stroke in [Fish.FIN,Fish.BACK,Fish.BELLY,Fish.GILL,Fish.TAIL,Fish.WING]:
			for i in stroke.size()-1:
				engraved.append(stroke[i])
				engraved.append(stroke[i+1])
		for col in 3:
			for row in 2:
				var c:=Vector2(-33+col*29,-12+row*19)
				for i in 5:
					engraved.append(c+Vector2.from_angle(-.89+i*.356)*11.)
					engraved.append(c+Vector2.from_angle(-.89+(i+1)*.356)*11.)
	v.draw_multiline(engraved,ink,4.,true)
	v.draw_circle(Vector2(-92,-6),7.,ink,true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

static func pull(v,p:Vector2,side:int,held:bool)->void:
	var dir:=Vector2(side,0)
	var anchor:=p+dir*21-Vector2(0,15)
	var ink:=Ink.HONEY if held else Ink.GREEN
	Light.wash(v,anchor+dir*9,Vector2(43,32),0.,Color("#301f12ca"))
	Ink.drop(v,p,Color("#563522"),6.)
	Ink.drop(v,p,ink,4.)
	v.draw_line(anchor-dir*10,anchor+dir*18,ink,1.65,true)
	var tip:=anchor+dir*19
	v.draw_polyline(PackedVector2Array([tip-dir*6-Vector2(0,5),tip,tip-dir*6+Vector2(0,5)]),ink,1.65,true)

static func paper(v,g,b)->void:
	var t:float=b.spread
	var tilt:float=b.angle if t>=1. else 0.
	var open:=maxf(tilt,0.)
	var close:=maxf(-tilt,0.)
	var show:bool=g.world.get("boat_fish_out",false)
	var left:Vector2=b.LEFT.lerp(Vector2(252,207+11*tilt),t)
	var right:Vector2=b.RIGHT.lerp(Vector2(711,193+10*tilt),t)
	var l:=Vector2(335,269).lerp(Vector2(363,322-13*tilt),t)
	var r:=Vector2(626,259).lerp(Vector2(595,308-13*tilt),t)
	var low:=Vector2(479,368).lerp(Vector2(476,345-4*tilt),t)
	var ridge:=Vector2(480,213).lerp(Vector2(482,237-54*open-4*close),t)
	var lip:=Vector2(468,285).lerp(Vector2(484,294+28*open-39*close),t)
	var valley:=Vector2(492,260).lerp(Vector2(488,254-48*open-10*close),t)
	Light.wash(v,Vector2(480,342),Vector2(194,51),0.,Color("#391a0ab2"))
	v.draw_colored_polygon(PackedVector2Array([left+Vector2(8,9),l+Vector2(6,12),low+Vector2(7,14),r+Vector2(9,12),right+Vector2(12,12),valley]),Color("#532c155d"))
	face(v,[left,ridge,valley,l],Color("#dfd5bd"))
	face(v,[ridge,right,r,valley],Color("#fff6cf"))
	face(v,[left,valley,lip,l],Color("#aa9678"))
	face(v,[valley,right,r,lip],Color("#d0b485"))
	v.draw_polyline(PackedVector2Array([left,ridge,right]),SHEEN,1.75,true)
	if t>.12:
		var peak:=ridge+Vector2(0,lerpf(5,-85+33*open-19*close,t))
		var crease:=valley+Vector2(0,12)
		face(v,[valley.lerp(left,.43),peak,crease],Color("#d7bd97"),true)
		face(v,[peak,valley.lerp(right,.48),crease],Color("#fffae7"),true)
		v.draw_line(peak,crease,Color("#fff7d77a"),1.5,true)
		if not show and t>.46:
			var mid:=valley.lerp(lip,.47).lerp(right,.39)
			fish(v,mid,Vector2(.24+.135*open,.12+.22*open),-.24,Color("#714c2af5"))
	face(v,[left,lip,low,l],Color("#fff8dc"),true)
	face(v,[lip,right,r,low],Color("#ebd6ae"),true)
	v.draw_polyline(PackedVector2Array([left,lip,right]),Color("#fff1cf"),2.4,true)
	v.draw_line(lip,low,GRAIN,1.6,true)
	v.draw_line(left.lerp(lip,.64),l.lerp(low,.36),GRAIN,1.,true)
	v.draw_line(right.lerp(lip,.57),r.lerp(low,.42),SHEEN,1.1,true)
	if t<.25:
		fish(v,lip.lerp(low,.48).lerp(r if show else l,.4),Vector2(.26 if show else -.26,.18),-.12,Color("#654c2aab"))
	elif show and t>.52:
		var center:=lip.lerp(low,.43).lerp(r,.5)-Vector2(0,7+10*close)
		fish(v,center,Vector2(.27+.16*close,.20+.15*close-.10*open),-.32,FOLD)
	if t<1.:
		if b.side>=0:pull(v,right,1,b.side==1)
		if b.side<=0:pull(v,left,-1,b.side==-1)

static func draw(v,g,b)->void:
	v.draw_texture_rect(b.BOARD,Rect2(0,0,960,540),false)
	paper(v,g,b)
	Chart.mist(v,Rect2(0,0,960,92),Color(TABLE,.88),Color(TABLE,0.))
	Chart.mist(v,Rect2(0,366,960,106),Color(TABLE,0.),Color(TABLE,.99))
	v.draw_rect(Rect2(0,472,960,68),TABLE)
	Ink.heading(v,"豆子的纸船",Vector2(152,47),v.CREAM)
	Ink.action(v,b.EXIT,"Esc","放下",false,v.MINT)
	var line:String=b.words
	var opened:bool=b.spread>=1. and b.side==0
	if line.is_empty():
		if opened:line="豆子伸出一根手指，顺着船舷摸到了鱼尾巴。" if g.world.get("boat_fish_out",false) else "两头撑开了。豆子弯下腰，往船舱里瞧。"
		else:line="豆子把纸叠成一只菱角。「姐，你捏一头，我捏一头。」"
	if b.side!=0 and b.spread>=.86:line="两头都撑开了。松手吧。"
	v.label_text(Vector2(36,448),line,21,v.CREAM,true)
	Ink.action(v,b.REVERSE,"R","重新合上" if opened else "翻面",false,Ink.GREEN)
	if opened:
		v.label_text(Vector2(219,510),"上下拖动看船里船外   /   W  S",16,v.MINT)
		Ink.action(v,b.POCKET,"E","交给豆子收好",false,Ink.HONEY)
	else:
		v.label_text(Vector2(219,510),"捏住上面一只纸角，往外拉",16,v.MINT)
		Ink.action(v,b.POCKET,"E","一起撑开",false,Ink.HONEY)
