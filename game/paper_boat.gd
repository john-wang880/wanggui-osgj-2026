extends RefCounted

static var BOARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/folding_board.webp")
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const EXIT:=Rect2(820,18,116,37)
const REVERSE:=Rect2(31,486,168,39)
const POCKET:=Rect2(722,481,205,45)
const LEFT:=Vector2(467,175)
const RIGHT:=Vector2(493,175)
const PULL:=132.0
var side:=0
var spread:=0.0
var grip_x:=0.0
var words:=""

func open(g)->void:
	if not g.world.get("kept_paper",false) or g.notes.has("paper_boat"):return
	g.screen="paper_boat";side=0
	spread=1.0 if g.world.get("boat_open",false) else 0.0
	words=""

func drop_grip(g)->void:
	side=0
	spread=1.0 if g.world.get("boat_open",false) else 0.0

func turn(g)->void:
	side=0;spread=0
	if g.world.get("boat_open",false):
		g.world.erase("boat_open");words="我把船轻轻合上。还可以翻一面。"
	else:
		g.world["boat_fish_out"]=not g.world.get("boat_fish_out",false)
		words="这边折出去，鱼就贴着船舷。" if g.world.boat_fish_out else "鱼纹转回里头了。"
	g.play_foley(RUSTLE);g.persist()

func opened(g)->void:
	side=0;spread=1;g.world["boat_open"]=true
	words="豆子：鱼探出头来了！" if g.world.get("boat_fish_out",false) else "豆子：低下头看，它藏在船肚里！"
	g.play_foley(RUSTLE);g.persist()

func pocket(g)->void:
	if not g.world.get("boat_open",false) or not g.world.get("kept_paper",false):return
	g.world["paper_boat_face"]="outside" if g.world.get("boat_fish_out",false) else "inside"
	for k in ["boat_open","boat_fish_out","kept_paper"]:g.world.erase(k)
	if g.world.get("folding_vat_paper",false):g.world.erase("folding_vat_paper");g.fact("vat_boat")
	g.fact("paper_boat");g.play_foley(RUSTLE)
	g.say("豆子","等到了水边，我叫它先下去。","他捏着两头，把纸船轻轻收进袖口。")
	g.persist()

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:drop_grip(g);g.screen="walk";return
	if side!=0:return
	if k==KEY_R:turn(g)
	elif k in [KEY_ENTER,KEY_E,KEY_SPACE]:
		if spread>=1:pocket(g)
		else:opened(g)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if side!=0:spread=clampf(side*(at.x-grip_x)/PULL,0,1)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if EXIT.has_point(at):drop_grip(g);g.screen="walk";return
		if REVERSE.has_point(at):turn(g);return
		if spread>=1:
			if POCKET.has_point(at) or Rect2(354,217,249,116).has_point(at):pocket(g)
			return
		if minf(at.distance_to(LEFT),at.distance_to(RIGHT))<=35:
			side=-1 if at.x<480 else 1
			grip_x=at.x;words="豆子捏住另一头，等我往外拉。"
		elif Rect2(394,231,172,62).has_point(at):turn(g)
	elif side!=0:
		var distance:=side*(at.x-grip_x)
		if distance>=PULL*.86:opened(g)
		else:
			drop_grip(g)
			words="我和豆子的手碰到一起了。两只手得分开。" if distance<0 else "两层纸还贴着。豆子仍捏着另一头。"

func face(v,points:PackedVector2Array,color:Color)->void:
	var shades:=PackedColorArray()
	for p in points:
		var glow:=clampf((540-p.x)*.00012+(285-p.y)*.00033,-.09,.10)
		shades.append(color.lightened(glow) if glow>=0 else color.darkened(-glow))
	v.draw_polygon(points,shades)
	var box:=Rect2(points[0],Vector2.ZERO)
	for p in points:box=box.expand(p)
	for i in 175:
		var seed_x:=fposmod(i*.618034,1.0)
		var seed_y:=fposmod(i*.414214+i*i*.037,1.0)
		var a:=box.position+Vector2(seed_x,seed_y)*box.size
		var b:=a+Vector2(1.5+i%8,-1.5+sin(i*.83))
		if Geometry2D.is_point_in_polygon(a,points) and Geometry2D.is_point_in_polygon(b,points):
			v.draw_line(a,b,Color("#725f3b30") if i%4==0 else Color("#fff6d835"),.8,true)

