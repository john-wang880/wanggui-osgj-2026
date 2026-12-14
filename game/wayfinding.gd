extends RefCounted
# A pin points to a real doorway in each intervening scene, then to the chosen landmark.
const PLACES={
	"west":["西渡木埠","street","lamp","西岸木阶下，有人收船，也有人候船。"],
	"home":["阿澄家","home","mother","灶火还亮着。可以回家问娘，也可以捎个口信。"],
	"bridge":["柳桥","street","bridge","横跨水街的老桥。从桥心听，两岸的动静很清楚。"],
	"tea":["桥东茶铺","tea","teaman","茶伯整日守着东岸的炉火。"],
	"market":["南市桥埠","market","dyer","蓝布染架旁能下河阶。南市石桥也能往来两岸。"],
	"gauge":["南市水尺","market","gauge","石尺上刻着一道旧铜钉，船家靠它判断能否停船。"],
	"marsh":["芦湾环堤","marsh","reeds","两条堤路绕过芦塘，东西两口都能回南市。"],
	"hide":["芦湾听鸟棚","marsh","blind","临水一面敞开，绕堤可以找到看鸟的位置。"],
	"mill":["旧纸坊","mill","frame","从后巷东头上窄阶。沿前渠石岸走，就能看见晒纸的院子。"],
	"alley":["茶铺后巷","alley","adu","沿着茶铺背墙的窄道，有人刚从旧纸坊回来。"],
	"shed":["船娘棚屋","shed","shed_table","西渡网棚往下几步是石阶。穿过修网角，另一头的蓝布帘通南市。"],
	"quay":["背侧内埠","quay","quay_bench","绕过茶铺西墙，沿石梯能下到系船的长码头。茶铺侧门也通这里。"],
	"loft":["染坊楼廊","loft","loft_window","一头挨着小满的布架，一头通南埠。楼上开着一扇临街窗。"],
	"court":["染坊晒廊","court","yard_hem","染缸两边都有过道。朝布架是南市，穿过窄阶能上楼廊。"],
	"hinge":["后渠北廊","hinge","board_rim","茶铺后廊的尽头隔水望着染坊，墙上挂着雨后收起的检修踏板。"],
	"east":["东岸水街","street","plank","柳桥东头的潮桩旁，是茶铺、北渠与南市三边的路口。"]
}
const CHART = {
	"home":Vector2(134,103), "west":Vector2(180,188), "bridge":Vector2(339,129),
	"east":Vector2(468,203), "tea":Vector2(540,127), "hinge":Vector2(245,91),
	"quay":Vector2(423,90), "alley":Vector2(607,78), "mill":Vector2(586,236),
	"shed":Vector2(66,215), "market":Vector2(191,310), "gauge":Vector2(471,317),
	"loft":Vector2(75,340), "court":Vector2(70,414), "marsh":Vector2(215,413),
	"hide":Vector2(505,411),
}
const LINKS=[["market","court"],["loft","court"],["quay","hinge"],["east","quay"],["tea","quay"],["west","shed"],["shed","market"],["market","loft"],["alley","mill"],["home","west"],["west","bridge"],["bridge","east"],["east","tea"],["east","alley"],["west","market"],["market","gauge"],["gauge","east"],["market","marsh"],["gauge","hide"],["marsh","hide"]]

static func room_for(g,id:String)->String:
	if id==g.Mark.ID:return g.map_mark.get("room","")
	return PLACES[id][1] if PLACES.has(id) else ""

static func choices(g)->Array:
	var result:Array=PLACES.keys()
	if not g.world.gate_open and not g.world.get("towpath",false):result.erase("alley")
	if not g.seen_end and not g.notes.has("report") and not g.notes.has("mill_meet") and not g.notes.has("whistle_father"):result.erase("mill")
	if not g.map_mark.is_empty():result.append(g.Mark.ID)
	result.append("")
	return result

static func next_id(g,dest:String)->String:
	return from_foot(g,dest,g.room,g.hero)

