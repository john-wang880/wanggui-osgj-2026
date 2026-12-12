extends RefCounted

# A doorway is worth seeing from across the room, but should never be the
# initial choice if there is something to explore on this side of it.
const WAYS := {
	"home":"门槛上还留着我出门时踩湿的那一片。",
	"tea":"茶汽绕过门帘，飘到桥东。",
	"into_shed":"往网架后面看，石阶一直伸进棚里。",
	"to_quay":"墙边只留下一人宽的路。绕过去就是内埠。",
	"south_w":"顺着河往南，能从这一岸走到染坊。",
	"south_e":"水往南流，东岸这条路一直通到南市。",
	"backdoor":"门缝里透着光。外头是茶铺后巷。",
	"tea_quay":"从这边出去，就在内埠的泊位旁。",
	"gateback":"沿墙往回走，就能望见柳桥的栏杆。",
	"alley_quay":"栅缝里透进一道水光，另一头就是内埠。",
	"reedgate":"巷尾尽是芦叶擦着石头的声音。",
	"north_w":"沿西岸往回走，先到西渡。",
	"north_e":"顺东岸的石板路往回走，能到茶铺。",
	"up_front":"木梯从染坊门口通上楼廊。",
	"up_back":"楼梯尽头是量布的地方。",
	"market_court":"布帘被风掀起一角，露出院里的染缸。",
	"market_board":"石巷往深处拐，渠水声倒清楚起来。",
	"into_shed_back":"后埠有条路，穿过沈娘的棚屋就能回西渡。",
	"reed_w":"往南去。风吹过芦花，露出西堤一角。",
	"reed_e":"顺东岸下去，能绕到听鸟棚那头。",
	"quay_w":"西堤尽头，看得见染坊晾起的布。",
	"quay_e":"堤上这条石路，一直通到南市东岸。",
	"mill_exit":"回去的石阶贴着水，通到茶铺后巷。",
	"shed_west":"从网架底下出去，左手边就是西渡。",
	"shed_east":"认着这抹蓝，就能从棚后去南市。",
	"quay_west":"贴着白墙走，可以绕回柳桥。",
	"quay_tea":"门那头传来茶盏相碰的声音。",
	"quay_board":"走过茶铺后廊，前头还有一道窄渠。",
	"quay_gate":"栅栏的影子落在墙上，背后通着后巷。",
	"hinge_west":"那头有茶香，脚下这条路一直通到内埠。",
	"hinge_east":"一过东岸，就能从石巷进染坊。",
	"court_market":"布帘外有人叫卖，是南市那边。",
	"court_loft":"顺着染缸边的窄阶，能上楼廊。",
	"loft_court":"阶下有一排染缸，风把布角吹到墙上。",
	"down_front":"沿木梯下去，正好落在晾布架前。",
	"down_back":"下头的石路沿河往南走，能到芦湾。"
}