func fish(v,at:Vector2,scale_:Vector2,ink:=Color("#776742cd"))->void:
	v.draw_set_transform(at,-.12,scale_)
	v.fish_watermark(ink)
	v.draw_set_transform(Vector2.ZERO)

func paper(v,g)->void:
	var t:=spread
	var a:=LEFT.lerp(Vector2(252,207),t)
	var b:=RIGHT.lerp(Vector2(711,193),t)
	var l:=Vector2(335,269).lerp(Vector2(363,322),t)
	var r:=Vector2(626,259).lerp(Vector2(595,308),t)
	var low:=Vector2(479,368).lerp(Vector2(476,345),t)
	var ridge:=Vector2(480,213).lerp(Vector2(482,237),t)
	var lip:=Vector2(468,285).lerp(Vector2(484,294),t)
	var valley:=Vector2(492,260).lerp(Vector2(488,254),t)
	var shadow:=PackedVector2Array([a+Vector2(3,9),l+Vector2(5,11),low+Vector2(6,14),r+Vector2(7,12),b+Vector2(4,8),valley])
	v.draw_colored_polygon(shadow,Color("#63463055"))
	face(v,[a,ridge,valley,l],Color("#d2c099"))
	face(v,[ridge,b,r,valley],Color("#f0deac"))
	face(v,[a,valley,lip,l],Color("#96805d"))
	face(v,[valley,b,r,lip],Color("#b39b72"))
	if t>.12:
		var sail_top:=ridge+Vector2(0,lerpf(5,-85,t))
		var crease:=valley+Vector2(0,12)
		face(v,[valley.lerp(a,.43),sail_top,crease],Color("#c8ad82"))
		face(v,[sail_top,valley.lerp(b,.48),crease],Color("#f6e9c3"))
		v.draw_line(sail_top,crease,Color("#fff7d77a"),1.5,true)
	if not g.world.get("boat_fish_out",false) and t>.46:
		fish(v,valley.lerp(lip,.52).lerp(b,.39),Vector2(.64,.25),Color("#514931e0"))
	face(v,[a,lip,low,l],Color("#edd9ad"))
	face(v,[lip,b,r,low],Color("#dfc397"))
	v.draw_polyline(PackedVector2Array([a,lip,b]),Color("#fff1cf"),2.5,true)
	v.draw_line(lip,low,Color("#a7885d77"),1.4,true)
	v.draw_line(a.lerp(lip,.64),l.lerp(low,.36),Color("#ac97672c"),1.0,true)
	v.draw_line(b.lerp(lip,.57),r.lerp(low,.42),Color("#fff2c959"),1.2,true)
	if g.world.get("boat_fish_out",false):
		fish(v,lip.lerp(low,.48).lerp(r,.33),Vector2(.76,.41))
	elif t<.3:
		fish(v,lip.lerp(low,.48).lerp(l,.38),Vector2(-.65,.38),Color("#8b795b81"))

func draw(v,g)->void:
	v.draw_texture_rect(BOARD,Rect2(0,0,960,540),false)
	paper(v,g)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,435,73),false)
	v.label_text(Vector2(31,46),"豆子的纸船",27,v.CREAM,true)
	v.draw_rect(EXIT,Color("#293a32ed"));v.center(EXIT.get_center()+Vector2(0,6),"放下　Esc",15,v.CREAM)
	v.rect(0,432,960,108,Color("#283a32f5"))
	var line:=words
	if line=="":
		if spread>=1:line="豆子伸出一根手指，顺着船舷摸到了鱼尾巴。" if g.world.get("boat_fish_out",false) else "两头撑开了。豆子弯下腰，往船舱里瞧。"
		else:line="豆子把纸叠成一只菱角。「姐，你捏一头，我捏一头。」"
	v.label_text(Vector2(34,472),line,21,v.CREAM,true)
	v.draw_rect(REVERSE,Color("#3d5146"));v.center(REVERSE.get_center()+Vector2(0,6),"R　重新合上" if spread>=1 else "R　把纸翻面",16,v.CREAM)
	if spread>=1:
		v.draw_rect(POCKET,Color("#e4cea1"));v.center(POCKET.get_center()+Vector2(0,6),"E　交给豆子收好",17,Color("#313a2c"))
	else:v.label_text(Vector2(229,512),"捏住顶上的一只尖角，朝外拉　／　E 一起撑开",16,v.MINT)
