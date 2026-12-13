extends RefCounted

# The doorway sits between two shelves. The panel behind the tea tray and
# the lattice beyond the stove have separate footholds on the pavement.
# The net and bamboo shade beside the home entrance have their own uses.
const HOME := Rect2(236,229,153,169)
const DOOR := Rect2(1199,227,90,185)
const PANEL := Rect2(1326,267,59,64)
const GATE := Rect2(1465,269,48,124)
const KETTLE := Rect2(1400,297,58,54)
const LATTICE := preload("res://assets/tea_lattice.svg")
const SHADOW := Color("#351e14ac")
const BRASS := Color("#f8be6c")
const DOORS := {"home":HOME,"tea":DOOR,"gateface":PANEL,"gate":GATE}

static func hit(at:Vector2) -> String:
	if HOME.has_point(at):return "home"
	if DOOR.has_point(at):return "tea"
	if PANEL.has_point(at):return "gateface"
	if GATE.has_point(at):return "gate"
	return ""

static func paint(v,open:bool) -> void:
	# The awning and its post belong to the background. Leave them in front.
	var base:=GATE.position
	v.draw_rect(GATE.grow(2),SHADOW)
	v.draw_rect(GATE,Color("#211b15"))
	if open:
		var alley:Texture2D=v.g.lattice_gate.YARD
		var crop:Rect2=v.photo_crop(Rect2(Vector2.ZERO,alley.get_size()),GATE)
		v.draw_texture_rect_region(alley,GATE,crop,Color("#c8d2ba"))
		v.draw_texture_rect(LATTICE,Rect2(base,Vector2(8,GATE.size.y)),false,Color("#ab8b67"))
		v.draw_line(base+Vector2(9,0),base+Vector2(9,123),BRASS,1.3,true)
	else:
		v.draw_texture_rect(LATTICE,GATE,false)
	v.draw_line(base+Vector2(-1,1),base+Vector2(-1,124),Color("#784b32"),2,true)
	v.draw_line(base+Vector2(48,1),base+Vector2(48,124),Color("#462a1c"),2,true)
	v.draw_line(base+Vector2(-4,124),base+Vector2(49,124),Color("#271a14"),5,true)
	v.draw_line(base+Vector2(-4,123),base+Vector2(49,123),Color("#846046"),2,true)
	v.draw_line(base+Vector2(-4,122),base+Vector2(43,122),Color("#cf9760"),.9,true)
	v.draw_line(base-Vector2(1,1),base+Vector2(48,-1),Color("#4b2d1f"),5,true)
	v.draw_line(base-Vector2(2,2),base+Vector2(48,-2),Color("#866044"),1.2,true)
	v.draw_colored_polygon(PackedVector2Array([base,base+Vector2(48,0),base+Vector2(48,14),base+Vector2(0,30)]),Color("#15151552"))

static func frame(g,p:Vector2) -> Vector2:
	# Raise the view gradually as the east bank enters frame. Keep the
	# black kettle and fire below the minimap while looking for them.
	var s=g.wayslip
	if not s.opened(g) or s.route(g)!="east":return p
	if g.room=="street" and s.current(g)==4:
		p.y-=clampf(p.y-150.,0.,113.)*smoothstep(855.,1045.,g.drawn_hero.x)
	elif g.room=="tea" and (s.current(g)==5 or (s.moon.back(g) and not s.moon.found(g))):
		p.y-=clampf(p.y-53.,0.,113.)
	return p
