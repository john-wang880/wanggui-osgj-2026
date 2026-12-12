extends RefCounted

# Stone paving, the two work platforms and the boards along the water.
# Separate strips leave the open boat well, worktable and fish traps solid.
const FLOOR=[
	Rect2(110,278,1347,137), Rect2(62,359,124,68),
	Rect2(15,416,128,228), Rect2(14,616,164,55), Rect2(140,626,1250,46),
	Rect2(101,665,1333,100), Rect2(75,682,66,71),
	Rect2(459,403,91,242), Rect2(244,548,247,86),
	Rect2(1009,406,146,236), Rect2(1103,553,253,91),
	Rect2(1415,603,107,127), Rect2(1380,650,70,100)
]
static var spread:=PackedVector2Array([Vector2(695,626),Vector2(729,626),Vector2(834,766),Vector2(800,766)])
static var gathered:=PackedVector2Array([Vector2(694,626),Vector2(733,626),Vector2(741,650),Vector2(701,650)])
const JOINTS=[Vector2(228,495),Vector2(768,486),Vector2(1301,486)]
static var KNOTS: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/net_knots.png")
const FLOOR_ART=preload("res://assets/net_shed.png")

static func obstruction(world:Dictionary)->PackedVector2Array:
	return gathered if world.get("shed_net_up",false) else spread

static func allows(foot:Vector2,world:Dictionary)->bool:
	if Geometry2D.is_point_in_polygon(foot,obstruction(world)):return false
	for area:Rect2 in FLOOR:
		if area.has_point(foot):return true
	return false

static func father_needs_crossing(g)->bool:
	if not g.walking_with_father():return false
	var foot:Vector2=g.follow_foot
	if Geometry2D.is_point_in_polygon(foot,spread):return true
	# His footsteps follow the player's actual corners. Both can be standing
	# on dry boards with the lowered net cutting the trail between them.
	for next:Vector2 in g.follow_path:
		for edge in spread.size():
			if Geometry2D.segment_intersects_segment(foot,next,spread[edge],spread[(edge+1)%spread.size()])!=null:return true
		foot=next
	return false

static func toggle(g)->void:
	var raised:bool=g.world.get("shed_net_up",false)
	if raised and Geometry2D.is_point_in_polygon(g.hero,spread):
		g.alert("网得落在这条板缝上。先让开一个身位。",3);return
	if raised and father_needs_crossing(g):
		g.alert("爹还要从这排板上过。让他先走到这边。",3);return
	g.world["shed_net_up"]=not raised
	g.play_foley(preload("res://assets/water_dip.wav"))
	g.alert("网沿着桩滑下来，铅坠一颗颗挨上木板。" if raised else "下纲挽到池边的桩上。临水这排木板露出来了。",3)
	if not raised:g.fact("shed_line")
	g.persist()

static func open_bench(g)->void:
	g.shed_joint=1;g.shed_zoom=false;g.shed_line="";g.screen="shed_bench";g.moving=false

static func bench_key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_Q:g.screen="walk"
		KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
			g.shed_joint=posmod(g.shed_joint+(-1 if k in [KEY_A,KEY_LEFT] else 1),3);g.shed_line=""
		KEY_R:g.shed_zoom=not g.shed_zoom
		KEY_E,KEY_ENTER,KEY_SPACE:
			match g.shed_joint:
				0:g.shed_line="麻丝都起毛了，扯一下，四股还是一齐绷紧。"
				1:g.shed_line="拇指按住结心，旁边两个网眼跟着收窄。老绳从头到尾连着。"
				2:
					g.shed_line="两截红线头翘了起来。旧麻绳在这里断过，一股新线把两头接回了网里。"
					g.fact("shed_patch");g.persist()
			g.shed_zoom=true

static func mooring(g)->void:
	if g.world.get("rescued",false):
		g.say("阿澄","桩上的绳晒得半干。沈娘把一块干布铺在缆圈旁，留给刚上岸的人。")
	elif g.world.get("crew",false):
		g.say("阿澄","搭桨的两处木头露着浅色挂印。沈娘已经往纸坊接人去了。")
	else:g.say("阿澄","水里的扁舟刚够一个人坐。沈娘接客用的那条青边大船，可长得多。")
