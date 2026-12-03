extends RefCounted
const EXITS={
	"market_court":["court",Vector2(1372,406),1],"court_market":["market",Vector2(245,569),2],
	"loft_court":["court",Vector2(160,406),2],"court_loft":["loft",Vector2(1345,377),1],
	"quay_board":["hinge",Vector2(89,511),2],"hinge_west":["quay",Vector2(1422,360),1],
	"market_board":["hinge",Vector2(1444,508),1],"hinge_east":["market",Vector2(399,242),0],
	"to_quay":["quay",Vector2(77,358),2],"quay_west":["street",Vector2(957,435),0],
	"tea_quay":["quay",Vector2(1250,347),0],"quay_tea":["tea",Vector2(614,837),1],
	"into_shed":["shed",Vector2(109,558),2],"into_shed_back":["shed",Vector2(1438,695),1],
	"shed_west":["street",Vector2(99,548),2],"shed_east":["market",Vector2(116,778),2],
	"up_front":["loft",Vector2(195,696),2],"up_back":["loft",Vector2(1355,688),1],
	"down_front":["market",Vector2(221,339),2],"down_back":["market",Vector2(190,740),2],
	"south_w":["market",Vector2(449,282),0],"south_e":["market",Vector2(995,126),0],
	"north_w":["street",Vector2(502,751),3],"north_e":["street",Vector2(1033,771),3],
	"reed_w":["marsh",Vector2(119,86),0],"reed_e":["marsh",Vector2(1417,159),1],
	"quay_w":["market",Vector2(224,903),3],"quay_e":["market",Vector2(1294,900),3]
}
# The sign can be activated with E, or crossed on foot in the outbound direction.
static func crossed(room:String,p:Vector2,v:Vector2)->String:
	match room:
		"court":
			if v.x<-.5 and p.x<67 and absf(p.y-405)<30:return "court_loft"
			if v.x>.5 and p.x>1467 and absf(p.y-405)<30:return "court_market"
		"hinge":
			if v.x<-.5 and p.x<19 and absf(p.y-511)<30:return "hinge_west"
			if v.x>.5 and p.x>1515 and absf(p.y-508)<37:return "hinge_east"
		"quay":
			if v.x>.5 and p.x>1507 and absf(p.y-359)<34:return "quay_board"
			if v.x<-.5 and p.x<25 and absf(p.y-355)<37:return "quay_west"
			if v.y<-.5 and p.y<302 and absf(p.x-1252)<35:return "quay_tea"
		"tea":
			if v.x>.5 and p.x>663 and absf(p.y-832)<25:return "tea_quay"
		"shed":
			if v.x<-.5 and p.x<31 and absf(p.y-555)<43:return "shed_west"
			if v.x>.5 and p.x>1497 and absf(p.y-688)<28:return "shed_east"
		"loft":
			if v.x>.5 and p.x>1428 and absf(p.y-375)<26:return "loft_court"
			if v.x<-.5 and p.x<99 and p.y>670:return "down_front"
			if v.x>.5 and p.x>1437 and p.y>660:return "down_back"
		"street":
			if v.y<-.5 and p.y<369 and absf(p.x-957)<21:return "to_quay"
			if v.y>.5 and p.y>559 and absf(p.x-61)<26:return "into_shed"
			if v.y>.5 and p.y>=816 and absf(p.x-503)<23:return "south_w"
			if v.y>.5 and p.y>=830 and absf(p.x-1024)<27:return "south_e"
		"market":
			if v.x<-.5 and p.x<195 and absf(p.y-570)<17:return "market_court"
			if v.y<-.5 and p.y<179 and absf(p.x-395)<17:return "market_board"
			if v.x<-.5 and p.x<51 and absf(p.y-777)<26:return "into_shed_back"
			if v.y<-.5 and p.y<215 and absf(p.x-450)<30:return "north_w"
			if v.y<-.5 and p.y<54 and absf(p.x-992)<34:return "north_e"
			if v.y>.5 and p.y>987:
				if absf(p.x-224)<57:return "reed_w"
				if absf(p.x-1292)<48:return "reed_e"
		"marsh":
			if v.y<-.5 and p.y<24 and absf(p.x-84)<24:return "quay_w"
			if v.x>.5 and p.x>1495 and p.y<136:return "quay_e"
	return ""