static func collect(lens, g) -> void:
	var w: Dictionary = g.world
	for spot in g.hotspots:
		var id: String = spot.id
		if WAYS.has(id):
			lens.add_point(g, id, spot.p, spot.label, WAYS[id])
			continue
		var at: Vector2 = spot.p
		var title: String = spot.label
		var line := ""
		match id:
			"father":
				title = "爹"
				if w.get("father_home", false): line = "爹在桌边坐下了。那双一直没动的筷子，终于有了主人。"
				elif g.walking_with_father(): line = "我一停，爹也停下来，等我挑一条好走的路。"
				elif w.get("gangway_walked", false): line = "爹已经过了跳板，回头等着我们。"
				else: line = "是爹。隔了这么远，我也认得他坐着时微微低下的肩。"
			"douzi":
				line = "豆子的手指在膝上比划，正好能折下一道纸边。" if w.get("kept_paper", false) and not g.notes.has("paper_boat") else "豆子看得很低。他这么高，刚好能看见石阶底下。"
			"chengsu": line = "程素一会儿看看水，一会儿又回头看豆子。"
			"mother":
				if g.room != "home": line = "娘还在这儿。要牵着她走，得先回到她身边。"
			"home_umbrella":
				at = g.umbrella.STAND.get_center()
				line = "伞面收得细细的。檐下还在滴水，出门正好带上。"
			"family_whistle":
				at = g.whistle.BED.get_center()
				line = "竹管上有一高一低两个孔。爹教过我，隔着河也能应声。"
			"bundle_chest":
				at = g.travel_bundle.CHEST.get_center()
				line = "木箱的盖子没扣严，露出一角包袱布。"
			"chestnut_yoke":
				at.y -= 21
				var load_state: Dictionary = g.chestnuts.record(w)
				line = "两只竹篮一样高，菱角也分得匀匀的。" if load_state.left == load_state.right else "两只竹篮，一头满一头空。要是这么挑出门，怕是得晃一路。"
			"loose_caltrop": line = "一只菱角从篮子里滚了出来。还能捡回去。"
			"perch":
				at = g.Wharf.PERCH - Vector2(0, 22)
				line = "高架上只剩一道浅浅的爪印。" if w.get("cat_home", false) else "橘子伸了伸前爪，又缩了回去。它往脚下看了好久。"
			"ferry_board":
				line = "白牌已经竖起来了。板面上有一块敲得发亮的地方。" if w.get("ferry_board_up", false) else "一块白牌平搁在桩上。站在水面那头，大概看不见。"
			"river_skiff":
				at = g.skiff.shore_point(w)
				line = "船身随着水轻轻一偏，缆绳就绷直了。"
			"tea_sill": line = "贴到窗边去，兴许能认出内埠的那条船。"
			"bolt": line = "铁钩贴在门背后，从巷里才看得清。"
			"tracks": line = "干石板上有一串深色的印子，到水边就断了。"
			"landing": line = "石级拐上去，尽头有一面晾纸的白墙。"
			"adu": line = "阿渡正低头看着脚边的木板。" if g.room == "mill" else "阿渡常走这条巷子。前面的路怎么样，可以问问他。"
			"xiaoman": line = "小满站在晾布架旁。风一过，她就抬头看一眼。"
			"swatch_table": line = "样布一块压着一块，两片蓝挨在一处才看出分别。"
			"gauze_clip": line = "风把布吹了起来，只有木夹底下那一点不动。"
			"dyer": line = "隔着薄布，后面那根杆子若隐若现。"
			"gauge":
				at = Vector2(1057, 653)
				line = "石上有一排刻痕。水光上去又下来，得等它静一静。"
			"reeds": line = "芦苇根上挂着一线泥，离水面还有一截。"
			"net":
				at = g.Needle.NET.get_center()
				line = "网眼透着光，有一处透出来的亮斑特别大。"
			"blind":
				at = g.reed_hide.WORLD_SHELTER.get_center()
				line = "芦叶后面有个小棚。坐进去，鸟就看不见我了。"
			"winch": line = "西桩上的绳子绕了好几圈，另一头一直伸向水面。"
			"raftpin": line = "扣绳垂在排边，水一晃就轻轻敲一下木头。"
			"punt_west", "punt_east", "punt_south":
				if g.punt.IDS[g.punt.dock(w)] == id:
					at = g.punt.BERTHS[g.punt.dock(w)]
					title = "系在桩边的小竹排"
					line = "长篙搁在排上。从这里出发，能自己撑到对岸。"
				else: line = "桩是空的。竹排还系在" + g.punt.NAMES[g.punt.dock(w)] + "。"
			"boatwoman":
				if g.room == "mill": line = "沈娘站在船头，等岸上的人都到齐。"
			"sheet":
				at = g.light_sheet.STACK.get_center()
				line = "槽边剩下一角薄纸，风一吹就透了光。"
			"vat_work":
				at = g.vat.PROP.get_center()
				line = "窗下的槽里浮着一层白絮，竹帘就搁在手边。"
			"frame": line = "纸框搭在石阶上，边角的水色还没退。"
			"iron": line = "门槽边露出半截铁钩，断口比别处亮。"
			"longboard": line = "长板搭得远，板头要有个地方搁稳。"
			"shortboard": line = "短板上有两道旧印。不知道哪一头原先搭在岸上。"
			"clasp": line = "铁环在侧台边垂着，正好够手。"
			"lightstand": line = "一高一低两处都能搁灯，从船上看会有什么不同？"
			"prow": line = "换到船头回望，能看清台阶有多陡。"
			"shed_net":
				line = "网已经收在池边。原先压着的那段木板露出来了。" if w.get("shed_net_up", false) else "网底一排铅坠，沉甸甸地横在路上。"
			"shed_table": line = "案上缠着两截红线。贴近些，也许能看清它们怎么打的结。"
			"shed_boat": line = "小船泊在池边，舷边还挂着一滴水。"
			"quay_tag":
				if not g.Map.Quay.moored(w): line = "船走了，桩上的绳槽还在。"
				elif w.get("quay_tag_reverse", false): line = "翻过来的牌子朝着岸，墨迹就在背面。"
				else: line = "木牌贴着船舷轻轻晃，只看得到一面。"
			"quay_bench":
				at = g.Map.Quay.BENCH.get_center()
				line = "木案正对着船头。刚好能把捞上来的东西放在这里比一比。" if g.Map.Quay.holds_lamp(w) else "木案挨着泊位，视线刚好和船头齐平。"
			"board_helper": line = "茶伯两手都在绳上，朝我脚边的短链努了努嘴。"
			"board_pin":
				line = "销子穿过两只铁耳，短链已经不晃了。" if g.Map.Hinge.locked(w) else "链子末端有一根小销，和岸边的铁耳差不多粗。"
			"board_rim":
				line = "板头已经落下，拉环也跟着低了。" if g.Map.Hinge.down(w) else "拉环比我的手远一截。有什么能把它带回来呢？"
			"board_socket": line = "对岸有条石槽，宽窄正好和踏板相仿。"
			"board_rope": line = "绳圈贴着墙根，留出的那截绳头还挺长。"
			"board_post": line = "木桩上有一圈浅色的磨痕。"
			"board_ring": line = "短阶上头有只铁环。站高些就能摸到了。"
			"measure_cart":
				line = "案子已经靠了边，两排布架中间能过人了。" if w.get("measure_parked", false) else "案腿下有几只小轮，横在两排布架之间。"
			"loft_window": line = "窗缝里透着亮。从楼上望出去，或许能认出下面那条路。"
			"yard_hem":
				if g.Map.Court.clear_lane(w, "cloth") or w.get("yard_load", "") == "cloth": continue
				line = "布角滴下的水连成一线。上头有个小小的扣眼。"
			"yard_hamper":
				if g.Map.Court.clear_lane(w, "basket") or w.get("yard_load", "") == "basket": continue
				line = "提手挨在一起。两只空筐，兴许一趟就能提走。"
			"yard_hook0", "yard_hook1":
				line = "布耳挂在钩上，水顺着墙根流。" if w.get("court_cloth", -1) == int(id.right(1)) else "钩尖朝上，底下的墙染着一点蓝。"
			"yard_nest0", "yard_nest1":
				line = "两只小筐稳稳地套在里头。" if w.get("court_basket", -1) == int(id.right(1)) else "檐下这只筐的口沿，比路上那两只都大。"
		if line.is_empty(): continue
		if spot.person: at.y -= 36 if id == "douzi" else 54
		lens.add_point(g, id, at, title, line)
