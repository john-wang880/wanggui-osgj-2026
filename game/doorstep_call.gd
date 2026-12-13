extends RefCounted

const ID := "mother_sill"
const FOOT := Vector2(302,377)

static func waiting(world:Dictionary) -> bool:
	return world.get("door_wedge_gap",0.)>0. and world.get("mother_walk",{}).is_empty() \
		and not world.get("father_home",false) and not world.get("rescued",false)

static func greet(g) -> void:
	if g.room!="street" or not g.local_spots.has(ID):return
	g.source=ID
	g.chosen_spot=""
	var gap:String=g.door_wedge.breadth(g.world.door_wedge_gap)
	var line:String={"一线光":"阿澄，我从这线光里认出你的鞋了。","一掌宽":"这门缝，刚好够我伸出手。","一步宽":"留这么宽，爹提着篓子也跨得进来。"}[gap]
	if not g.world.lamp:
		if g.world.hook or g.world.get("landing_in_net",false):
			g.landing.invite(g,"阿芸",line+"刚才那点亮还在低木阶下头。","lamp")
		else:
			g.landing.invite(g,"阿芸",line+"水边漂着个东西，别探身子。钩柄搭在台上，先去拿稳了。","rack")
	elif not g.world.identified:g.say("阿芸",line+"你手上这盏灯，底下有没有块铜补片？")
	elif g.notes.has("rice_saved"):g.say("阿芸",line+"碗在桌上，饭在锅里。我替你看着火。")
	else:g.say("阿芸",line+"你忙你的，我在这儿等。")

const LAMP := "木托旧灯"
const SHOW := "给娘看灯"
const SEEK := "请沈娘看看"

static func offer(g) -> String:
	if g.room!="street" or not g.local_spots.has(ID):return ""
	if g.world.get("met_father",false) or g.notes.has("report"):return g.present_label("mother")
	if g.world.identified and g.fit.carried(g.world) and not g.told.get("showed_lamp",false):return SHOW
	return ""

static func present(g) -> bool:
	var action:=offer(g)
	if action.is_empty():return false
	g.source=ID
	if action!=SHOW:
		if not g.present_to("mother"):return false
	else:
		g.told["showed_lamp"]=true
		var first:="这块补片，是你爹那盏。" if not g.world.has("lamp_tracing") else "手记上那道月牙，正对得上这块补片。是你爹的。"
		var last:="还好，灯芯没湿。你爹一回来就能用。" if g.world.wick else "隔着门看不清灯芯。你把灯提到石埠头，请沈娘看看。"
		g.say("阿芸",first,last)
	g.persist()
	return true

static func next_stop(g) -> bool:
	return g.room=="street" and g.screen=="talk" and g.source==ID and not g.lines.is_empty() \
		and g.lines[0].contains(SEEK) and g.local_spots.has("boatwoman") and g.fit.carried(g.world)

static func go(g) -> void:
	g.lines.clear();g.after="";g.screen="walk"
	g.greeting.clear()
	g.scene_walk.carry_to(g,"boatwoman",LAMP)