const LOOK={
	"wallgate":"石拱下有缝，木扇朝外开。门环的绳结正挂在堤这一侧。",
	"reedgate":"巷口小路沿墙往南。门上的绳扣垂在芦湾那侧。",
	"gauge":"湿线紧贴石尺，铜钉比眼下的水面高出两格。",
	"reeds":"新水草缠在齐高的一排芦根上。往下看，泥面还是湿的。",
	"winch":"绳穿过桩头的滑轮，另一头系着能翻下来的短跳板。",
	"raftpin":"浮排尽头的绳套，和对岸绳桩牵着同一块跳板。",
	"blind":"苇丛里有一团白影。轻一点，水鸟就在下方。",
	"net":"网眼上还挂着水草，渔人沿着南堤把网摊开了。",
	"southbridge":"桥拱高，船能从底下过。往西是蓝布染坊，往东是水尺。"
}

static func observe(g,id:String)->void:
	if id in EXITS:g.say("路牌",g.local_spots[id].label+"。沿这条路可原路折返。")
	elif id in ["winch","raftpin"] and g.world.get("gangway",false):g.say("阿澄","结已经扣紧，踏板躺平在水面上方。")
	else:g.say("阿澄",LOOK[id])

static func entries(g,id:String)->Array:
	match id:
		"wallgate","reedgate":
			if g.world.get("towpath",false):return [["穿过沿墙小门","go_towpath"]]
			if id=="wallgate":return [["解下绳扣，推开堡门","open_towpath"],["窥看拱门内侧","look_south"]]
			return [["试一试门环","look_south"]]
		"gauge":return [["蹲下比一比水线","read_gauge"],["贴纸拓下水尺","rub_gauge"],["看石阶","look_south"]]
		"reeds":return [["拨开芦根看水痕","read_reeds"],["听风吹过芦苇","reedwind"]]
		"winch","raftpin":
			if g.world.get("gangway",false):return [["试试系紧的绳结","tension"]]
			return [["收绳，放下浮桥跳板","lower_ramp"],["看绳子牵着哪里","look_south"]]
		"blind":return [["靠着棚柱静静看水面","birdwatch"],["看看棚下的苇丛","look_south"]]
		"net":
			var rows:=[["翻看网眼","read_net"]]
			if g.Needle.state(g)=="returned":rows.push_front(["摸摸补过的网眼" if g.notes.has("mended_net") else "用朱线补一眼网","mend_net"])
			if g.Needle.state(g)=="carried":rows.push_front(["把朱线网梭挂回木钉","hang_needle"])
			return rows
		"southbridge":return [["从桥顶辨方向","look_south"]]
	return []

static func act(g,action:String)->void:
	match action:
		"rub_gauge":
			g.rubbing.open(g)
			return
		"open_towpath":
			g.world["towpath"]=true;g.fact("towpath")
			g.say("阿澄","活扣就在手边，一拽就松了。门后是茶铺背墙！从这里也能进后巷。")
		"go_towpath":
			if g.room=="marsh":g.enter("alley",Vector2(1373,666),1)
			else:g.enter("marsh",Vector2(1174,224),1)
		"read_gauge","read_reeds":
			var stone:=action=="read_gauge"
			g.fact("gauge" if stone else "reedline")
			var words:="铜钉下面还湿着。昨夜的水爬过两级石阶，今天已经退了。" if stone else "水草全缠在同一道高度。那一线青泥，比眼前的水面高出一截。"
			var both:bool=g.notes.has("gauge") and g.notes.has("reedline")
			if both:g.fact("tidepair")
			g.say("阿澄",words,"南市石尺和芦根留下了同一场雨的痕迹。回茶铺时能告诉茶伯。" if both else ("芦湾的苇根上，会不会也留着昨夜的水印？" if stone else "岸上有石尺的话，两处的水痕就能比一比。"))
		"lower_ramp":
			g.world["gangway"]=true;g.fact("gangway");g.alert("绳结扣紧，跳板落稳。现在可以走上浮排。",4)
		"tension":g.say("阿澄","绳套吃住了力。脚踩上去，跳板只是轻轻晃了一下。")
		"birdwatch":g.reed_hide.open(g)
		"reedwind":g.say("阿澄","风从左边压过去。一片芦花先低了头，后头的才跟着低下去。")
		"mend_net":g.net_mend.open(g)
		"hang_needle":g.Needle.hang_up(g)
		"read_net":
			if g.Needle.state(g)=="returned":g.say("阿澄","几道朱线在风里轻轻晃。网梭挂在木钉上，已经晾干了。")
			else:g.say("阿澄","网边的木钉上挂着半寸朱线。湾心也有一点红，跟着水在走。","竹排这会儿拴在"+str(g.punt.NAMES[g.punt.dock(g.world)])+"。撑到湾心，就能看清了。")
		"look_south":
			if g.source=="blind":g.bird_time=3.2
			observe(g,g.source)
	g.persist()

