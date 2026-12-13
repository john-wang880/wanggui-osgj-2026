extends RefCounted

const SPOON := preload("res://assets/lost_tea_scoop.webp")
static var BOARD: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/bridge_notice_board.webp")
static var STONE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/bridge_stone_seam.webp")
const PAPER := preload("res://assets/route_paper.webp")
const CHIP := preload("res://assets/river_splinter.webp")
const ITEM := "缠蓝线的竹茶则"
const SIGN := "bridge_scoop_notice"
const FOOT := Vector2(493,519)
const SIGN_BOX := Rect2(452,418,68,74)
const IDS := ["stone_nw","stone_sw","stone_ne","stone_se"]
const FEET := [Vector2(576,487),Vector2(575,537),Vector2(934,487),Vector2(934,529)]
const CAPS := [Vector2(570,462),Vector2(571,544),Vector2(940,462),Vector2(941,544)]
const NAMES := ["西端北侧的石柱","西端南侧的石柱","东端北侧的石柱","东端南侧的石柱"]
const RIGHT_POST := 2
const CLOSE := Rect2(813,18,125,36)
const EDGE := 465.
const Y := 321.
const TRAVEL := 210.
const WIDTH := 258.
const BOARD_PAGE := Rect2(290,60,380,406)
var site := -1
var turn := 0.
var drawn := 0.
var grip := false
var start := Vector2.ZERO
var start_turn := 0.
var start_draw := 0.
var words := ""

static func found(g)->bool:return g.world.get("scoop_found",false)
static func returned(g)->bool:return g.world.get("scoop_returned",false)
static func carrying(g)->bool:return found(g) and not returned(g)

static func spots(w:Dictionary)->Array:
	var list:Array=[[SIGN,FOOT,"桥头红棚下的纸条"]]
	if not w.get("scoop_found",false):
		for i in IDS.size():
			if i==RIGHT_POST or w.get("scoop_notice_read",false):
				list.append([IDS[i],FEET[i],NAMES[i]])
	return list

static func target(g,at:Vector2)->String:
	if SIGN_BOX.has_point(at):return SIGN
	for i in CAPS.size():
		if g.local_spots.has(IDS[i]) and Rect2(CAPS[i]-Vector2(14,11),Vector2(28,24)).has_point(at):return IDS[i]
	return ""

static func prop(v,g)->void:
	v.draw_texture_rect(BOARD,SIGN_BOX,false)
	if not found(g):
		var p:Vector2=CAPS[RIGHT_POST]+Vector2(3,9)
		v.draw_texture_rect_region(SPOON,Rect2(p,Vector2(8,3)),Rect2(0,0,SPOON.get_width()*.29,SPOON.get_height()))

func read(g)->void:
	g.scene_walk.stop();g.moving=false;g.screen="scoop_notice"
	if not g.world.get("scoop_notice_read",false):
		g.world["scoop_notice_read"]=true
		if not returned(g):g.fact("scoop_notice")
		g.refresh_sketch_spots();g.persist()

func inspect(g,i:int)->void:
	g.scene_walk.stop();g.moving=false;site=i;grip=false;g.screen="scoop_seam"
	turn=0.;drawn=0.
	if i==RIGHT_POST:
		turn=clampf(float(g.world.get("scoop_roll",0.)),0.,1.)
		drawn=clampf(float(g.world.get("scoop_slide",0.)),0.,TRAVEL)
		if turn>=.74:
			words="竹口还侧着，蓝线露在石沿外。捏住它接着往左抽。"
		elif drawn>0:
			words="蓝线比原先露出来一截。再翻一翻竹口，别让它顶着石沿。"
		else:
			words="石缝里露出一段蓝线。竹口朝上，紧紧抵着石沿。"
	else:
		words=["一截漂木挂在西头北侧，细面上只有水纹。","西边这道石缝里卡着一张叶，雨珠还在落。","","桥南石头底下的东西拍了两声，是碎木片。"][i]

func use(g,id:String)->bool:
	if id==SIGN:read(g);return true
	var i:=IDS.find(id)
	if i<0 or found(g):return false
	inspect(g,i);return true

func keep(g)->void:
	grip=false
	if site==RIGHT_POST and not found(g):
		g.world["scoop_roll"]=turn;g.world["scoop_slide"]=drawn;g.persist()

func give(g)->void:
	if not carrying(g):return
	g.world["scoop_returned"]=true;g.fact("scoop_home")
	g.say("茶伯","是我的，你看这道缺口！我手抖，才在柄上多缠了三圈线。","搁在炒青罐旁边吧。一平则抵两撮，等下冲茶你就用它。")
	g.persist()

func menu(g,id:String)->void:
	if id=="teaman" and g.room=="tea" and carrying(g):g.options.append(["把缠蓝线的竹茶则还给茶伯","scoop:give"])

func at_left()->float:return 403.-drawn

func body()->Rect2:
	var h:=lerpf(54.,13.,turn)
	return Rect2(at_left(),Y-h*.5,WIDTH,h)

