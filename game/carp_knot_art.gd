extends RefCounted

static var FISH: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/carp_bookmark.svg")
const Rope := preload("res://net_shed.gd")
const Ink := preload("res://glance_ink.gd")
const Paper := preload("res://wayside_ink.gd")
const IVORY := Color("#fff1cb")
const GOLD := Color("#ffdb85")
const TEAL := Color("#173735")
const ARROWS := ["↑","→","↓","←"]

static func fish(v,point:Vector2,width:float,rot:float) -> void:
	var size:=Vector2(width,width*.60)
	v.draw_set_transform(point+Vector2(2,5),rot)
	v.draw_texture_rect(FISH,Rect2(-size*.5,size),false,Color("#1d0f0abd"))
	v.draw_set_transform(point,rot)
	v.draw_texture_rect(FISH,Rect2(-size*.5,size),false)
	v.draw_set_transform(Vector2.ZERO)

# A simplified carving at street scale keeps the eye and fins legible
# when the much larger painted bookmark would be smaller than a thumb.
static func charm(v,p:Vector2)->void:
	v.draw_set_transform(p,1.19)
	var tail:=PackedVector2Array([Vector2(4,0),Vector2(17,-8),Vector2(15,-1),Vector2(19,6)])
	var body:=PackedVector2Array([Vector2(-18,1),Vector2(-14,-6),Vector2(-5,-9),Vector2(4,-6),Vector2(10,0),Vector2(4,6),Vector2(-5,8),Vector2(-13,6)])
	for shape:PackedVector2Array in [tail,body]:
		v.draw_polyline(shape+PackedVector2Array([shape[0]]),Color("#622912"),3.4,true)
		v.draw_colored_polygon(shape,Color("#ed8b32"))
		v.draw_polyline(shape+PackedVector2Array([shape[0]]),GOLD,1.3,true)
	v.draw_arc(Vector2(-12,0),7.,-.89,.89,10,Color("#97361b"),2.,true)
	for i in 2:v.draw_arc(Vector2(-5+5*i,0),5.,-1.1,1.1,10,Color("#ffdf82"),1.4,true)
	v.draw_circle(Vector2(-11,0),3.,Color("#ffedaa"),true,-1,true)
	v.draw_circle(Vector2(-11,0),1.7,Color("#3b2015"),true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

static func cord(v,chain: PackedVector2Array, thickness:=1.) -> void:
	v.draw_set_transform(Vector2(2,3))
	v.draw_polyline(chain,Color("#1f100ea8"),9*thickness,true)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_polyline(chain,Color("#601b13"),7*thickness,true)
	v.draw_polyline(chain,Color("#ec5224"),5*thickness,true)
	v.draw_set_transform(Vector2(-.7,-1.1)*thickness)
	v.draw_polyline(chain,Color("#ffbc69"),1.5*thickness,true)
	v.draw_set_transform(Vector2.ZERO)

static func bookmark(v,g,hot:bool) -> void:
	var center:Vector2=g.wayslip.carp.MARK.get_center()
	var head:=center-Vector2(3,29)
	cord(v,PackedVector2Array([Vector2(840,50),Vector2(873,64),Vector2(891,89),Vector2(910,165),Vector2(922,298),head]),.44)
	if hot:
		Ink.wash(v,center,Vector2(56,79),.7)
		v.center(Vector2(906,482),"折起" if g.folded_note=="" else "翻回折角",14,IVORY,true)
	fish(v,center,79,1.43)
	v.draw_circle(head,4,Color("#912d16"))
	v.draw_circle(head-Vector2(1,1),2,Color("#ffdc8f"))

static func riddle(v,g,s) -> void:
	var c=s.carp
	if c.found(g):
		v.center(Vector2(823,206),"那条鱼，夹进了手记。",16,s.PEN,true)
		v.draw_texture_rect(FISH,Rect2(784,217,79,47),false)
	else:
		v.center(Vector2(823,197),"三颗浮子吊半空，",17,s.PEN,true)
		v.center(Vector2(823,224),"网眼底下没水声。",17,s.PEN,true)
		v.center(Vector2(823,251),"哪条鱼，猫也咬不动？",16,s.RUST,true)
	v.center(Vector2(823,286),"PgUp   翻回正面",14,s.PEN)
	var action:="L  看书签" if c.found(g) else ("L  摸摸网结" if c.near(g) else "L  找找看")
	v.center(s.COMPARE.get_center()+Vector2(0,5),action,15,s.RUST,true)

static func reward(v,g,c) -> void:
	v.draw_rect(Rect2(0,0,960,540),Color("#10262ac0"))
	Paper.paper(v,g.wayslip,Rect2(228,75,504,396))
	v.center(Vector2(480,137),"网眼里的一尾鱼",28,TEAL,true)
	fish(v,Vector2(480,226),239,-.09)
	# The name is cut into the belly. Use the same type as the journal seal.
	v.draw_circle(Vector2(468,239),16,Color("#682311"))
	v.draw_circle(Vector2(468,239),14,Color("#ffcd77"))
	v.center(Vector2(468,246),"澄",18,Color("#893319"),true)
	v.center(Vector2(480,333),"鱼肚上有个小小的「澄」字。",18,g.wayslip.PEN,true)
	v.center(Vector2(480,366),"把它系在手记旁，伸手一拉，就能翻回折角。",17,g.wayslip.PEN,true)
	v.draw_texture_rect(g.piling.PAPER,c.TAKE,false,TEAL)
	v.center(c.TAKE.get_center()+Vector2(0,7),"E   翻开手记",19,IVORY,true)

static func play(v,g,c) -> void:
	var p:Vector2=c.KNOT
	var t:float=c.progress
	v.draw_texture_rect(Rope.KNOTS,Rect2(0,-52,960,640),false,Color("#a6bfd0"))
	if c.found(g):
		reward(v,g,c)
	else:
		Ink.wash(v,Vector2(480,28),Vector2(304,54),.88)
		v.center(Vector2(480,37),"顺着红绳，绕开网结",21,IVORY,true)
		for i in 4:
			var at:Vector2=c.fish_at((i+1)*c.STEP)
			if i==c.next_step():
				var b:float=(i+1)*c.STEP
				for j in range(1,8):
					Ink.drop(v,c.fish_at(lerpf(t,b,j/8.)),GOLD,3.)
				Ink.wash(v,at,Vector2(42,42),.89)
				v.draw_arc(at,21,0,TAU,36,GOLD,1.6,true)
				v.center(at+Vector2(0,7),ARROWS[i],21,GOLD,true)
			elif i>c.next_step():Ink.drop(v,at,IVORY,4)
		var line:=PackedVector2Array([p-Vector2(21,5)])
		for i in 69:
			var angle:=lerpf(TAU,t,i/68.)
			line.append(p+Vector2.from_angle(PI+angle)*(39-angle*1.9))
		var at:Vector2=c.fish_at(t)
		var rot:=t-PI*.12
		line.append(at+Vector2(50,0).rotated(rot))
		cord(v,line)
		fish(v,at,131 if c.dragging else 123,rot)
		Ink.wash(v,Vector2(480,511),Vector2(353,53))
		v.center(Vector2(480,516),c.words if c.words!="" else "拖动小鱼绕一圈，或依次按亮起的方向键。",17,IVORY,true)
	v.Hud.tag(v,c.BACK,true)
	v.center(c.BACK.get_center()+Vector2(0,6),"Esc  放下",16,IVORY)
