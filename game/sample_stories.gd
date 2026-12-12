extends RefCounted

const TITLES:=["给爹留饭","茶柜对拓","跟沈娘赛木鸭","两股缆过桩","接一家人回西渡","循纸屑到旧纸坊","借一帆风到芦湾","隔水应声","钩住旧灯","给橘子挪个凳","撑一篙去芦湾","和豆子折纸船","豆子的归路图","归家的第一筷","回到标题"]
const SEEDS:=["supper","tea_prints","duck_ferrier","net_haul","ferry_seats","paper_water","blue_sail","ferry_call","west_hook","cat_step","reed_bay","fold_boat","sketch","first_bites"]
const SKIFF:=preload("res://assets/skiff_stories.webp")
const PLATES:=preload("res://assets/street_stories.webp")
const RIVER:=preload("res://assets/river_stories.webp")
const FERRY:=preload("res://assets/ferry_stories.webp")
# Each cover keeps its own plate and crop when the chapters move to another page.
const CHAPTERS:={
	"duck_ferrier":["西渡 · 借用台","你放枣木鸭，沈娘放白头鸭。看她怎样拨水过门，也试试能不能先靠岸。",preload("res://assets/duck_ferrier_cover.webp"),-1],
	"paper_water":["旧纸坊 · 纸渠","一叶小划子停在碎纸漂来的汊口。按住右键画过浅滩，去晾纸墙下的木梯找爹。",SKIFF,0],
	"blue_sail":["南市 · 染坊埠头","小满把靛布帆借给了你。升帆，放松帆脚，试试能不能一路借风到白芦花下。",SKIFF,1],
	"supper":["阿澄家","门边矮凳上留着一只青碗。端去饭桌，给还没回家的爹留个位子。",PLATES,0],
	"tea_prints":["桥东茶铺","拿起柜边的拓片，到窗前叠上另一张，找一找薄纸里共用的墨痕。",PLATES,1],
	"net_haul":["西渡 · 兜网桩","木托已经进了网。握住蓝结转过窄头，唤沈娘一同收缆，看看两根桩之间能不能过。",FERRY,0],
	"ferry_seats":["纸坊 · 渡台","跟沈娘说要安排座位。一家人坐稳后，你可以亲自掌舵，绕过芦滩和旧桥石脚，把他们送回西渡。",FERRY,1],
	"sketch":["柳桥水街","豆子在西渡等你。带着他画的鱼和树杈，到河边找画里的地方。",PLATES,2],
	"first_bites":["阿澄家","爹娘都在桌边。给他们夹一筷，再端起自己的碗，接他们夹回来的菜。",PLATES,3],
	"ferry_call":["西渡 · 柳桥西口","白牌已经竖起。点眼前的招船板，听沈娘从南阶敲来怎样的间隔。",PLATES,4],
	"west_hook":["西渡 · 低木阶","长钩已经在手里。站在低阶按 E，拨开浮枝，把旧灯拖回岸边。",PLATES,5],
	"cat_step":["西渡 · 网棚","橘子蹲在高架上，眼睛却看着地面。点点它，找个地方给它落脚。",PLATES,6],
	"reed_bay":["芦湾 · 东码头","岸边系着竹排。想撑到对岸，就解开缆绳；要是苇叶间有动静，也可以先去棚下坐坐。",RIVER,0],
	"fold_boat":["纸坊 · 晒纸架下","手里有一角透着鱼纹的薄纸。豆子坐在面前，把纸递给他，看看两个人能折出什么。",RIVER,1]
}
const PAGE_SIZE:=6
const PREVIOUS:=Rect2(41,441,73,34)
const NEXT:=Rect2(205,441,73,34)
const START:=Rect2(741,463,168,43)
const IMAGE:=Rect2(347,35,563,324)
const INK:=Color("#33473c")
const SEAL:=Color("#94503a")

static func slot(main_path:String,index:int)->String:
	return main_path.get_basename()+".sample_"+SEEDS[index]+".cfg"

static func seed_path(index:int)->String:
	var file:String=SEEDS[index]+".cfg"
	var bundled:=OS.get_executable_path().get_base_dir().path_join("samples").path_join(file)
	if FileAccess.file_exists(bundled):return bundled
	if OS.has_feature("editor"):
		var project:=ProjectSettings.globalize_path("res://").path_join("../release/samples").simplify_path()
		return project.path_join(file)
	return bundled

static func open(g,index:int)->void:
	if index>=SEEDS.size():
		g.screen="title";g.focus=0;return
	var path:=slot(g.main_save_path,index)
	var existing:=FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")
	if g.writer.poll(true)!=OK:
		g.sample_error="上次的存档还没写好。请先回标题。";return
	var muted_before:bool=g.muted
	var sync_before:bool=g.sync_to_display
	if not g.load_slot(path if existing else seed_path(index)):
		g.sample_error="片段存档暂时读不出来。" if existing else "没找到这个片段的样档，请检查游戏的 samples 文件夹。"
		return
	if not existing:
		g.muted=muted_before
		g.sync_to_display=sync_before
	g.save_path=path
	g.writer.path=ProjectSettings.globalize_path(path)
	g.retry_save=false
	g.apply_frame_pacing()
	AudioServer.set_bus_mute(0,g.muted)
	g.begin(false)
	if SEEDS[index]=="duck_ferrier" and g.screen=="walk" and g.duck_duet.ferrier.available(g) and (not existing or g.world.has("sample_ferrier_course")):
		g.duck_course.open(g)
		g.duck_duet.open(g,int(g.world.get("sample_ferrier_course",g.duck_course.layout.ORIGINAL)),true)

