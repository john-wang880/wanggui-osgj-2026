extends RefCounted

const TITLES:=["给爹留饭","茶柜对拓","豆子的归路图","归家的第一筷","隔水应声","钩住旧灯","给橘子挪个凳","撑一篙去芦湾","和豆子折纸船","回到标题"]
const SEEDS:=["supper","tea_prints","sketch","first_bites","ferry_call","west_hook","cat_step","reed_bay","fold_boat"]
const INTRO:=[
	"门边矮凳上留着一只青碗。端去饭桌，给还没回家的爹留个位子。",
	"拿起柜边的拓片，到窗前叠上另一张，找一找薄纸里共用的墨痕。",
	"豆子在西渡等你。带着他画的鱼和树杈，到河边找画里的地方。",
	"爹娘都在桌边了。翻过爹的碗，看看第一筷想夹给谁。",
	"白牌已经竖起。点眼前的招船板，听沈娘从南阶敲来怎样的间隔。",
	"长钩已经在手里。站在低阶按 E，拨开浮枝，把旧灯拖回岸边。",
	"橘子蹲在高架上，眼睛却看着地面。点点它，找个地方给它落脚。",
	"岸边系着竹排。想撑到对岸，就解开缆绳；要是苇叶间有动静，也可以先去棚下坐坐。",
	"手里有一角透着鱼纹的薄纸。豆子坐在面前，把纸递给他，看看两个人能折出什么。"
]
const PLACES:=["阿澄家","桥东茶铺","柳桥水街","阿澄家","西渡 · 柳桥西口","西渡 · 低木阶","西渡 · 网棚","芦湾 · 东码头","纸坊 · 晒纸架下"]
const PLATES:=preload("res://assets/street_stories.webp")
const NEW_PLATES:=preload("res://assets/river_stories.webp")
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

static func draw(v,g)->void:
	var paper:=Color("#f1ead9")
	var line:=Color("#bcad8c")
	v.draw_rect(Rect2(0,0,960,540),paper)
	v.draw_rect(Rect2(0,0,309,540),Color("#e6ddc8"))
	v.draw_line(Vector2(309,0),Vector2(309,540),line,1)
	v.label_text(Vector2(41,68),"水街片段",37,INK,true)
	v.label_text(Vector2(43,96),"每个片段单独存档",15,Color("#5f6c58"))
	var box:Rect2=v.front_menu_box()
	for i in TITLES.size():
		var row:=Rect2(box.position+Vector2(0,i*box.size.y),box.size-Vector2(0,3))
		var active:bool=g.focus==i
		if active:
			v.draw_rect(row,Color("#d1c3a3"))
			v.draw_rect(Rect2(row.position+Vector2(0,7),Vector2(3,row.size.y-14)),SEAL)
		elif i<SEEDS.size():
			v.draw_line(row.position+Vector2(12,row.size.y),Vector2(row.end.x-10,row.end.y),Color("#c7bca36b"),1)
		v.label_text(row.position+Vector2(15,27),TITLES[i],19 if i<SEEDS.size() else 16,INK,true)
	v.label_text(Vector2(43,515),"W / S 选段　　E 进入",15,Color("#5c6657"))
	if g.focus>=SEEDS.size():
		v.draw_texture_rect_region(v.STREET,IMAGE,v.photo_crop(Rect2(327,193,1064,691),IMAGE))
		v.label_text(Vector2(348,424),"望归",42,INK,true)
		return
	var i:int=g.focus
	var plate:=PLATES
	var tile:=Rect2((i%2)*600,floori(i/2.0)*345,600,345)
	if SEEDS[i] in ["reed_bay","fold_boat"]:
		plate=NEW_PLATES
		tile=Rect2(0 if SEEDS[i]=="reed_bay" else 600,0,600,345)
	v.draw_texture_rect_region(plate,IMAGE,tile)
	v.draw_line(IMAGE.end-Vector2(IMAGE.size.x,-2),IMAGE.end+Vector2(0,2),line,1)
	v.label_text(Vector2(348,393),PLACES[i],16,SEAL,true)
	v.label_text(Vector2(346,433),TITLES[i],31,INK,true)
	var slot_path:=slot(g.main_save_path,i)
	var played:=FileAccess.file_exists(slot_path) or FileAccess.file_exists(slot_path+".bak")
	v.wrapped_text(Vector2(348,468),INTRO[i] if g.sample_error=="" else g.sample_error,367,17,INK if g.sample_error=="" else SEAL,25)
	v.draw_rect(START,INK)
	v.center(START.get_center()+Vector2(0,7),"接着上次玩　›" if played else "进入片段　›",18,paper,true)