func caught(g)->void:
	grip=false;g.world["scoop_found"]=true;g.world.erase("scoop_roll");g.world.erase("scoop_slide")
	g.fact("scoop_find");g.refresh_sketch_spots()
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.say("阿澄","蓝线缠了三圈。竹口磕掉一个小角，还能闻见茶香。","我把它收好，到桥东茶铺问问。");g.persist()

func manipulate(g,roll:float,slide:float)->void:
	if site!=RIGHT_POST:return
	turn=clampf(roll,0.,1.)
	var thin:=turn>=.74
	var reached:=clampf(slide,0.,TRAVEL)
	if not thin and reached>drawn:
		reached=minf(reached,maxf(drawn,24.))
		words="宽口抵上石头了。捏住蓝线往上翻，让竹口侧过去。"
	elif thin:words="薄边顺着石缝了。沿着缝口往左抽。"
	drawn=reached
	if drawn>=TRAVEL-1.:caught(g)

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q] or (g.screen=="scoop_notice" and k in [KEY_E,KEY_ENTER,KEY_SPACE]):
		if g.screen=="scoop_seam":keep(g)
		g.screen="walk";return
	if g.screen!="scoop_seam":return
	if site!=RIGHT_POST:return
	match k:
		KEY_UP,KEY_W:manipulate(g,turn+.2,drawn)
		KEY_DOWN,KEY_S:manipulate(g,turn-.2,drawn)
		KEY_LEFT,KEY_A:manipulate(g,turn,drawn+24.)
		KEY_RIGHT,KEY_D:manipulate(g,turn,drawn-24.)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip:manipulate(g,start_turn+(start.y-p.y)/75.,start_draw+start.x-p.x)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip:manipulate(g,start_turn+(start.y-p.y)/75.,start_draw+start.x-p.x)
		if g.screen=="scoop_seam" and grip:keep(g)
		return
	if CLOSE.has_point(p) or (g.screen=="scoop_notice" and not BOARD_PAGE.has_point(p)):key(g,KEY_ESCAPE);return
	if g.screen!="scoop_seam" or site!=RIGHT_POST:return
	if Rect2(Vector2(at_left()-8,Y-34),Vector2(minf(EDGE-at_left(),WIDTH)+15,68)).has_point(p):
		grip=true;start=p;start_turn=turn;start_draw=drawn

static func close_button(v)->void:
	v.draw_rect(CLOSE,Color("#31453bef"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　起身",15,v.CREAM)

func notice(v,g)->void:
	v.draw_rect(Rect2(0,0,960,540),Color("#23352d88"))
	var page:=BOARD_PAGE
	v.draw_rect(Rect2(page.position+Vector2(4,6),page.size),Color("#251c1766"))
	v.draw_texture_rect(PAPER,page,false)
	var ink:=Color("#473a30")
	v.draw_circle(page.position+Vector2(page.size.x*.5,14),4,Color("#73553a"))
	v.center(Vector2(480,132),"茶铺谢邻" if returned(g) else "寻一把竹茶则",30,ink,true)
	v.draw_texture_rect(SPOON,Rect2(361,153,237,51),false)
	var body_text:="寻回了，多谢阿澄。那把蓝线竹茶则还在炒青罐旁，肯来坐坐，就给你冲茶。" if returned(g) else "今早从西渡挑茶过桥，快到茶铺这头时，筐子左边磕了一下石柱。回来少了竹茶则。柄上缠三圈蓝线，竹口有个小缺。"
	v.wrapped_text(Vector2(328,249),body_text,300,19,ink,31)
	v.label_text(Vector2(491,411),"桥东茶铺　留",18,Color("#85513e"),true)
	v.center(Vector2(480,447),"E  放下纸条",14,Color("#6e6350"))

func seam(v,g)->void:
	if site in [0,3]:v.draw_set_transform(Vector2(960,0),0,Vector2(-1,1))
	v.draw_texture_rect(STONE,Rect2(0,0,960,540),false)
	v.draw_set_transform(Vector2.ZERO)
	if site==RIGHT_POST and not found(g):
		var box:=body();var visible:=minf(box.size.x,EDGE-box.position.x)
		v.draw_texture_rect_region(SPOON,Rect2(box.position,Vector2(visible,box.size.y)),Rect2(0,0,visible/WIDTH*SPOON.get_width(),SPOON.get_height()))
	elif site==1:
		v.draw_texture_rect(preload("res://painting_cache.gd").props.fetch("res://assets/rice_wrap_leaf.webp"),Rect2(358,300,121,32),false,Color("#9a9371"))
	else:
		v.draw_texture_rect(CHIP,Rect2(371,304,134,20),false,Color("#9f947b"))
	close_button(v)
	v.draw_rect(Rect2(0,470,960,70),Color("#2c3934f5"))
	v.label_text(Vector2(24,499),words,17,v.CREAM)
	v.label_text(Vector2(25,526),"捏住蓝线，往上翻转、往左抽　·　↑ 翻转　← 抽出" if site==RIGHT_POST else NAMES[site]+"　·　Esc 起身，再沿桥看看",14,v.DIM)
