extends RefCounted

const Moon:=preload("res://moon_leaf.gd")
const TITLES:=["给爹留饭","茶柜对拓","跟沈娘赛木鸭","两股缆过桩","接一家人回西渡","循纸屑到旧纸坊","借一帆风到芦湾","隔水应声","钩住旧灯","给橘子挪个凳","撑一篙去芦湾","和豆子折纸船","豆子的归路图","归家的第一筷","一梭穿网","解网里的小鱼","竹筛抱月","与鹭同归","门前踢花毽","和娘对踢","桥下打水漂","放飞纸燕","滚铁环过桥","引雨浇凤仙","回到标题"]
const SEEDS:=["supper","tea_prints","duck_ferrier","net_haul","ferry_seats","paper_water","blue_sail","ferry_call","west_hook","cat_step","reed_bay","fold_boat","sketch","first_bites","red_thread","carp_knot","tea_moon","egret_race","yard_feather","yard_duet","water_stones","swallow_tail","hoop_run","eaves_rain"]
const SKIFF:="res://assets/skiff_stories.webp"
const PLATES:="res://assets/street_stories.webp"
const RIVER:="res://assets/river_stories.webp"
const FERRY:="res://assets/ferry_stories.webp"
# Each cover keeps its own plate and crop when the chapters move to another page.
const CHAPTERS:={
	"double_swallow":["南市 · 染坊样桌","你从这头，娘从那头。牵住花枝两端的任一朵白花，把线带到正中，或按三次 F。缝好按 T 认家门。","res://assets/dye_table.png",-1,"double_swallow"],
	Moon.CHAPTER:["三岔水 · 旧罗盘","盘背的诗藏着一处水面。牵动两根线，循着青光，把河底的秘密捞上来。","res://assets/river_fork.webp",-1,Moon.CHAPTER],
	"yard_feather":["西岸 · 门前石板","左边一个圈，右边一个圈。红羽毛从脚尖飞出去，能落进对面的圈里吗？","res://assets/shuttle_yard.webp",-1,"solo"],
	"yard_duet":["西岸 · 门前石板","娘卷起袖口，往后退了两步。这回朝她踢，等她把毽子送回来。","res://assets/shuttle_yard.webp",-1,"duet"],
	"water_stones":["柳桥 · 桥下","青的、白的、黄的，三块石头掂在手里。挑一块，让它贴着水面跳过桥洞。","res://assets/skip_bridge.webp",-1,"stones"],
	"swallow_tail":["柳桥 · 桥栏","捏住纸燕往右上拖，放线过桥，往下拖收线。也能向东跑，按空格放线、Z 收线。","res://assets/tea_sight_bridge.webp",-1,"kite"],
	"hoop_run":["柳桥 · 西桥头","盯着铁环上的红绳。按 K 推一把，跟紧了，别让它倒在第二道白线前。","res://assets/tea_sight_bridge.webp",-1,"hoop"],
	"eaves_rain":["西岸 · 檐下","瓦缝里有雨，盆里的土却干了。挪挪竹槽，把檐上的水接给凤仙。","res://assets/eaves_wall.webp",-1,"flower"],
	"red_thread":["芦湾 · 晒网架","找回来的梭子还绕着朱线。拎起来，给晒在堤上的旧网补一眼。","res://assets/net_knots.png",-1,"shuttle"],
	"pear_dipper":["西渡 · 花下","挪一挪瓢柄，去接枝头落下的三朵梨花。风大会吹偏，等花落低了再跟过去。","res://assets/pear_canal.png",-1,"pear_dipper"],
	"channel":["桥东 · 北渠","系上红布，按 E 放木片。石缝亮时点「踩水光」或按空格，听脚下的曲子。","res://assets/bridge_stone_seam.webp",-1,"channel"],
	"net_shadow":["西岸 · 门上的网","晒网那天，爹说我也是一尾漏网的鱼。钻过三道渔网，看看是谁松开了手里的绳。","res://assets/live_fish_pen.webp",-1,"net_shadow"],
	"carp_knot":["西岸 · 晾网处","娘说家门口有条鱼，掉进网里却不怕晒。捏住它，绕着红绳解开结。","res://assets/cat_shed_eye.webp",-1,"carp"],
	"bridge_mirror":["柳桥 · 水底的灯","点亮四根石柱的倒影。等水面静下来，再看看桥洞底下还映着谁。","res://assets/skip_bridge.webp",-1,"bridge_mirror"],
	"tea_moon":["桥东 · 茶铺","炉边挂着的竹筛里，藏着一粒小月亮。转转筛子，让它从三道竹圈里滚出来。","res://assets/tea_knock_window.webp",-1,"moon"],
	"egret_race":["西岸 · 乌篷边","白鹭要抄水路，咱们跑柳桥。等青羽亮起来，借一阵风，看谁先到家。","res://assets/tea_sight_bridge.webp",-1,"egret"],
	"duck_ferrier":["西渡 · 借用台","你放枣木鸭，沈娘放白头鸭。谁能先穿过两道苇门，游到岸边？","res://assets/duck_ferrier_cover.webp",-1],
	"paper_water":["旧纸坊 · 纸渠","按 Tab 认岸，点纸坊木梯。拖动小圈绕过心滩，去晾纸墙下找爹。",SKIFF,0],
	"blue_sail":["南市 · 染坊埠头","小满把靛布帆借给了你。升帆，放松帆脚，试试能不能一路借风到白芦花下。",SKIFF,1],
	"supper":["阿澄家","门边矮凳上留着一只青碗。端去饭桌，给还没回家的爹留个位子。",PLATES,0],
	"tea_prints":["桥东茶铺","拿起柜边的拓片，到窗前叠上另一张，找一找薄纸里共用的墨痕。",PLATES,1],
	"net_haul":["西渡 · 兜网桩","捏着绳子往旁边带，让窄头先过桩。靠岸后，和沈娘一起把旧灯提上来。",FERRY,0,"haul"],
	"quay_fishing":["西渡 · 石阶","向鱼星抛竿。等红尖没入水中再提。鱼一掉头就往左送线，歇下了再往右收。","res://assets/quay_fishing.webp",-1,"fishing"],
	"mill_steps":["纸坊 · 两块板","按住木板，试着把它拖到另一个槽里。铁环露出来了，怎么走到它跟前？","res://assets/mill_gangway.webp",-1,"gangway"],
	"ferry_seats":["纸坊 · 渡台","给一家人排好座，接过沈娘手里的舵。绕过芦滩和旧桥，把他们送回西渡。",FERRY,1],
	"sketch":["柳桥水街","豆子在西渡等你。带着他画的鱼和树杈，到河边找画里的地方。",PLATES,2],
	"first_bites":["阿澄家","爹娘都在桌边。给他们夹一筷，再端起自己的碗，接他们夹回来的菜。",PLATES,3],
	"ferry_call":["西渡 · 柳桥西口","白牌已经竖起。点眼前的招船板，听沈娘从南阶敲来怎样的间隔。",PLATES,4],
	"west_hook":["西渡 · 低木阶","长钩已经在手里。站在低阶按 E，拨开浮枝，把旧灯拖回岸边。",PLATES,5],
	"cat_step":["西渡 · 网棚","橘子蹲在高架上，眼睛却看着地面。点点它，找个地方给它落脚。",PLATES,6],
	"reed_bay":["芦湾 · 东码头","岸边系着竹排。解开缆绳就能撑到对岸。苇叶里有动静，先去棚下听听也好。",RIVER,0],
	"fold_boat":["纸坊 · 晒纸架下","手里有一角透着鱼纹的薄纸。豆子坐在面前，把纸递给他，看看两个人能折出什么。",RIVER,1]
}
const PAGE_SIZE:=6
const PREVIOUS := Rect2(32,439,91,38)
const NEXT := Rect2(193,439,91,38)
const EARLIER := Rect2(722,348,212,44)
const REPLAY := Rect2(725,405,205,42)
const ALBUM := "存档并回画册"
const CLOSE_REPLAY := "结束重玩，回画册"
const START := Rect2(725,458,205,51)
const IMAGE := Rect2(320,0,640,432)
const BACK := Rect2(22,484,157,43)
const Album := preload("res://story_album.gd")