# Both the chart and an actual walk choose the next doorway this way.
static func from_foot(g,dest:String,room:String,at:Vector2)->String:
	var goal:=room_for(g,dest)
	if goal.is_empty():return ""
	if dest==g.Mark.ID and goal!=room:
		var approach:Array=g.Mark.entrance_to_pin(g)
		if not approach.is_empty():
			if room==approach[0]:return approach[1]
			goal=approach[0]
	if goal==room:
		if dest==g.Mark.ID:return dest
		if goal=="hinge" and at.x>g.board.EAST and not g.board.locked(g.world):return "board_socket"
		if dest=="alley" and not g.local_spots.has("adu"):return "landing"
		return PLACES[dest][2]
	var bank:String=g.Mark.chart_node(goal,g.map_mark.p) if dest==g.Mark.ID else dest
	var east:=bank in ["east","tea","gauge","hide","alley","mill","quay"]
	match room:
		"court":
			if g.Map.Court.layout(g.world)==0:return "court_loft" if at.x<750 else "court_market"
			return "court_loft" if goal=="loft" else "court_market"
		"hinge":
			if not g.board.locked(g.world):return "hinge_east" if at.x>=g.board.EAST else "hinge_west"
			return "hinge_east" if goal in ["market","loft","shed","marsh"] else "hinge_west"
		"quay":
			if goal=="hinge" or (g.board.locked(g.world) and goal in ["market","loft"]):return "quay_board"
			if goal=="tea":return "quay_tea"
			if goal in ["alley","mill"] and g.world.get("quay_unlatched",false):return "quay_gate"
			return "quay_west"
		"shed":return "shed_east" if goal in ["market","marsh","loft"] else "shed_west"
		"loft":
			if goal=="court":return "loft_court"
			return "down_back" if goal=="marsh" else "down_front"
		"mill":return "mill_exit"
		"home":return "exit"
		"tea":
			if goal=="hinge" or (g.board.locked(g.world) and goal in ["market","loft"]):return "tea_quay"
			if goal=="quay":return "tea_quay"
			return "backdoor" if goal in ["alley","mill"] and g.world.shortcut else "exit"
		"alley":
			if goal=="quay" and g.world.get("quay_unlatched",false):return "alley_quay"
			if goal=="mill":return "landing"
			if goal=="marsh" and g.world.get("towpath",false):return "reedgate"
			return "bolt" if goal=="tea" and g.world.shortcut else "gateback"
		"street":
			if goal=="hinge":return "to_quay"
			if goal=="quay":return "to_quay"
			if goal=="shed":return "into_shed"
			if goal in ["market","loft"] and g.world.get("cat_home",false) and at.x<280:return "net_pass"
			match goal:
				"home","tea":return goal
				"alley","mill":return "gate" if g.world.gate_open else ("south_w" if at.x<750 else "south_e")
				_:return "south_w" if at.x<750 else "south_e"
		"market":
			if goal=="court":return "market_court"
			if goal=="hinge" or (g.board.locked(g.world) and goal in ["quay","tea"] and at.x<760):return "market_board"
			if goal=="shed":return "into_shed_back"
			if goal=="loft":return "up_front" if at.distance_squared_to(g.Map.Loft.FRONT_STAIR)<=at.distance_squared_to(g.Map.Loft.BACK_STAIR) else "up_back"
			if not east and goal in ["street","home"] and g.world.get("cat_home",false) and at.x<340:return "dye_pass"
			if goal=="marsh" or (goal in ["alley","mill"] and not g.world.gate_open):return "reed_w" if at.x<768 else "reed_e"
			return "north_e" if east else "north_w"
		"marsh":
			if goal in ["alley","mill"] and g.world.get("towpath",false):return "wallgate"
			return "quay_e" if east else "quay_w"
	return ""

