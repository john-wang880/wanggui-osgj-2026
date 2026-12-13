extends RefCounted

# The swallow is a suggestion, never a motor. Four short courses cross the
# wind without clipping either headland. A different clean route counts too.
const BENDS := [Vector2(692,397),Vector2(445,187),Vector2(417,395)]
const Ink:=preload("res://glance_ink.gd")
const WHITE:=Color("#fff6d6")
const SHADOW:=Color("#204741")
var leg:=0

func restore(state:Dictionary)->void:
	var at=state.get("tack",0)
	leg=clampi(at,0,BENDS.size()) if at is int else 0

func homeward(g,b)->bool:
	return not b.inside_reach and b.dock(g.world)==2 and b.sail.clean_leg \
		and g.world.get("skiff_sail",false) and not g.notes.has("skiff_tack")

func available(g,b)->bool:
	return b.sail.raised and homeward(g,b) and b.nearby()!=1

func target(b)->Vector2:
	return BENDS[leg] if leg<BENDS.size() else b.BERTHS[1]

func guide(g,b)->void:
	if leg<BENDS.size() and b.pos.distance_squared_to(BENDS[leg])<13.*13. and available(g,b):
		leg+=1
		b.keep(g)

func follow(g,b)->bool:
	if not available(g,b) or b.deck.grip!=0 or b.sail.dragging or b.course.tracing:return false
	b.atlas.clear()
	b.head_for(target(b))
	return true

func hit(g,b,wet:Vector2)->bool:
	if wet.distance_squared_to(target(b)-Vector2(0,12))>28.*28.:return false
	return follow(g,b)

func hint(g,b)->String:
	if not available(g,b):return ""
	if b.aim.is_finite() and b.sail.from_bow(b)<32.:
		return "风迎面来。点燕子的倒影，斜着借风。"
	if not b.anchored and (b.aim.is_finite() or b.pos.distance_to(b.BERTHS[2])>46.):return ""
	match leg:
		0:return "回南市，得斜着走。点水上的燕影，借一程侧风。"
		1:return "燕子往对面折了。换一边迎风。"
		2:return "再折一回。帆脚别放得太松。"
	return "靛布就在前面。这回能靠到染坊了。"

func land(g,b,site:int)->bool:
	if site!=1 or b.sail.distance<=350. or not homeward(g,b):return false
	g.fact("skiff_tack")
	return true

func draw(v,g,b,frame:Transform2D)->void:
	if b.deck.close or b.atlas.showing or not available(g,b):return
	var at:=target(b)
	var phase:float=g.age*4.5
	var tilt:=sin(phase)*.09
	var flying:=at-Vector2(0,21+2.*sin(phase*.7))
	var span:=9.+sin(phase)*5.
	var wing:=PackedVector2Array([Vector2(-19,-span),Vector2(-8,-span*.72),Vector2(0,-2),Vector2(8,-span*.72),Vector2(19,-span),Vector2(10,-span*.38),Vector2(4,1),Vector2(6,9),Vector2(0,5),Vector2(-7,9),Vector2(-4,1),Vector2(-10,-span*.38)])
	v.draw_set_transform_matrix(frame*Transform2D(tilt,flying+Vector2(0,2)))
	v.draw_colored_polygon(wing,SHADOW)
	v.draw_set_transform_matrix(frame*Transform2D(tilt,flying))
	v.draw_colored_polygon(wing,WHITE)
	v.draw_set_transform_matrix(frame*Transform2D(.0,Vector2(1,.33),.0,at))
	v.draw_arc(Vector2.ZERO,16.+1.8*sin(phase*.7),.32,TAU-.32,26,WHITE,2.,true)
	v.draw_set_transform_matrix(frame)
	Ink.drop(v,at,Ink.HONEY,5.)
