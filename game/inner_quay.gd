extends RefCounted

static var BOAT: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/newboat.png")
const FLOOR=[
	Rect2(9,320,1516,87), Rect2(18,193,58,145), Rect2(1212,295,87,37),
	Rect2(1394,204,68,128), Rect2(335,401,105,247), Rect2(1208,401,101,244),
	Rect2(74,639,1403,94), Rect2(288,620,169,33), Rect2(1190,622,155,34)
]
const BENCH=Rect2(647,674,114,58)
const EVIDENCE={
	"quay_sign":"我把船沿那块木牌翻了个面。背面写着借舟人的名字，是沈娘。",
	"quay_seat":"青边船头的工作灯坐在有四枚钉子的灯座里。灯还在，座也完整。",
	"quay_compare":"我把漂回来的旧灯搁在木案上。木托下是扎绳，船头灯座下是钉脚，两样放在一块儿就看清了。",
	"quay_window":"从茶铺后窗能认出船篷的青边。窗沿一挡，篷下的座板和人脚都看不见。",
	"quay_witness":"茶伯看见陈家的青边船停在内埠。他隔着后窗，没有看清当时谁在船上。",
	"quay_lender":"沈娘亲口说，她向陈家借了青边船，木牌也是她写的。"
}

var page:=""
var turned:=false
var raised:=false
var aligned:=false
var seat_close:=false
var hint:=0
var line:=""

static func moored(w:Dictionary)->bool:
	return not w.get("crew",false) or w.get("rescued",false)

static func holds_lamp(w:Dictionary)->bool:
	return w.lamp and w.get("lamp_seat","bag")=="bag"

static func allows(p:Vector2)->bool:
	if BENCH.has_point(p):return false
	for r:Rect2 in FLOOR:
		if r.has_point(p):return true
	return false

static func spots(room:String,w:Dictionary)->Array:
	match room:
		"street":return [["to_quay",957,375,"沿茶铺西墙去内埠"]]
		"tea":return [["tea_quay",647,830,"通向内埠的侧门"],["tea_sill",254,423,"贴窗望内埠"]]
		"alley":return [["alley_quay",700,614,"通内埠的背栅"]]
		"quay":
			var a:Array=[["quay_west",41,353,"沿墙回桥东"],["quay_tea",1252,307,"从侧门进茶铺"],["quay_gate",1428,242,"通后巷的背栅"],["quay_bench",710,660,"泊位前的矮木案"]]
			a.append(["quay_tag",878,711,"船边挂着的小木牌" if moored(w) else "空下来的系缆桩"])
			return a
	return []

func open(g,id:String)->void:
	if id=="quay_tag" and not moored(g.world):
		g.say("阿澄","缆绳在桩上磨出一道浅沟。船和它那块小木牌一道走了。");return
	page=id;turned=id=="quay_tag" and g.world.get("quay_tag_reverse",false)
	raised=false;aligned=false;seat_close=false;hint=0;line=""
	g.screen="quay_detail";g.moving=false

func back_gate(g,inside:bool)->void:
	if g.world.get("quay_unlatched",false):
		if inside:g.enter("quay",Vector2(1426,289),0)
		else:g.enter("alley",Vector2(702,647),0)
		return
	if not inside:
		g.say("阿澄","木条能推开一指。栅后的横木从后巷那边搭着。");return
	g.world["quay_unlatched"]=true;g.play_foley(preload("res://assets/wood_slide.wav"))
	g.say("阿澄","横木一头搁在墙眼里。我把它提了出来，门就能朝水边开了。");g.persist()

func speak(g,id:String)->void:
	if id=="teaman":
		g.fact("quay_witness");g.say("茶伯","我一眼就认出那条青边篷，是陈家的船。","谁坐在里头？我隔着后窗，只看见篷顶。")
	else:
		g.fact("quay_lender");g.say("沈娘","那天是我借走的。陈家的篷边好认，怕别人找船，我还翻过木牌写了名字。")
	g.persist()

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:g.screen="walk";return
	if k==KEY_H:hint=mini(hint+1,3);return
	hint=0
	match page:
		"tea_sill":
			if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:raised=k in [KEY_W,KEY_UP];line="";return
			if k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_R]:
				if not moored(g.world):line="拴缆处只剩两股水纹。船已经离埠了。"
				elif raised:
					g.fact("quay_window");g.persist();line="青布边从柳影里露出来了。再往下，是窗台。"
				else:line="窗台就在鼻尖前，水上的东西都藏在下面。"
		"quay_tag":
			if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
				turned=not turned;g.world["quay_tag_reverse"]=turned
				if turned:g.fact("quay_sign")
				g.persist()
			line="背面字浅，末尾的「沈」还很清楚。" if turned else "「陈家」两字刻得深，细绳从角上的孔眼穿过去。"
		"quay_bench":
			if not moored(g.world):line="泊位空着。木案前只剩拴篷用的绳圈。";return
			if k==KEY_R:
				seat_close=not seat_close
				g.fact("quay_seat");g.persist();line="四枚钉脚一颗不少。灯座牢牢拴在船板上。" if seat_close else "船灯还稳稳立着。"
			elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:
				if not holds_lamp(g.world):line="木案上空着。船头的工作灯伸手就能看清。";return
				aligned=not aligned;seat_close=false
				if aligned:g.fact("quay_compare");g.fact("quay_seat");g.persist()
				line="木托上是麻绳，船座上是铁钉。原来这条船本来就有自己的灯。" if aligned else "我提起旧灯，木案又空了。"

func clue(g)->String:
	if hint<1:return line
	if page=="tea_sill":return ["从这里看出去，哪一截被遮住了？","窗台比座板高，换个站姿再看。","W 踮脚，再按 R 看船篷。"][hint-1] if moored(g.world) else "船离开了眼前的泊位。茶伯仍记得他看见过什么。"
	if page=="quay_tag":return ["谁写了牌子？","木片背面也有笔迹。","按 E 翻到木牌背面。"][hint-1]
	if not moored(g.world):return "去茶铺还能问到前日的事。"
	if not holds_lamp(g.world):return ["船头的方座里还放着什么？","钉脚从座底一直通进船板。","R 看固定灯座。带着旧灯回来，可以把两样并排。"][hint-1]
	return ["木托和船座怎样受力？","沿木托底边看绳，再沿船座底边找钉脚。","E 把旧灯放到案沿，R 看船座。"][hint-1]
