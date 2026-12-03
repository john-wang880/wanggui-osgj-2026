extends RefCounted

const ART=preload("res://assets/hinge_lane.webp")
const WEST=678.0
const EAST=883.0
const DECK=Rect2(669,486,223,52)
const SETTLE=preload("res://assets/board_settle.wav")
const METAL=preload("res://assets/iron_clasp.wav")
const BUMP=preload("res://assets/pin_bump.wav")
const CLACK=preload("res://assets/wood_slide.wav")
const FACTS={"hinge_pin":"我把短链上的销子穿过两只铁耳，板脚贴住了石面。","hinge_cross":"我沿踏板走到了渠对面。染坊外院和茶铺后廊，如今隔着一条能走回去的路。"}
static var floors:Array[PackedVector2Array]=[
	PackedVector2Array([Vector2(1,481),Vector2(173,478),Vector2(118,385),Vector2(215,344),Vector2(376,348),Vector2(433,322),Vector2(568,315),Vector2(669,304),Vector2(678,326),Vector2(678,812),Vector2(621,840),Vector2(529,790),Vector2(430,729),Vector2(302,713),Vector2(223,660),Vector2(217,580),Vector2(119,557),Vector2(1,545)]),
	PackedVector2Array([Vector2(467,337),Vector2(487,184),Vector2(547,183),Vector2(558,339)]),
	PackedVector2Array([Vector2(883,329),Vector2(955,311),Vector2(1092,323),Vector2(1266,337),Vector2(1385,327),Vector2(1450,401),Vector2(1535,433),Vector2(1535,551),Vector2(1396,572),Vector2(1315,622),Vector2(1230,675),Vector2(1149,715),Vector2(1020,753),Vector2(937,820),Vector2(883,802)])
]
var pin_step:=0
var seated:=false
var displayed_tip:=0.0
var displayed_level:=0.0
var pin_words:=""
var depart:=0.0
var swing:=0.0
var spring:=0.0
var rattling:=0.0
var pressing:=false

static func locked(w:Dictionary)->bool:return w.get("board_locked",false)
static func down(w:Dictionary)->bool:return w.get("board_lowered",false)
static func helping(w:Dictionary)->bool:return w.get("board_helper",false) and not locked(w)
static func spots(room:String)->Array:
	match room:
		"quay":return [["quay_board",1494,359,"沿茶铺后廊去窄渠"]]
		"market":return [["market_board",391,192,"染坊后院石巷"]]
		"hinge":return [["hinge_west",34,511,"回茶铺后廊"],["hinge_east",1500,507,"进染坊外院"],["board_rim",666,503,"踏板拉环"],["board_pin",637,558,"短链上的锁销"],["board_rope",447,360,"墙脚的绳圈"],["board_post",496,313,"松木桩"],["board_ring",527,208,"短阶上的墙环"],["board_socket",894,511,"对岸承托石"]]
	return []

func reset_motion()->void:
	swing=0;spring=0;rattling=0;depart=0;pressing=false

func advance(g,dt:float)->void:
	var was_swinging:=swing>0
	depart=maxf(0,depart-dt);swing=maxf(0,swing-dt);spring=maxf(0,spring-dt);rattling=maxf(0,rattling-dt)
	if was_swinging and swing==0:g.play_foley(SETTLE)

func lower(g,method:String)->void:
	if down(g.world):g.alert("板头已经搭上石槽。短链还垂在我脚边。");return
	g.world["board_lowered"]=true;g.world["board_method"]=method;swing=.96
	g.play_foley(CLACK)
	var words:="钩尖带住拉环。我一点点松手，让板头靠进石槽。"
	if method=="rope":words="绳绕过墙环。我放出一段，板头就往下落一段。"
	elif method=="tea":words="茶伯把拉绳放到头，用肩膀抵着。短链还在我这边。"
	g.alert(words,3.6);g.refresh_open_hint();g.persist()

func bounce(g)->void:
	if swing>0:return
	spring=.65;g.play_foley(SETTLE);g.alert("脚尖一压，板头又抬了起来。短链还没扣上。",2.8)

func move(g,before:Vector2,v:Vector2)->void:
	if not down(g.world):return
	if not locked(g.world):
		var edge:bool=g.hero.y>486 and g.hero.y<538 and ((v.x>.45 and g.hero.x>670 and g.hero.x<=WEST) or (v.x<-.45 and g.hero.x<EAST+9 and g.hero.x>=EAST))
		if edge and not pressing:bounce(g)
		pressing=edge;return
	if g.world.get("board_crossed",false):return
	if before.x<=WEST and g.hero.x>WEST:g.world["board_from"]="west";g.persist()
	elif before.x>=EAST and g.hero.x<EAST:g.world["board_from"]="east";g.persist()
	var origin:String=g.world.get("board_from","")
	if (origin=="west" and g.hero.x>=EAST) or (origin=="east" and g.hero.x<=WEST):
		g.world["board_crossed"]=true;g.world.erase("board_from");g.fact("hinge_cross")
		g.alert("到了。我回头看了一眼，踏板还好好地搭在那儿。",3.2);g.persist()
	elif (origin=="west" and g.hero.x<=WEST) or (origin=="east" and g.hero.x>=EAST):g.world.erase("board_from")

