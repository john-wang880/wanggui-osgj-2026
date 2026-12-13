extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const Paint := preload("res://painting_cache.gd")
const LANTERN := preload("res://assets/lamp_body.tres")
const TURN := Rect2(787,18,157,36)
const FATHER := Rect2(607,18,166,36)
const BACK := Rect2(838,480,106,36)
const FRAME := Rect2(0,0,960,540)
const NIGHT := Color("#081c21")
# Both iron hooks are visible only with the roof included in the crop.
const HOOKS := {"high":Vector2(332,42),"low":Vector2(755,256)}
const POSTS := {"high":Vector2(592,89),"low":Vector2(629,224)}
var hover := Vector2.INF
var carry:=preload("res://mill_lantern.gd").new()

func open(g,side:String,at_post:=false)->void:
	carry.cancel()
	carry.at_post=at_post
	g.look_view=side
	g.screen="sightline"
	hover=Vector2.INF

func can_call(g)->bool:
	return not carry.lifting and g.Mill.can_escort(g) and g.local_spots.has("father")

func key(g,k:Key)->void:
	if carry.key(g,k):return
	if k in [KEY_R,KEY_ESCAPE,KEY_E,KEY_ENTER]:g.screen="walk"
	elif k==KEY_F and can_call(g):
		g.screen="walk"
		g.chosen_spot=""
		g.scene_walk.visit(g,"father")
		g.scene_walk.to_gangway=true
	elif k==KEY_TAB:g.look_view="boat_view" if g.look_view=="child_view" else "child_view"

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	hover=p
	if carry.pointer(g,e,p):return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:key(g,KEY_ESCAPE)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if FATHER.has_point(p):key(g,KEY_F)
			elif TURN.has_point(p):key(g,KEY_TAB)
			elif BACK.has_point(p):key(g,KEY_E)

static func lamp(v,hook:Vector2,size:float)->void:
	var wick:=hook+Vector2(0,size*.63)
	Ink.Light.lantern(v,wick,size*2.2)
	v.draw_texture_rect(LANTERN,Rect2(hook-Vector2(.304*size,2),Vector2(size*.61,size)),false)
	Ink.Light.wash(v,wick,Vector2(.29,.34)*size,0.,Color("#ffb34ccc"))
	Ink.Light.wash(v,wick,Vector2(.13,.21)*size,0.,Color("#fff6b8f5"))

static func steps(v,made:bool)->void:
	v.draw_texture_rect_region(Paint.fetch("res://assets/landing_view.png"),FRAME,Rect2(0,0,1536,864),Color("#a2b1be"))
	v.draw_rect(FRAME,Color("#10253547"))
	Ink.Light.wash(v,Vector2(378,428),Vector2(550,224),.06,Color(NIGHT,.54 if made else .84))
	Ink.Light.wash(v,Vector2(53,437),Vector2(231,201),0.,Color("#e78e462b"))

static func shore(v)->void:
	v.draw_texture_rect_region(v.Scenery.fetch("mill"),FRAME,Rect2(822,496,684,385),Color("#93a4b3"))
	v.draw_rect(FRAME,Color("#10253555"))
	for i in POSTS:
		var hook:Vector2=POSTS[i]
		var leg:=hook-Vector2(21,4)
		v.timber(Vector2(leg.x,284),leg,7)
		v.timber(leg-Vector2(2,0),hook-Vector2(0,6),5)
		v.draw_arc(hook-Vector2(0,3),4.,0.,PI,10,Color("#b89c74"),2.,true)
	v.draw_set_transform(Vector2(-69,291),.26)
	v.draw_texture_rect_region(Paint.fetch("res://assets/newboat.png"),Rect2(0,0,1176,388),Rect2(0,170,1680,554),Color("#a2b5b7"))
	v.draw_set_transform(Vector2.ZERO)

# Repaint the wood inside the light pool with its own grain. Vertex alpha
# feathers the edge without a screen copy or a light pass over the water.
static func grain(v,centre:Vector2,angle:float)->void:
	var plate:=Paint.fetch("res://assets/landing_view.png")
	var hot:=Color("#ffda94f2")
	var clear:=Color(hot,0.)
	var colours:=PackedColorArray([hot,clear,clear])
	var scale_:=Vector2(209,66)
	var last:=centre+Vector2(scale_.x,0).rotated(angle)
	for i in range(1,17):
		var next:=centre+(Vector2.from_angle(TAU*i/16.)*scale_).rotated(angle)
		var points:=PackedVector2Array([centre,last,next])
		var uv:=PackedVector2Array()
		for p in points:uv.append(p/Vector2(960,640))
		v.draw_polygon(points,colours,uv,plate)
		last=next

static func pool(v,child:bool,low:bool)->void:
	if not low:return
	var centre:=Vector2(607,434) if child else Vector2(629,284)
	var angle:=-.22 if child else 0.
	if child:grain(v,centre,angle)
	Ink.Light.wash(v,centre,Vector2(300,113),angle,Color("#ef9f423d" if child else "#ef9f425a"))
	Ink.Light.wash(v,centre,Vector2(156,34),angle,Color("#ffd88532" if child else "#ffd88577"))

static func words(child:bool,made:bool,seat:String)->String:
	if not made:return "娘，木板底下还漏着水光呢。" if child else "船拢得过来，台口还没接上。"
	if seat=="low":return "最后一级也亮了。娘，我自己能走。" if child else "灯照着坡脚，船头就停在那道亮处。"
	if seat=="high":return "上头好亮。可我伸出脚，底下还是黑的。" if child else "从船头望得见灯。豆子那头呢？"
	return "娘，下面还有一级吗？" if child else "河面有反光，找不见靠岸的地方。"

func draw(v,g)->void:
	var child:bool=g.look_view=="child_view"
	var made:bool=g.Mill.ready(g.world)
	var seat:String=g.world.get("lamp_seat","bag")
	if child:steps(v,made)
	else:shore(v)
	Art.mist(v,Rect2(0,0,960,127),Color(NIGHT,.8),Color(NIGHT,0.))
	Art.mist(v,Rect2(0,380,960,160),Color(NIGHT,0.),NIGHT)
	if child and carry.active(g):
		carry.paint(v,g,seat,made)
	elif seat in HOOKS:
		pool(v,child,made and seat=="low")
		lamp(v,HOOKS[seat] if child else POSTS[seat],68. if child else 57.)
	Ink.heading(v,"豆子眼里的台阶" if child else "从船头望向岸边",Vector2(142,47),Ink.HONEY)
	if can_call(g):
		Ink.action(v,FATHER,"F","接着搀爹" if g.world.has("gangway_steps") else "去搀爹上船",FATHER.has_point(hover),Ink.HONEY)
	Ink.action(v,TURN,"Tab","到船头看" if child else "到豆子身边",TURN.has_point(hover),v.CREAM)
	Ink.drop(v,Vector2(37,464),Ink.HONEY,5.)
	v.label_text(Vector2(53,470),"豆子" if child else ("沈娘" if g.world.get("crew",false) else "阿澄"),16,Ink.HONEY,true)
	var line:=words(child,made,seat)
	if carry.active(g) and carry.lifting:
		line=words(true,made,carry.target) if carry.target!="" else "姐，等一下。让我瞧瞧你的灯。"
	v.label_text(Vector2(34,508),line,22,v.CREAM,true)
	carry.hint(v,g,child)
	Ink.action(v,BACK,"E","起身",BACK.has_point(hover),v.CREAM)