# Two starting points on the same spread. Keep both saved journeys,
# including the older ferry_seats key, independent of the selected cover.
static func at_ferry(g)->bool:
	return g.focus>=0 and g.focus<SEEDS.size() and SEEDS[g.focus]=="ferry_seats"

# A second illustration uses a separate save even when it starts at
# the same mooring. Keep the two directions of the cover switch together.
const VARIANTS:={
	"supper":{"slot":"double_swallow","title":"和娘缝双燕","turn":"和娘缝双燕","back":"换到给爹留饭"},
	"net_haul":{"slot":"quay_fishing","title":"石阶垂钓","turn":"石阶垂钓","back":"换到两股缆过桩"},
	"egret_race":{"slot":"pear_dipper","title":"一瓢春天","turn":"一瓢春天","back":"换到与鹭同归"},
	"tea_prints":{"slot":"channel","title":"鞋底下的曲子","turn":"鞋底下的曲子","back":"换到茶柜对拓"},
	"ferry_seats":{"slot":"mill_steps","title":"帮爹搭跳板","turn":"换到搭跳板","back":"换到排座上船"},
	Moon.SEED:{"slot":Moon.CHAPTER,"title":Moon.TITLE,"turn":"水底半轮月","back":"换到扬帆"},
	"tea_moon":{"slot":"bridge_mirror","title":"桥上两个人","turn":"桥上两个人","back":"换到竹筛抱月"},
	"carp_knot":{"slot":"net_shadow","title":"漏网的鱼","turn":"漏网的鱼","back":"换到解鱼结"}
}