static func page_at(focus:int)->int:
	return floori(float(focus)/PAGE_SIZE)

static func turn(g,direction:int)->void:
	var current:=page_at(g.focus)
	var next:=clampi(current+direction,0,page_at(TITLES.size()-1))
	if current==next:return
	g.focus=mini(next*PAGE_SIZE+g.focus%PAGE_SIZE,TITLES.size()-1)
	g.sample_error="";g.renderer.queue_redraw()

static func flip_click(g,at:Vector2,button:int)->bool:
	if button==MOUSE_BUTTON_WHEEL_DOWN:turn(g,1)
	elif button==MOUSE_BUTTON_WHEEL_UP:turn(g,-1)
	elif button==MOUSE_BUTTON_LEFT and NEXT.has_point(at):turn(g,1)
	elif button==MOUSE_BUTTON_LEFT and PREVIOUS.has_point(at):turn(g,-1)
	else:return false
	return true

static func row_at(g,at:Vector2,box:Rect2)->int:
	if g.focus<SEEDS.size() and START.has_point(at):return g.focus
	var first:=page_at(g.focus)*PAGE_SIZE
	for i in range(first,mini(first+PAGE_SIZE,TITLES.size())):
		if Rect2(box.position+Vector2(0,(i-first)*box.size.y),box.size-Vector2(0,3)).has_point(at):return i
	return -1

static func picture(v,chapter:Array,box:Rect2)->void:
	var index:int=chapter[3]
	if index<0:
		v.draw_texture_rect(chapter[2],box,false);return
	v.draw_texture_rect_region(chapter[2],box,Rect2((index%2)*600,floori(index/2.0)*345,600,345))

static func draw(v,g)->void:
	var paper:=Color("#f1ead9")
	var line:=Color("#bcad8c")
	v.draw_rect(Rect2(0,0,960,540),paper)
	v.draw_rect(Rect2(0,0,309,540),Color("#e6ddc8"))
	v.draw_line(Vector2(309,0),Vector2(309,540),line,1)
	v.label_text(Vector2(36,64),"水街片段",37,INK,true)
	v.label_text(Vector2(38,92),"每个片段单独存档",15,Color("#5f6c58"))
	var box:Rect2=v.front_menu_box()
	var page:=page_at(g.focus)
	var first:=page*PAGE_SIZE
	for i in range(first,mini(first+PAGE_SIZE,TITLES.size())):
		var row:=Rect2(box.position+Vector2(0,(i-first)*box.size.y),box.size-Vector2(0,3))
		if g.focus==i:
			v.draw_rect(row,Color("#d3c5a8"))
			v.draw_rect(Rect2(row.position+Vector2(0,6),Vector2(3,row.size.y-12)),SEAL)
		else:v.draw_line(row.position+Vector2(6,row.size.y),row.end-Vector2(4,0),Color("#c7bca36b"),1)
		if i<SEEDS.size():
			var chapter:Array=CHAPTERS[SEEDS[i]]
			picture(v,chapter,Rect2(row.position+Vector2(10,6),Vector2(62,36)))
			v.label_text(row.position+Vector2(83,23),TITLES[i],17,INK,true)
			v.label_text(row.position+Vector2(83,42),chapter[0],13,Color("#646e60"))
		else:v.label_text(row.position+Vector2(12,32),"‹  回到标题",18,INK,true)
	var last:=page_at(TITLES.size()-1)
	for direction in [-1,1]:
		var rect:=PREVIOUS if direction<0 else NEXT
		var visible_page:bool=page+direction>=0 and page+direction<=last
		if visible_page:v.draw_rect(rect,Color("#cfc2a6"))
		v.center(rect.get_center()+Vector2(0,5),"‹ 上一页" if direction<0 else "下一页 ›",15,INK if visible_page else Color("#8b897a"))
	v.center(Vector2(159,463),"%d / %d"%[page+1,last+1],15,INK)
	v.label_text(Vector2(36,510),"← → 翻页　 W / S 选段",14,Color("#5c6657"))
	if g.focus>=SEEDS.size():
		v.draw_texture_rect_region(v.STREET,IMAGE,v.photo_crop(Rect2(327,193,1064,691),IMAGE))
		v.label_text(Vector2(348,424),"望归",42,INK,true);return
	var chapter:Array=CHAPTERS[SEEDS[g.focus]]
	picture(v,chapter,IMAGE)
	v.draw_line(IMAGE.end-Vector2(IMAGE.size.x,-2),IMAGE.end+Vector2(0,2),line,1)
	v.label_text(Vector2(348,393),chapter[0],16,SEAL,true)
	v.label_text(Vector2(346,433),TITLES[g.focus],31,INK,true)
	var slot_path:=slot(g.main_save_path,g.focus)
	var played:=FileAccess.file_exists(slot_path) or FileAccess.file_exists(slot_path+".bak")
	v.wrapped_text(Vector2(348,468),chapter[1] if g.sample_error=="" else g.sample_error,367,17,INK if g.sample_error=="" else SEAL,25)
	v.draw_rect(START,INK)
	v.center(START.get_center()+Vector2(0,7),"接着上次玩　›" if played else "进入片段　›",18,paper,true)