func invite(g)->void:
	if locked(g.world):g.say("茶伯","踩过啦？我隔着后窗，都能听见人来人往。");return
	if down(g.world):g.say("茶伯","板已经放下啦。看看短链末端，雨大时我就拿它锁板。");return
	g.world["board_helper"]=true;g.refresh_sketch_spots()
	g.say("茶伯","你走后廊过来。我去抵住拉绳，你手小，正好把下面的销子插进去。");g.persist()

func inspect(g,id:String)->void:
	match id:
		"board_rim":g.say("阿澄","木板已经横在石槽里。" if down(g.world) else "板子立在这边。铁环够不着，绳头却一直通到短阶上。")
		"board_pin":g.say("阿澄","销尾的链还在。板脚和岸边各有一只铁耳，平放了才对得上。")
		"board_socket":g.say("阿澄","承托石上的凹槽，刚好能接住板头。拉环和销子在茶铺那边。")
		"board_ring":g.say("阿澄","铁环钉进了砖墙，环底有一道绳子磨出来的沟。")
		"board_post":g.say("阿澄","桩根边有圈松土，木头在洞里晃。")
		"board_rope":g.say("阿澄","绳子沿墙穿过滑轮，一头系着踏板的拉环。")
		"board_helper":g.say("茶伯","我托着，你去看一眼岸边的短链。")

func act(g,id:String)->void:
	match id:
		"board_socket":inspect(g,id)
		"board_rope":
			if g.world.get("board_line",false):g.alert("绳头还绕在我手腕上。" if not down(g.world) else "绳头已经松了，板头搭在对岸。");return
			g.world["board_line"]=true;g.alert("我把绳圈搭在手臂上。抬头就能看到短阶上的铁环。",3.2);g.persist()
		"board_post":
			if not g.world.get("board_line",false):inspect(g,id);return
			rattling=.55;g.alert("桩身跟着绳子转了半圈。我松了手，砖墙那只铁环看着牢些。",3.3)
		"board_ring":
			if down(g.world):inspect(g,id)
			elif g.world.get("board_line",false):lower(g,"rope")
			else:g.alert("这里系得住绳。短阶下面搁着一个绳圈。")
		"board_helper":
			if down(g.world):inspect(g,id)
			else:lower(g,"tea")
		"board_rim":
			if locked(g.world):g.alert("板已经稳了。两岸都走得通。")
			elif down(g.world):bounce(g)
			elif helping(g.world):lower(g,"tea")
			elif g.active=="hook" and g.world.hook:lower(g,"hook")
			else:g.alert("还差一臂。墙脚那圈绳子，也连着这个拉环。",3.2)
		"board_pin":
			if not down(g.world) or swing>0:g.alert("板还没搭住。两只铁耳离得老远。");return
			pin_step=2 if locked(g.world) else 0;seated=locked(g.world) or helping(g.world)
			displayed_tip=pin_step;displayed_level=float(seated);pin_words="";g.screen="board_pin";g.moving=false
			g.renderer.queue_redraw()

func pin_tick(g,dt:float)->void:
	var last:=Vector2(displayed_tip,displayed_level)
	displayed_tip=move_toward(displayed_tip,pin_step,dt*3.2)
	displayed_level=move_toward(displayed_level,float(seated),dt*4)
	if last!=Vector2(displayed_tip,displayed_level):g.renderer.queue_redraw()

func pin_key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:g.screen="walk";return
	if locked(g.world):
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:g.screen="walk"
		return
	match k:
		KEY_R,KEY_H:pin_words="销身朝右走。板上铁耳的下沿得先和石头这边平齐。"
		KEY_S,KEY_DOWN:
			seated=true;pin_words="我用掌心压住板脚，两只耳孔现在一般高。"
		KEY_W,KEY_UP:
			if helping(g.world):pin_words="我松了手，茶伯还托着，孔眼稳稳齐着。"
			else:seated=false;pin_words="手掌一松，板脚又起了半指高。"
		KEY_A,KEY_LEFT:pin_step=0;pin_words="我把销子抽回手边。短链还拴在石头上。"
		KEY_D,KEY_RIGHT,KEY_E,KEY_ENTER,KEY_SPACE:
			if pin_step==0:
				pin_step=1;g.play_foley(BUMP);pin_words="销尖到了第二只铁耳前。";return
			if not seated:
				pin_words="碰到铁了。木板这一头还翘着，用手掌压一压。";g.play_foley(BUMP);return
			if helping(g.world):depart=2.4
			pin_step=2;g.world["board_locked"]=true;g.world["board_helper"]=false
			g.fact("hinge_pin");g.play_foley(METAL);g.refresh_sketch_spots();g.refresh_open_hint();g.persist()
			pin_words="咔。短链垂下来了，板脚也贴住了石面。"

