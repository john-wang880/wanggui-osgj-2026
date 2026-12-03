extends RefCounted

const PLATE = preload("res://assets/drying_court.webp")
const FLOOR = Rect2(54,341,1428,447)
const VAT = Rect2(383,440,795,196)
const CLOTH = Rect2(727,334,32,115)
const BASKETS = Rect2(752,631,52,164)
const HEM = Vector2(743,410)
const HAMPER = Vector2(779,711)
const HOOKS = [Vector2(610,346),Vector2(884,346)]
const NESTS = [Vector2(624,759),Vector2(913,759)]

static func clear_lane(w:Dictionary,kind:String)->bool:
	return w.get("court_"+kind,-1) in [0,1]

static func layout(w:Dictionary)->int:
	return int(clear_lane(w,"cloth") or w.get("yard_load","")=="cloth") | (int(clear_lane(w,"basket") or w.get("yard_load","")=="basket")<<1)

static func allows(p:Vector2,w:Dictionary)->bool:
	if not FLOOR.has_point(p) or VAT.has_point(p):return false
	if CLOTH.has_point(p):return clear_lane(w,"cloth") or w.get("yard_load","")=="cloth"
	if BASKETS.has_point(p):return clear_lane(w,"basket") or w.get("yard_load","")=="basket"
	return true

static func spots(room:String)->Array:
	match room:
		"market":return [["market_court",194,570,"穿过花布帘"]]
		"loft":return [["loft_court",1414,375,"下染缸边的窄阶"]]
		"court":return [["court_loft",77,405,"去楼廊"],["court_market",1452,405,"回南市"],["yard_hem",HEM.x,HEM.y,"滴水的布角"],["yard_hamper",HAMPER.x,HAMPER.y,"两只空筐"],["yard_hook0",HOOKS[0].x,HOOKS[0].y,"西边墙钩"],["yard_hook1",HOOKS[1].x,HOOKS[1].y,"东边墙钩"],["yard_nest0",NESTS[0].x,NESTS[0].y,"西边干筐"],["yard_nest1",NESTS[1].x,NESTS[1].y,"东边干筐"]]
	return []

static func name_for(g,id:String)->String:
	var load_kind:String=g.world.get("yard_load","")
	if id=="yard_hem":return "看看挂好的布" if clear_lane(g.world,"cloth") else ("放回布角" if load_kind=="cloth" else "托起湿布")
	if id=="yard_hamper":return "看筐沿的印子" if clear_lane(g.world,"basket") else ("放回空筐" if load_kind=="basket" else "提起两只空筐")
	if id.begins_with("yard_hook"):return "把布耳挂上去" if load_kind=="cloth" else "看看墙钩"
	return "把空筐套进去" if load_kind=="basket" else "看看干筐"

static func inspect(g,id:String)->void:
	var s:=""
	if id=="yard_hem":s="水滴都落在一条线上。布边留了一个扣眼。" if not clear_lane(g.world,"cloth") else "布贴着墙。脚下剩一条湿印，色还没退。"
	elif id=="yard_hamper":s="两只浅筐口径相同。提手扣在一起，拎起来没多少分量。" if not clear_lane(g.world,"basket") else "石头上有两个浅浅的圆圈。"
	elif id.begins_with("yard_hook"):s="钉子朝上弯着，铁尖磨得亮。墙上还留着一抹靛青。"
	else:s="檐下这只筐大一圈。老底扎得密，上面两道竹箍能接住小筐。"
	g.say("阿澄",s)

static func act(g,id:String)->void:
	var in_hand:String=g.world.get("yard_load","")
	var kind:="cloth" if id=="yard_hem" or id.begins_with("yard_hook") else "basket"
	if clear_lane(g.world,kind):inspect(g,id);return
	if id in ["yard_hem","yard_hamper"]:
		if in_hand==kind:
			var block:=CLOTH if kind=="cloth" else BASKETS
			if block.grow(6).has_point(g.hero) or (g.walking_with_father() and block.grow(6).has_point(g.follow_foot)):
				g.alert("脚还在里面，我往旁边退一点。");return
			g.world.erase("yard_load");g.alert("我先把布边放回横杆。" if kind=="cloth" else "我把筐轻轻搁回原处。")
		elif not in_hand.is_empty():g.alert("两只手都占着。先把手里的东西安顿好。");return
		else:
			g.world["yard_load"]=kind;g.alert("湿布沉甸甸的。扣眼套在我拇指上。" if kind=="cloth" else "原来是两只套着的空筐。我一手托住筐底。")
	elif in_hand==kind:
		g.world["court_"+kind]=int(id.right(1));g.world.erase("yard_load")
		g.play_foley(preload("res://assets/step_wood.wav"));g.fact("court_"+kind)
		g.alert("布耳挂稳了。水顺着墙根滴，脚边的石路空了。" if kind=="cloth" else "两只筐在大筐里坐稳了。缸前的路能走了。",3.6)
	else:inspect(g,id);return
	g.refresh_open_hint();g.persist();g.renderer.queue_redraw()

static func after_move(g)->void:
	var hand:String=g.world.get("yard_load","")
	if hand=="cloth" and g.hero.distance_to(HEM)>242:
		g.world.erase("yard_load");g.alert("绳到头了。我慢慢松手，布边又垂回横杆。");g.persist()