static func double_page(i:int)->bool:
	return i>=0 and i<SEEDS.size() and VARIANTS.has(SEEDS[i])

static func has_other(g)->bool:
	return double_page(g.focus)

static func corner(pos:Vector2)->Rect2:
	return Rect2(pos+Vector2(193,6),Vector2(32,38))

static func other(g,i:int)->bool:
	return i>=0 and i<SEEDS.size() and g.sample_turns.has(SEEDS[i])

static func switch_label(g)->String:
	var pair:Dictionary=VARIANTS[SEEDS[g.focus]]
	return pair.back if other(g,g.focus) else pair.turn

static func title(g,i:int)->String:
	return VARIANTS[SEEDS[i]].title if other(g,i) else TITLES[i]

static func key(i:int,earlier:bool)->String:
	var seed:String=SEEDS[i]
	return VARIANTS[seed].slot if earlier and VARIANTS.has(seed) else seed

static func change_start(g)->void:
	if not has_other(g):return
	var seed:String=SEEDS[g.focus]
	if g.sample_turns.has(seed):g.sample_turns.erase(seed)
	else:g.sample_turns[seed]=true
	g.sample_error=""
	var front:bool=g.sample_saves[g.focus]
	g.sample_saves[g.focus]=g.sample_backs[g.focus]
	g.sample_backs[g.focus]=front
	g.renderer.queue_redraw()

static func browse(g) -> void:
	g.sample_turns.clear()
	g.sample_backs.clear()
	g.sample_error = ""
	g.screen = "samples"
	g.focus = 0
	# Look up saves once on entering the album, never in a draw loop.
	g.sample_saves.clear()
	for i in SEEDS.size():
		g.sample_saves.append(has_slot(slot(g.main_save_path,i)))
		if double_page(i):g.sample_backs[i]=has_slot(slot(g.main_save_path,i,true))

static func has_slot(path: String) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")

static func slot(main_path:String,index:int,earlier:=false)->String:
	return main_path.get_basename()+".sample_"+key(index,earlier)+".cfg"

