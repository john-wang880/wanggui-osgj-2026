extends RefCounted

const TITLES:=["给爹留饭","茶柜对拓","豆子的归路图","归家的第一筷","回到标题"]
const SEEDS:=["supper","tea_prints","sketch","first_bites"]
const INTRO:=[
	"雨才停。走到矮凳旁，端起青碗，把它放在爹平常坐的那边。",
	"两张石尺拓片已在茶铺。走近木夹，对着看一看铜钉和泥线。",
	"人都上了岸。去找西渡的豆子，问问他画的鱼和树杈。",
	"爹和娘都在桌边。与娘说话，翻过爹的碗，再坐下夹一筷菜。"
]
const IMAGES:=[
	preload("res://assets/supper_table.webp"),preload("res://assets/tide_rubbing.webp"),
	preload("res://assets/route_drawings.png"),preload("res://assets/meal.png")
]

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
	v.draw_rect(Rect2(0,0,960,540),Color("#223a34"))
	v.label_text(Vector2(65,86),"水街片段",38,v.CREAM,true)
	v.label_text(Vector2(65,122),"每个片段独立存档",17,v.MINT)
	v.front_menu()
	if g.focus<SEEDS.size():
		var frame:=Rect2(355,79,533,248)
		var texture:Texture2D=IMAGES[g.focus]
		v.draw_rect(frame,Color("#dfd4b6"))
		if g.focus==2:v.route_drawing(1,frame.grow(-21))
		elif g.focus==0:
			var scale_:=minf(frame.size.x/texture.get_width(),frame.size.y/texture.get_height())
			var size_:=texture.get_size()*scale_
			v.draw_texture_rect(texture,Rect2(frame.get_center()-size_*.5,size_),false)
		else:
			var crop:=Rect2(Vector2.ZERO,texture.get_size())
			if g.focus==3:crop=Rect2(466,195,1010,470)
			v.draw_texture_rect_region(texture,frame,v.photo_crop(crop,frame))
		v.label_text(Vector2(355,369),TITLES[g.focus],25,v.CREAM,true)
		var path:=slot(g.main_save_path,g.focus)
		var played:=FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")
		v.label_text(Vector2(730,368),"续上次的片段" if played else "从片段开头",16,v.MINT)
		v.wrapped_text(Vector2(355,405),INTRO[g.focus],526,18,v.MINT,28)
	v.label_text(Vector2(65,485),g.sample_error if g.sample_error!="" else "W / S 选择　 E 进入　 Esc 返回",16,v.GOLD)
