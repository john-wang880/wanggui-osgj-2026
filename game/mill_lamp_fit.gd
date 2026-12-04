extends RefCounted

const LOW:=0
const HIGH:=1
const HAND:=-1
var cursor:=LOW
var placed:=HAND
var comparing:=false
var hint_level:=0
var feedback:=""

static func carried(world:Dictionary)->bool:
	return world.get("lamp",false) and world.get("lamp_seat","bag")=="bag"

func open(g)->void:
	if not carried(g.world):return
	cursor=LOW
	hint_level=0
	placed=HAND
	comparing=false
	feedback="木托还在我手上。门框上有只钩，脚边的木头淋得发黑。"
	g.screen="lamp_fit"
	g.moving=false

func on_key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		# While inspecting, the lamp never leaves the player's inventory.
		placed=HAND
		comparing=false
		g.screen="walk"
		return
	if k==KEY_H:
		hint_level=mini(3,hint_level+1)
		feedback=g.Hints.CLUES.lamp_fit[hint_level] if hint_level<3 else "A 看低槽，E 放下。再按 E 取回，R 把绳口贴到断钩边。高钩上的灯可以先摘下来。"
		return
	hint_level=0
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		cursor=LOW if k in [KEY_A,KEY_LEFT] else HIGH
		comparing=false
		feedback=""
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		touch(g)
	elif k==KEY_R:
		inspect(g)

func touch(g)->void:
	comparing=false
	if placed==cursor:
		placed=HAND
		feedback="我把木托接回手里。"
		return
	if placed!=HAND:
		feedback="木托还在低槽，得先提起来。" if placed==LOW else "灯还挂在高钩，得先把它摘下来。"
		return
	placed=cursor
	g.play_foley(preload("res://assets/wood_slide.wav") if placed==LOW else preload("res://assets/lamp_glass.wav"))
	if placed==HIGH:
		feedback="墙上亮了。光擦过木梁，脚边的门槽还在暗处。" if g.world.lit else "提梁挂得住。木托下空着，连一处搁脚的地方也没有。"
		return
	feedback="木托落得很稳。光贴着槽缝，一直照到木板下沿。" if g.world.lit else "灯芯还是暗的。托底的两只角，刚好落进那两道浅印。"
	g.fact("lamp_imprint")
	if g.world.lit:g.world["mill_fit_lit"]=true
	g.persist()

func inspect(g)->void:
	comparing=false
	if cursor==HIGH:
		feedback="高钩挑在梁外，底下是空的。"
		return
	if placed==LOW:
		feedback="指肚沿着托边一抹，两头都和木头上的凹印齐平。"
		return
	if placed==HIGH:
		feedback="湿木上浮出两道浅白印，一左一右。"
		return
	g.mill_rope.open(g)

func confirm_rope(g)->void:
	comparing=true
	feedback="绳端贴着断钩，一面起毛，一面正好挨着磨亮的铁口。"
	g.world["mill_fit_rope"]=true
	g.world["iron_examined"]=true
	g.fact("mill_iron")
	g.persist()