static func seed_path(index:int,earlier:=false)->String:
	# Both sides start from the same location but keep separate save paths.
	var shared:bool=SEEDS[index] in [Moon.SEED,"egret_race","net_haul"]
	var file:String=key(index,earlier and not shared)+".cfg"
	var bundled:=OS.get_executable_path().get_base_dir().path_join("samples").path_join(file)
	if FileAccess.file_exists(bundled):return bundled
	if OS.has_feature("editor"):
		var project:=ProjectSettings.globalize_path("res://").path_join("../release/samples").simplify_path()
		return project.path_join(file)
	return bundled

static func pause_options(g,options:Array) -> Array:
	if g.sample_index<0:return options
	if g.sample_replay:
		for i in options.size():
			if options[i] in ["存档并回标题","保存并回标题"]:options[i]="结束重玩，回标题"
	options.insert(1,CLOSE_REPLAY if g.sample_replay else ALBUM)
	return options

static func return_to_album(g) -> void:
	var index:int=g.sample_index
	var early:=other(g,index)
	if index<0:return
	g.return_to_title()
	if g.screen!="title":return
	browse(g)
	g.focus=index
	if early and has_other(g):change_start(g)
	g.renderer.queue_redraw()

static func can_replay(g) -> bool:
	return g.focus>=0 and g.focus<g.sample_saves.size() and g.sample_saves[g.focus]

static func open(g,index:int,replay:=false)->void:
	if index>=SEEDS.size():
		g.screen="title";g.focus=0;return
	var path:=slot(g.main_save_path,index,other(g,index))
	if g.writer.poll(true)!=OK:
		g.sample_error="上次的存档还没写好。请先回标题。";return
	var existing := not replay and has_slot(path)
	var muted_before:bool=g.muted
	var sync_before:bool=g.sync_to_display
	if not g.load_slot(path if existing else seed_path(index,other(g,index))):
		g.sample_error="片段存档暂时读不出来。" if existing else "没找到这个片段的样档，请检查游戏的 samples 文件夹。"
		return
	if not existing:
		g.muted=muted_before
		g.sync_to_display=sync_before
	g.sample_index=index
	g.sample_replay=replay
	g.save_path=path
	g.writer.path=ProjectSettings.globalize_path(path)
	# The shipped seed is read-only. Even an unchanged first save needs its own file.
	g.retry_save = not existing
	g.apply_frame_pacing()
	AudioServer.set_bus_mute(0,g.muted)
	g.begin(false)
	if SEEDS[index]==Moon.SEED and other(g,index) and g.screen=="river_skiff":
		var boat=g.skiff
		if not existing:
			boat.sight.chart(g,boat)
		elif boat.sight.can_read(g,boat):
			boat.words="水面还有一点青光。按 X 划过去，靠近了再探水。" if boat.sight.solved(g) else "点左上角罗盘或按 X，读一读盘背的诗。"
		elif not boat.inside_reach and g.notes.has("moon_cup") and not g.notes.has("cup_mate"):
			boat.words="把半只青盏带回西渡，找桥东的茶伯瞧瞧。"
	if SEEDS[index]=="duck_ferrier" and g.screen=="walk" and g.duck_duet.ferrier.available(g) and (not existing or g.world.has("sample_ferrier_course")):
		g.duck_course.open(g)
		g.duck_duet.open(g,int(g.world.get("sample_ferrier_course",g.duck_course.layout.ORIGINAL)),true)

	if g.screen!="walk":return
	# An unfinished close-up can be resumed here. If the player has
	# walked away, respect the place they chose to save instead.
	match key(index,other(g,index)):
		"double_swallow":
			if not existing:
				g.source="swatch_table"
				g.Dye.act(g,"swatch")
				g.swatch.key(g,KEY_E)
				g.swatch.thread.invite(g)
		"quay_fishing":
			if not existing:g.fishing.open(g)
		"channel":
			if not existing:g.Channel.open_knot(g)
		"net_shadow","bridge_mirror","pear_dipper":
			# After leaving the memory, let a saved walk continue in place.
			if not existing:
				g.wayslip.prints.open(g,1 if SEEDS[index]=="egret_race" else 0)
				g.wayslip.prints.memory(g).open(g)
		"yard_feather","yard_duet","water_stones","swallow_tail","hoop_run","eaves_rain":
			open_street_game(g,SEEDS[index],existing)
		"red_thread":
			if g.room=="marsh" and g.hero.distance_to(Vector2(336,744))<15 and not g.notes.has("mended_net"):
				g.net_mend.open(g)
		"carp_knot":g.wayslip.carp.reach(g)
		"tea_moon":g.wayslip.moon.reach(g)
		"egret_race":
			var start:Vector2=g.egret_run.STONES["乌篷"]
			if g.hero.distance_to(start)<22 and g.wayslip.route(g)=="west" and not g.wayslip.carp.back(g):
				g.egret_run.open(g)