static func cue(g)->String:
	if g.guide_target!="":return g.Hints.pin_step(g)
	if g.mother_walk.hand.Boards.available(g):return g.mother_walk.hand.Boards.cue(g)
	if g.mother_walk.hand.joined(g):
		if g.room=="home":
			if g.door_wedge.silk.available(g) and not g.notes.has("swallow_on_ring"):return "把布燕系到门环上，爹推门就能看见。"
			return "我带娘到门口。"
		if g.room=="tea":return "娘还牵着我的手。"
		if g.room=="market":
			if g.notes.has("paired_thread"):return "布燕认得家了。水街图上多了一道红线。"
			if g.hero.x>700.:return "过南市石桥，桥西就是小满的染坊。"
			if g.hero.distance_to(g.local_spots.swatch_table.p)<80.:return "翻到蓝布那一面，就能和娘一起缝。"
			if g.swatch.thread.made(g):return "带上缝好的布燕，和娘去样桌补一根线。"
			return "娘在看花枝。布架旁的样桌上有针线。"
		if g.mother_walk.hand.Boards.on_bridge(g):return "往西是渡口，往东是茶铺。"
		return "西渡的低阶在桥西边。也可以带娘上桥走走。"
	if g.world.get("rescued",false):return "" if g.world.get("supper",false) else "娘留着饭。回到家，坐到桌边。"
	if g.room=="mill":return ""
	if g.world.get("met_father",false):return "" if g.world.get("crew",false) else "爹走不了窄阶。西渡的船能从外河进来。"
	match g.room:
		"home":
			if g.notes.has("report"):
				return "娘还不知道爹的消息。" if not g.told.has("mother") else "娘把干布和衣裳都备好了。"
			if not g.world.lamp and not g.notes.has("sill_float") and g.hero.distance_to(Vector2(338,419))<94:return "从后窗望出去，河面上有一点东西在动。"
			if g.world.identified:
				if not g.told.get("showed_lamp",false):return "这盏灯，娘也认得吧？"
				if not g.world.get("lamp_pattern",false):return "上回补灯的纸样，应该还在抽屉里。"
				return ""
			if g.told.has("departure"):return "西渡还有客。爹临走前跟娘说过。"
			return "爹的位子还空着。"
		"alley":
			if g.hero.x>1228 and g.hero.y<544:return "拐过墙角，就能走到晾纸架那边。" if g.hero.y<405 else "湿阶泛着亮光，草鞋印从边上绕了过去。"
			if not g.notes.has("report"):return "前面有个人，怀里像是抱着什么。"
			if not g.seen_end:return "阿渡说的窄阶，就在这条巷子里。"
		"tea":
			if g.notes.has("tidepair") and not g.told.has("tea_tide"):return "昨夜的水退了，这事可以说给茶伯听。"
		"street":
			if g.notes.has("report"):
				if not g.told.has("mother"):return "爹在纸坊避雨。先让娘放下心也好。"
			elif g.world.lamp and not g.world.identified:return "灯是捞起来了。底下那块补片有些眼熟。"
			elif g.Channel.course(g) in [g.Channel.OUT,g.Channel.GUTTER] and g.world.drift!="none":return "水贴着外岸走。南边石沟正连着河。"
			elif g.world.get("float_rest_north",false) or (g.Channel.course(g)==g.Channel.NORTH and g.world.drift=="moving" and g.float_left<6.05):return "西渡低阶边有一簇拦枝。"
			elif g.Channel.at_mouth(g):return "墙脚水面有一点红，正往桥影里走。"
			elif g.world.drift=="moving":return "红布绕进墙底了。沿墙往南走走看。"
			elif g.world.drift=="caught" and not g.notes.has("water"):return "墙脚有个回水槽，会留住漂过来的东西。"
			elif g.notes.has("bridge") and not g.notes.has("plank") and g.hero.x>=740:return "笃、笃。声音是从桥东来的。"
			elif g.hero.x<550 and not g.world.lamp and g.told.has("west_piling"):return "沈娘说的那根桩，在木阶边上。"
	return ""