static func open_street_game(g,key:String,existing:bool)->void:
	if g.room!="street":return
	match key:
		"yard_feather","yard_duet":
			if g.hero.distance_to(g.jianzi.FOOT)<18:g.jianzi.open(g)
		"water_stones":
			if g.hero.distance_to(g.skipping.FOOT)<18:g.skipping.open(g)
		"eaves_rain":
			if g.hero.distance_to(g.garden.FOOT)<18:g.garden.open(g)
		"swallow_tail":
			if not existing:g.kite.borrow(g)
		"hoop_run":
			if not existing:g.hoop.action(g)

static func page_at(focus:int)->int:
	return floori(float(mini(focus,SEEDS.size()-1))/PAGE_SIZE)

static func turn(g,direction:int)->void:
	var current:=page_at(g.focus)
	var next:=clampi(current+direction,0,page_at(SEEDS.size()-1))
	if current==next:return
	g.focus=mini(next*PAGE_SIZE+g.focus%PAGE_SIZE,SEEDS.size()-1)
	g.sample_error="";g.renderer.queue_redraw()

static func flip_click(g,at:Vector2,button:int)->bool:
	if button==MOUSE_BUTTON_WHEEL_DOWN:turn(g,1)
	elif button==MOUSE_BUTTON_WHEEL_UP:turn(g,-1)
	elif button==MOUSE_BUTTON_LEFT and EARLIER.has_point(at) and has_other(g):change_start(g)
	elif button==MOUSE_BUTTON_LEFT and REPLAY.has_point(at) and can_replay(g):open(g,g.focus,true)
	elif button==MOUSE_BUTTON_LEFT and BACK.has_point(at):open(g,SEEDS.size())
	elif button==MOUSE_BUTTON_LEFT and NEXT.has_point(at):turn(g,1)
	elif button==MOUSE_BUTTON_LEFT and PREVIOUS.has_point(at):turn(g,-1)
	elif button==MOUSE_BUTTON_LEFT:
		var box:Rect2=g.renderer.front_menu_box()
		var first:=page_at(g.focus)*PAGE_SIZE
		for i in range(first,mini(first+PAGE_SIZE,SEEDS.size())):
			if double_page(i) and corner(box.position+Vector2(0,(i-first)*box.size.y)).has_point(at):
				g.focus=i
				change_start(g)
				return true
		return false
	else:return false
	return true

static func row_at(g,at:Vector2,box:Rect2)->int:
	if EARLIER.has_point(at) and has_other(g):return -1
	if REPLAY.has_point(at) and can_replay(g):return -1
	if g.focus<SEEDS.size() and (START.has_point(at) or IMAGE.has_point(at)):return g.focus
	var first:=page_at(g.focus)*PAGE_SIZE
	for i in range(first,mini(first+PAGE_SIZE,SEEDS.size())):
		if Rect2(box.position+Vector2(0,(i-first)*box.size.y),box.size-Vector2(0,3)).has_point(at):return i
	return -1

static func draw(v, g) -> void:
	Album.draw(v, g)
