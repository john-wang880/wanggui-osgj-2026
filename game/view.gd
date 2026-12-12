extends "res://mill_fit_art.gd"
const INK=Color("#213932")
const Portraits=preload("res://speaker_portraits.gd")
const DIM=Color("#c2d0bb")
func menu(x:int,y:int,width:int,pitch:=40,limit:=10)->void:
	var choices:Array=g.menu_items()
	var first:=clampi(g.focus-limit+1,0,maxi(0,choices.size()-limit))
	for i in range(first,mini(first+limit,choices.size())):
		var pos:=Vector2(x,y+(i-first)*pitch)
		var hot:bool=i==g.focus
		draw_rect(Rect2(pos,Vector2(width,pitch-4)),Color("#dbc197") if hot else Color("#29453cee"))
		if hot:rect(pos.x,pos.y,4,pitch-4,GOLD)
		label_text(pos+Vector2(13,pitch*.60),("›  " if hot else "   ")+str(choices[i]),17,INK if hot else CREAM)
func inspecting_hand_lamp()->bool:
	return g.screen=="interact" and g.source=="lamp_detail" and g.world.get("lamp_seat","bag")=="bag"

func front_limit()->int:
	return 9 if g.screen in ["interact","bag","pause","overwrite"] and not inspecting_hand_lamp() else 10

func front_menu_box()->Rect2:
	if inspecting_hand_lamp():return Rect2(55,168,355,40)
	match g.screen:
		"title":return Rect2(52,319,254,42)
		"pause":return Rect2(58,208,292,46)
		"ending":return Rect2(43,334,207,40)
		"samples":return Rect2(28,110,254,53)
	var height:int=mini(9,g.menu_items().size())*40+120
	return Rect2(283,int((540-height)/2)+54,393,40)

func front_menu()->void:
	var box:=front_menu_box()
	menu(int(box.position.x),int(box.position.y),int(box.size.x),int(box.size.y),front_limit())

func front_row(at:Vector2)->int:
	if g.screen=="bag":return g.pocket.row_at(at,g.menu_items().size())
	if g.screen=="samples":return g.Samples.row_at(g,at,front_menu_box())
	var box:=front_menu_box()
	var count:int=g.menu_items().size()
	var limit:=front_limit()
	var first:=clampi(g.focus-limit+1,0,maxi(0,count-limit))
	for i in mini(count,limit):
		if Rect2(box.position+Vector2(0,i*box.size.y),box.size-Vector2(0,4)).has_point(at):return first+i
	return -1

func last_visit()->String:
	var saved:Dictionary=g.known_save
	var place:String=g.Map.NAMES.get(saved.get("room",""),"")
	var pages=saved.get("notes",[])
	if pages is Array:
		for i in range(pages.size()-1,-1,-1):
			if g.Notebook.ENTRIES.has(pages[i]):
				return place+"　·　"+str(g.Notebook.ENTRIES[pages[i]][0])
	return place

# The river plate continues underneath the text. A graduated wash leaves the
# opposite shore visible and gives the menu a stable contrast on every scene.
const TITLE_SHADE := preload("res://assets/title_wash.tres")
# A lit wick in its little wooden float marks the current choice.
func wick_cursor(at: Vector2) -> void:
	draw_circle(at + Vector2(0, -3), 8, Color("#f3c77b16"), true, -1, true)
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -10), at + Vector2(3, -4), at + Vector2(2, -1),
		at + Vector2(-2, -1), at + Vector2(-3, -4)
	]), Color("#ffe6a9"))
	draw_polyline(PackedVector2Array([
		at + Vector2(-8, 0), at + Vector2(-4, 4), at + Vector2(4, 4), at + Vector2(8, 0)
	]), GOLD, 1.5, true)
	draw_line(at + Vector2(-4, 7), at + Vector2(3, 7), Color("#9cbeb3"), 1, true)

func river_choices() -> void:
	var box := front_menu_box()
	var choices: Array = g.menu_items()
	for i in choices.size():
		var row := Rect2(box.position + Vector2(0, i * box.size.y), box.size - Vector2(0, 4))
		var selected: bool = i == g.focus
		var baseline := row.position + Vector2(36, 26)
		if selected:
			draw_texture_rect(TITLE_SHADE, row, false)
			wick_cursor(row.position + Vector2(15, 19))
		label_text(baseline, str(choices[i]), 21 if selected else 18,
			Color("#ffe4a9") if selected else Color("#d8e1d8"), true)

func pause_page() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#0c1d2085"))
	draw_texture_rect(TITLE_SHADE, Rect2(0, 0, 610, 540), false)
	label_text(Vector2(64, 90), place_title(), 18, Color("#d2c3a0"), true)
	draw_line(Vector2(64, 103), Vector2(186, 103), Color("#b7a478a8"), 1)
	label_text(Vector2(60, 176), "歇一歇", 53, CREAM, true)
	river_choices()
	label_text(Vector2(64, 497), "↑ ↓ 选择　 E 确认　 Esc 继续", 14, DIM)

func title_page() -> void:
	draw_texture_rect_region(STREET, Rect2(0,0,960,540), Rect2(0,70,1536,864))
	draw_texture_rect(TITLE_SHADE,Rect2(0,0,700,540),false)
	var paper := Color("#fbf4e7")
	var amber := Color("#ecd19a")
	label_text(Vector2(54,76), "柳桥堡　·　雨歇", 17, Color("#d0ded3"), true)
	draw_line(Vector2(56,94),Vector2(259,94),Color("#8aa198"),1)
	label_text(Vector2(45,212), "望归", 99, paper, true)
	label_text(Vector2(55,264), "木托上的灯", 30, amber, true)
	if g.screen == "overwrite":
		return
	if not g.known_save.is_empty():
		label_text(Vector2(58,298),last_visit(),15,Color("#d6d9cc"))
	river_choices()
	label_text(Vector2(58,509), "W / S 选择　Enter 确认　或点击", 14, Color("#c8d2cf"))
const ACTIONS={
	"tea_paper":"看看柜边的拓片",
	"loft_window":"推开临街窗","xiaoman":"和小满说话","gauze_clip":"看看前杆夹子","swatch_table":"翻翻同批小样",
	"father":"和爹说话","chengsu":"和程素说话","douzi":"蹲下来和豆子说话","perch":"看看架上的橘子","stool":"查看矮凳","basket":"看看绳篓","net_pass":"探看网棚小路","dye_pass":"查看染坊侧门","sheet":"迎光看纸","frame":"挪一挪空纸框","iron":"摸摸断钩","clasp":"查看侧台铁环","longboard":"挪动长板","shortboard":"挪动短板","lightstand":"试试灯的位置","prow":"到船头看看",
	"boatwoman":"和沈娘说话","teaman":"和茶伯说话","adu":"和阿渡说话",
	"chair":"看看爹的椅子","upper":"探看高岸","ditch":"看看雨沟","gateface":"摸摸实心门板",
	"kettle":"看看炉上的茶","tracks":"查看湿脚印","landing":"走近检修道口",
	"dyer":"看看晾布的绳子","gauge":"查看石刻水尺","southbridge":"站在桥上辨方向",
	"reeds":"拨开芦根","blind":"在棚下看看","net":"翻看渔网"
}

func nearby_caption(b:Dictionary)->String:
	if b.id=="exit" and g.room=="home":return "E　去水街　 R　给门垫木楔"
	if b.id=="lamp" and g.bank_hook.available(g):return "N　伸钩下水　 E　蹲下细看"
	if b.id==g.jianzi.ID:return "E　踢门前的花毽"
	if b.id==g.kite.ID:return "E　拿起娘糊的纸燕"
	if b.id==g.vat.ID:return "E　到浆槽边抄纸"
	if b.id==g.rice.ID:return "E　看看桌上的粢饭"
	if b.id==g.skipping.ID:return "E　拣片石头打水漂"
	if b.id=="witness_post":return "E　摸摸桩上的旧缆槽"
	if b.id==g.hoop.ID:return "E　轻推圈沿" if g.hoop.upright else "E　扶起铁环"
	if b.id=="home_umbrella":return "E　拿起门边的油纸伞"
	if b.id in g.ford.IDS:return "E　踩上桥下的汀步"
	if b.id==g.repair_drawer.ID:return "E　拉开修灯的抽屉"
	if b.id=="bundle_chest":return "E　打开箱子，收拾包袱"
	if b.id=="chestnut_yoke":return "E　挑一担菱角"
	if b.id=="loose_caltrop":return "E　拣起红菱"
	var id:String=b.id
	if id.begins_with("yard_"):return "E　"+g.Map.Court.name_for(g,id)
	if g.Sketch.LOOKOUTS.has(id):return "R　照着草图看"
	if g.Sketch.BOARDS.has(id):return "E　读归路图" if g.world.get("sketch_site","")==id else "E　试放归路图"
	if id=="inlet" and g.world.rag and g.active=="float":return "E　放入北渠　 R　另系木片"
	if id=="bridge":return "E　扶栏看看　 L　贴栏寻声" if not g.knocking.listening else "L　贴栏寻声　 R　停听"
	if id==g.tofu.HOME:return "E　看看灶边的青盘" if g.world.has("tofu_fried") else ("E　回到铁锅旁" if g.world.has("tofu_frying") else "E　看看灶边的荷叶包")
	if id==g.fog_ferry.ID:return "E　问问船上的周伯"
	if id==g.fish_pen.ID:return "E　俯身看活水鱼围"
	if id=="fishing_rod":return "E　坐到石阶上钓鱼"
	if id=="river_skiff":return "E　解缆划船"
	if id in g.punt.IDS:return "E　解缆撑排" if g.punt.IDS[g.punt.dock(g.world)]==id else "E　查看空桩"
	if id=="plank":return "松开 E　放开木片" if g.hold else "按住 E　压住木片　 R　俯身辨声"
	var action:String=ACTIONS.get(id,b.label)
	match id:
		"rice_bench":action="把碗搁回矮凳" if g.Map.Supper.where(g.world)=="hand" else "端起爹的饭碗"
		"chair":
			if g.bowl_setting.may_open(g):action="放好饭碗　 R 亲手摆碗" if g.Map.Supper.where(g.world)=="hand" else "看看爹的椅子　 R 摆碗"
		"board_rim":action="看看踏板" if g.board.locked(g.world) else "试压踏板" if g.board.down(g.world) else ("用长钩带拉环" if g.active=="hook" else "探看拉环")
		"board_pin":action="查看锁销" if g.board.locked(g.world) else "推入短链销"
		"board_ring":action="将绳套上墙环" if g.world.get("board_line",false) and not g.board.down(g.world) else "看墙环"
		"board_rope":action="看绳头" if g.world.get("board_line",false) else "拿起绳圈"
		"board_post":action="试一试木桩"
		"board_helper":action="和茶伯一起放板"
		"teaman":action="看茶伯的空椅" if g.board.helping(g.world) else "和茶伯说话"
		"ferry_board":action=("收下招船板　 R　听沈娘敲船" if g.local_spots.has("boatwoman") else "收下招船板") if g.world.get("ferry_board_up",false) else "竖起招船板"
		"scoop_post":action="和沈娘收网" if g.world.get("landing_in_net",false) else "托起桩上的兜网"
		"shed_table":action="托起来看网眼"
		"shed_boat":action="看看缆桩旁"
		"shed_net":action="把网放回木板" if g.world.get("shed_net_up",false) else "把湿网挽到桩边"
		"measure_cart":action="把量布案推回桌间" if g.world.get("measure_parked",false) else "把量布案挪到栏边"
		"family_whistle":action="拿起床沿的竹哨"
		"mother":action="坐到桌边" if g.world.get("father_home",false) else ("给娘报信" if g.notes.has("report") and not g.told.has("mother") else "和娘说话")
		"perch":
			if g.world.get("cat_home",false):action="看看折好的网架"
		"net_pass","dye_pass":
			if g.world.get("cat_home",false):action="走网棚小路"
		"frame":action="看看让开的石阶" if g.world.get("frame_dry",false) else "挪一挪空纸框"
		"rack":action="看看台上的干布和火种" if g.world.hook else "看看借用台"
		"lamp":action="翻看旧灯" if g.world.lamp else ("伸出长钩" if g.active=="hook" else "探看桩边的木托")
		"gate":action="推门进后巷" if g.world.gate_open else ("用长钩挑闩" if g.active=="hook" else "查看格门")
		"gateback":action="回东岸水街" if g.world.gate_open else "从里面抬闩"
		"inlet":action="放下红布木浮" if g.active=="float" else "蹲到渠边"
		"outlet":action="蹲到墙脚石嘴旁"
		"channel_slabs":action="俯身听石缝"
		"channel_south":action="找石阶旁的漂物"
		"drift_west":action="取回拦枝上的木浮" if g.world.get("float_rest_north",false) else "看看岸桩拦枝"
		"bolt","backdoor":action=("进茶铺" if id=="bolt" else "进后巷") if g.world.shortcut else ("查看门上挂钩" if id=="bolt" else "试推后门")
		"winch","raftpin":action="试试系好的绳结" if g.world.get("gangway",false) else "查看浮桥的系绳"
		"wallgate","reedgate":action="穿过沿墙小门" if g.world.get("towpath",false) else "查看门环"
	return "E　"+action

func next_target_label(spot:Dictionary)->String:
	var name_ := str(spot.label)
	match spot.id:
		"north_w":name_ = "西岸出口"
		"north_e":name_ = "东岸出口"
		"south_w":name_ = "南市西埠出口"
		"south_e":name_ = "南市东埠出口"
	return "换目标 · "+name_

func passing_words()->void:
	var id:String=g.greeting.speaker
	if id=="" or not g.local_spots.has(id):return
	if g.chosen_spot!="" and g.chosen_spot!=id:return
	var b:Dictionary=g.local_spots[id]
	var speak_at:Vector2=(b.p-g.cam)*g.zoom_factor
	if not Rect2(-8,0,976,505).has_point(speak_at):return
	var replies:Array=g.greeting.reply.actions(g)
	if not replies.is_empty():g.greeting.reply.draw(self,g,replies);return
	var can_talk:bool=g.closest().get("id","")==id
	var words:String=g.greeting.words
	var reply:="E  和"+str(b.label)+"说话"
	if can_talk:
		var next:Dictionary=g.next_spot(b)
		if not next.is_empty():reply+="    F  "+next_target_label(next)
	var w:=SANS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+24
	if can_talk:w=maxf(w,SANS.get_string_size(reply,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+24)
	var x:=clampf(speak_at.x-w*.5,12,948-w)
	var height:=48.0 if can_talk else 32.0
	var y:=clampf(speak_at.y-139-height,9,361)
	if g.show_minimap and x+w>736 and y<136:
		x=maxf(12,731-w)
	var paper:=Color("#eee5cd")
	var tip_x:=clampf(speak_at.x,x+12,x+w-12)
	draw_colored_polygon(PackedVector2Array([Vector2(tip_x-5,y+height-1),Vector2(tip_x+5,y+height-1),Vector2(tip_x+1,y+height+7)]),paper)
	draw_rect(Rect2(x,y,w,height),paper)
	label_text(Vector2(x+12,y+22),words,16,INK)
	if can_talk:label_text(Vector2(x+12,y+42),reply,13,Color("#52635a"))

func prompt_icon(pos:Vector2,person:bool)->void:
	if person:
		draw_rect(Rect2(pos-Vector2(6,5),Vector2(12,9)),GOLD,false,1.5,true)
		draw_polyline(PackedVector2Array([pos+Vector2(-3,4),pos+Vector2(-3,7),pos+Vector2(1,4)]),GOLD,1.5,true)
		for x in [-3,0,3]:draw_circle(pos+Vector2(x,-.5),.8,GOLD)
	else:
		draw_arc(pos-Vector2(1.5,1.5),4.5,0,TAU,16,GOLD,1.6,true)
		draw_line(pos+Vector2(2,2),pos+Vector2(7,7),GOLD,1.8,true)

func draw_key(at:Vector2,key:String,width:float)->void:
	draw_rect(Rect2(at,Vector2(width,21)),Color("#eadfc5"))
	draw_rect(Rect2(at+Vector2(0,19),Vector2(width,2)),Color("#a29777"))
	center(at+Vector2(width*.5,15),key,13,INK)

func focus_point(spot:Dictionary)->Vector2:
	if spot.id=="family_whistle":return g.whistle.BED.get_center()
	if spot.id=="gauge":return Vector2(1057,653)
	if spot.id=="tea_paper":return Vector2(326,335)
	if g.room == "street":
		match spot.id:
			# The low coping is painted at y=474..486. Feet stay on the deck.
			"bridge":return Vector2(spot.p.x,480)
			"plank":return g.knocking.POST + Vector2(-15,-9)
	return spot.p - Vector2(0,9.0/g.zoom_factor)

func nearby()->void:
	var b:Dictionary=g.closest()
	if b.is_empty() or b.id==g.greeting.speaker or (b.id==g.hoop.ID and g.hoop.upright):return
	var anchor:Vector2=(focus_point(b)-g.cam)*g.zoom_factor
	if Rect2(13,65,934,400).has_point(anchor):
		draw_arc(anchor,7,0,TAU,20,Color("#292b23"),3,true)
		draw_arc(anchor,7,0,TAU,20,GOLD,1.6,true)
		draw_circle(anchor,2,GOLD,true,-1,true)
	var s:=nearby_caption(b)
	var split:=s.find("　")
	var key:=s.left(split) if split>=0 else "E"
	var action:=s.substr(split+1) if split>=0 else s
	var next:Dictionary={} if g.hold else g.next_spot(b)
	var kw:=maxf(25,SANS.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+10)
	var aw:=SANS.get_string_size(action,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
	var width:=kw+aw+33
	var next_words:="" if next.is_empty() else next_target_label(next)
	if not next.is_empty():width=maxf(width,68+SANS.get_string_size(next_words,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
	var y:=464 if not next.is_empty() else 492
	draw_rect(Rect2(18,y,width,58 if not next.is_empty() else 31),Color("#182f2df2"))
	draw_key(Vector2(26,y+5),key,kw)
	label_text(Vector2(35+kw,y+22),action,16,CREAM)
	if not next.is_empty():
		draw_key(Vector2(26,y+31),"F",25)
		label_text(Vector2(61,y+47),next_words,14,MINT)

func keyboard_page()->void:
	draw_rect(Rect2(0,0,960,540),Color("#0e201f93"))
	var box:=Rect2(197,65,566,410)
	draw_rect(box,Color("#eee6d1"))
	label_text(Vector2(231,109),"行走时的按键",26,PEN,true)
	var keys:=[["WASD / ↑↓←→","走动，也可点地面或点人交谈"],["X（撑伞、持哨用 I）","环顾四周，方向键选景，E 走近"],["Shift","快走"],["E / R","动手、说话 / 细看"],["Y","接附近刚才的话，按 1、2 回答"],["F","切换身边的人或物"],["G / O","设路签 / 跟着脚印走一段"],["点按 M","显示或收起小地图"],["按住 M","点地面落签，按 Tab 可用键盘选点"],["Q / Tab","行囊 / 手记，1、2 取包边的东西"],["H","想一想眼前的线索"]]
	if g.notes.has("sketch_fish") or g.notes.has("sketch_pole"):keys.append(["V","看随身草图、换图、收好"])
	var pitch:=mini(27,floori(251./maxi(1,keys.size()-1)))
	for i in keys.size():
		var y:=145+i*pitch
		label_text(Vector2(232,y),keys[i][0],16,PEN,true)
		label_text(Vector2(420,y),keys[i][1],16,PEN)
	draw_line(Vector2(231,407),Vector2(729,407),RULE,1)
	label_text(Vector2(232,444),"F1 / Esc　回到原地",15,FADED)
func place_title()->String:
	var place:String=g.Map.NAMES[g.room]
	if g.room=="street":place="西渡木埠" if g.hero.x<550 and g.hero.y>555 else ("西岸水街" if g.hero.x<545 else ("柳桥" if g.hero.x<940 else "东岸水街"))
	if g.room=="street" and g.hero.x<218 and g.hero.y<549:place="西岸网棚"
	return place

func hud()->void:
	if g.handoff.dragging:
		g.pocket.hud(self,g);return
	var place:=place_title()
	var needs_title:bool=not g.show_minimap or place!=g.Map.NAMES[g.room]
	var can_glance: bool = g.glance.available(g)
	var direction: String = g.Guide.cue(g)
	if direction.is_empty() and g.greeting.doorstep_time > 0:
		direction = g.greeting.DOORSTEP_WORDS
	if g.greeting.reply.opened and g.guide_target.is_empty():
		direction = ""
	var show_steps: bool = can_glance and g.scene_walk.can_follow(g)
	var place_x := 222 if show_steps else (119 if can_glance else 26)
	var heading_width := float(place_x - 18) if can_glance else 0.0
	if needs_title:
		heading_width = place_x + SERIF.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var caption_width := SANS.get_string_size(direction, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	if heading_width > 0 or caption_width > 0:
		var width := maxf(heading_width, caption_width + 26)
		var has_heading := heading_width > 0
		draw_texture_rect(TITLE_SHADE, Rect2(0, 12, width + 88, 64 if has_heading and caption_width > 0 else 36), false)
		if can_glance: g.glance.button(self, g)
		if show_steps:
			var following: bool = not g.scene_walk.pin_id.is_empty()
			var action := "停步" if following else "跟路签"
			if following and g.scene_walk.points.is_empty(): action = "寻路中"
			var base: Vector2 = g.scene_walk.FOLLOW.position
			draw_line(base + Vector2(0, 9), base + Vector2(0, 24), Color("#f9dda572"), 1)
			label_text(base + Vector2(13, 22), "O  " + action, 16, MINT if following else Color("#ffe4a5"), true)
		if needs_title: label_text(Vector2(place_x, 36), place, 18, CREAM, true)
		if caption_width > 0:
			label_text(Vector2(26, 63 if has_heading else 35), direction, 15, MINT if g.guide_target != "" else CREAM)
	if g.notice_time>0:
		var sw:=SANS.get_string_size(g.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+34
		rect(480-sw*.5,422,sw,34,Color("#182e43f2"));center(Vector2(480,445),g.notice,16,CREAM)
	var carried:String=g.world.get("yard_load","") if g.room=="court" else ""
	var item:String="湿布角" if carried=="cloth" else ("空竹筐" if carried=="basket" else (str(g.Story.ITEMS[g.active]) if g.active!="hands" else ""))
	if g.room=="home" and g.Map.Supper.where(g.world)=="hand":item="爹的饭碗"
	if not item.is_empty() and (g.active!="whistle" or not g.whistle.available(g)):
		var w:=SANS.get_string_size(item,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+23
		var edge:=730.0 if g.world.has("pocket_ties") else 822.0
		draw_rect(Rect2(edge-w,492,w,30),Color("#34483ded"))
		label_text(Vector2(edge-w+11,512),item,15,CREAM)
	g.pocket.hud(self,g)
	g.umbrella.hud(self,g)
	if g.kite.held(g):g.kite.hud(self,g)
	else:g.hoop.hud(self,g)
	if g.room=="street" and g.knocking.can_hear(g.hero) and g.closest().is_empty() and not g.knocking.listening:
		draw_rect(Rect2(18,492,100,30),Color("#18334aee"));draw_key(Vector2(24,497),"R",25)
		label_text(Vector2(58,513),"听声",15,CREAM)
	if g.knocking.listening:
		var sound_words:String="木片压住了，只剩流水。" if g.hold else ("笃　·　"+g.knocking.direction(g.hero) if g.knocking.pulse>0 else "水声……")
		rect(22,411,190,35,Color("#192d42e8"));rect(22,411,3,35,MINT)
		label_text(Vector2(36,434),sound_words,15,CREAM)
	if g.show_first_steps and g.closest().is_empty() and not g.greeting.reply.opened:
		var offer: bool = g.bowl_setting.first_offer(g)
		draw_texture_rect(TITLE_SHADE, Rect2(0, 489, 429 if offer else 180, 39), false)
		draw_key(Vector2(26,497), "WASD", 47)
		label_text(Vector2(84,514), "走动", 16, CREAM)
		if offer:
			draw_key(Vector2(143,497), "空格", 42)
			label_text(Vector2(196,514), "给爹留饭", 16, CREAM)
	nearby();passing_words()
	g.mother_walk.prompt(self,g)
	g.heel_walk.hud(self,g)
	g.bell_cat.hud(self,g)
	g.chestnuts.hud(self,g)
	g.whistle.draw(self,g)
	g.wayslip.draw(self,g)
	if g.bamboo_inlet.at_quay(g):g.testimony.button(self,g.mother_walk.ACTION,"T　随竹船回西渡")
	if g.market_lock.return_trip(g):g.market_lock.button(self,g.mother_walk.ACTION,"T　搭菜船回西渡")
func draw_lamp_body(foot:Vector2,height:float)->void:
	var lamp:=preload("res://assets/lamp_body.tres")
	var size:=lamp.get_size()*height/lamp.get_height()
	var box:=Rect2(foot-Vector2(size.x*.5,size.y),size)
	draw_texture_rect(lamp,box,false)
	if not g.world.get("lit",false):return
	var wick:=box.position+box.size*Vector2(.552,.657)
	draw_circle(wick,5,Color(1,.65,.19,.29),true,-1,true)
	draw_colored_polygon(PackedVector2Array([wick+Vector2(0,1),wick+Vector2(-2,-1),wick+Vector2(-1,-4),wick+Vector2(1,-7),wick+Vector2(2,-2)]),Color("#ffcd68"))

func illustration(id:String)->void:
	var p:=Vector2(139,442)
	if id in ["lamp","lamp_detail"] and g.last_action in ["dent","fiber","wick"]:
		match g.last_action:
			"dent":
				draw_circle(p,34,Color("#584838"),true,-1,true)
				draw_circle(p,29,Color("#a8835c"),true,-1,true)
				draw_arc(p+Vector2(-6,-3),14,.28,2.62,20,Color("#4e433a"),4,true)
				draw_arc(p+Vector2(-6,-2),14,.4,2.65,20,EDGE,1,true)
				for k in [Vector2(-20,-13),Vector2(17,14)]:draw_circle(p+k,2,Color("#d0ba87"))
			"fiber":
				for i in 4:
					var a:=PackedVector2Array()
					for j in 18:a.append(p+Vector2(-47+j*4,3*sin(j*.71+i*1.25)+i))
					draw_polyline(a,Color("#c6ab75") if i%2==0 else WOOD,2,true)
					draw_line(a[-1],a[-1]+Vector2(11+i*3,-7+i*5),EDGE,1,true)
			"wick":
				draw_lamp_body(p+Vector2(0,53),113)
		return
	match id:
		"lamp","lamp_detail","rack","boatwoman":
			timber(p+Vector2(-39,20),p+Vector2(40,17),8)
			draw_lamp_body(p+Vector2(0,20),98)
		"inlet","outlet","ditch","bridge","plank":
			for i in 4:draw_line(p+Vector2(-61,10+i*6),p+Vector2(60,6+i*6),Color("#608d85"),1,true)
			if id=="plank" or id=="bridge":timber(p+Vector2(24,7),p+Vector2(22,-37),9);timber(p+Vector2(-33,13),p+Vector2(19,-2),7)
			else:float_piece(p,g.world.rag)
		"gate","gateface","backdoor","bolt":gate_prop(p+Vector2(13,32),g.world.gate_open if id in ["gate","gateface"] else g.world.shortcut)
		_:
			var who:String=id if id in PEOPLE or id in GUEST_REGIONS else "acheng"
			draw_person(who,p+Vector2(0,42),0,0,2.06)
func speech_foot()->Vector2:
	var who:Dictionary=g.Conversation.partner(g)
	if who.is_empty() or g.lines.is_empty():return Vector2.INF
	if g.speaker=="阿澄":return (g.hero-g.cam)*g.zoom_factor
	if who.label==g.speaker or (g.source=="board_helper" and g.speaker=="茶伯"):return (who.p-g.cam)*g.zoom_factor
	return Vector2.INF

func speech_rect()->Rect2:
	var at:=speech_foot()
	if not at.is_finite():return Rect2()
	var line:String=g.lines[0]
	var offer:String=g.present_label(g.source)
	var controls:=("R "+offer+"　　" if offer!="" else "")+"E 或点击继续　 Esc 收起"
	var inset:=100.0 if Portraits.has_face(speaker_face()) else 0.0
	var text_width:=clampf(maxf(SANS.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x,SANS.get_string_size(controls,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)+38,246,422)
	var w:=text_width+inset
	var h:=maxf(119.0 if inset else 0.0,75.0+page_rows(line,text_width-32,19).size()*26)
	var here:Vector2=(g.hero-g.cam)*g.zoom_factor
	var partner_foot:Vector2=(g.Conversation.partner(g).p-g.cam)*g.zoom_factor
	var head:float=minf(here.y,partner_foot.y)-(112 if g.room in g.Map.OUTDOORS else 127)*g.zoom_factor
	var y:=clampf(head-h if head-h>=12 else maxf(here.y,partner_foot.y)+18,12,530-h)
	var x:=clampf(at.x-w*.55,15,945-w)
	return Rect2(x,y,w,h)

func speaker_face() -> String:
	if g.speaker=="阿澄":return "acheng"
	var person:Dictionary=g.Conversation.partner(g)
	if not person.is_empty() and (g.speaker==person.label or (person.id=="board_helper" and g.speaker=="茶伯")):
		return person.id
	return ""

func speech_card()->bool:
	var card:=speech_rect()
	if not card.has_area():return false
	var at:=speech_foot()
	var x:=card.position.x;var y:=card.position.y;var w:=card.size.x;var h:=card.size.y
	var above:bool=card.end.y<at.y
	var tip:=clampf(at.x,x+21,x+w-21)
	var line:String=g.lines[0]
	var offer:String=g.present_label(g.source)
	var controls:=("R "+offer+"　　" if offer!="" else "")+"E 或点击继续　 Esc 收起"
	draw_rect(Rect2(x+3,y+4,w,h),Color("#16262655"))
	draw_texture_rect(g.piling.PAPER,card.grow(2),false)
	var edge:=y+h if above else y
	var tail:=12 if above else -12
	draw_colored_polygon(PackedVector2Array([Vector2(tip-8,edge),Vector2(tip+7,edge),Vector2(tip,edge+tail)]),PAPER)
	var id:=speaker_face()
	var inset:=0.0
	if Portraits.has_face(id):
		var portrait:=Rect2(x+9,y+9,88,88)
		draw_rect(portrait.grow(1),Color("#9b8a6c"))
		Portraits.paint(self,id,portrait)
		inset=100.0
	label_text(Vector2(x+16+inset,y+25),g.speaker,16,Color("#73452d"),true)
	wrapped_text(Vector2(x+16+inset,y+52),line,w-32-inset,19,PEN,26)
	if g.stub.original(g) or g.window_knock.original(g):
		g.stub.ink(self,g,card);g.window_knock.ink(self,g)
		controls="F 追问红线处　 E 继续　 Esc 收起"
	label_text(Vector2(x+16+inset,y+h-11),controls,14,FADED)
	return true

const NARRATION_BOX:=Rect2(26,360,908,157)

func dialog_hit_box()->Rect2:
	if g.source==g.fog_ferry.ID and g.speaker=="周伯":return g.fog_ferry.WORDS
	var card:=speech_rect()
	return card if card.has_area() else NARRATION_BOX

func dialog()->void:
	if g.source==g.fog_ferry.ID and g.speaker=="周伯":g.fog_ferry.witness(self,g);return
	if speech_card():
		if g.testimony.speech(g):g.testimony.button(self,g.testimony.badge(speech_rect()),"B  摊开见闻图")
		return
	panel(NARRATION_BOX)
	rect(220,380,1,111,Color("#546860"))
	if g.source==g.tofu.HOME:
		if g.world.has("tofu_fried"):g.fry.draw_plate(self,Rect2(68,382,106,101),g.world.tofu_fried)
		elif g.world.has("tofu_frying"):g.fry.draw_saved_wok(self,Rect2(55,379,132,111),g.world.tofu_frying)
		else:draw_texture_rect(g.tofu.PARCEL,Rect2(55,379,132,111),false)
	else:illustration(g.source)
	if g.fry.invited(g):
		draw_rect(g.fry.INVITE,Color("#455c4b"))
		label_text(g.fry.INVITE.position+Vector2(14,22),"T　接着煎锅里的豆腐" if g.world.has("tofu_frying") else "T　解开荷叶，煎一盘豆腐",17,CREAM)
	label_text(Vector2(243,398),g.speaker,21,GOLD,true)
	if not g.lines.is_empty():wrapped_text(Vector2(244,437),g.lines[0],650,20,CREAM,31)
	var offer:String=g.present_label(g.source)
	label_text(Vector2(575,493),("R "+offer+"　　" if offer!="" else "")+"Esc 收起　 E 或点击继续",14,MINT)
func chart_flag(at:Vector2,col:Color)->void:
	draw_line(at+Vector2(0,-15),at,col,1.8,true)
	draw_colored_polygon(PackedVector2Array([at+Vector2(0,-16),at+Vector2(10,-13),at+Vector2(0,-9)]),col)

func chart_preview(id:String)->void:
	var hub:String=g.Chart.physical_node(g,id)
	var area:String=g.Guide.PLACES[hub][1]
	var spot:Vector2=g.Chart.VIEWS[hub]
	if id==g.Mark.ID or id=="":
		spot=g.map_mark.p if id==g.Mark.ID else g.hero
		spot.y-=45
		if area=="tea":spot.x+=768
	var tex:Texture2D
	if hub=="shed":tex=g.Map.Shed.FLOOR_ART
	elif hub=="east":tex=STREET
	else:tex=SCENERY[hub]
	var card:=Rect2(644,153,223,88)
	var sample:=Vector2(550,217)
	var origin:Vector2=(spot-sample*.5).clamp(Vector2.ZERO,tex.get_size()-sample)
	draw_rect(card.grow(2),Color("#739087"));draw_texture_rect_region(tex,card,Rect2(origin,sample))

func chart_button(box:Rect2,title:String,active:=false)->void:
	draw_rect(box,Color("#d9c391") if active else Color("#233e3d"))
	label_text(box.position+Vector2(10,box.size.y*.5+5),title,14,INK if active else CREAM)

func map_page()->void:
	var chart=g.Chart
	var coords:Dictionary=g.Guide.CHART
	var options:Array=g.Guide.choices(g)
	var selected:String=options[clampi(g.chart_index,0,options.size()-1)]
	var current:String=g.Mark.chart_node(g.room,g.hero)
	var focus:String=chart.physical_node(g,selected)
	var pinned:String=chart.physical_node(g,g.guide_target) if not g.guide_target.is_empty() else ""
	draw_rect(chart.SHEET.grow(2),Color("#9c9d83"))
	draw_texture_rect(chart.IMAGE,chart.SHEET,false)
	var road:=Color("#686953c9")
	for link in g.Guide.LINKS:
		if link[0] not in options or link[1] not in options:continue
		draw_line(coords[link[0]],coords[link[1]],road,1.45,true)
	var opened:=Color("#346d66")
	if g.board.locked(g.world):draw_line(coords.hinge,coords.market,opened,2.4,true)
	if g.world.get("quay_unlatched",false):draw_line(coords.quay,coords.alley,opened,2.4,true)
	if g.world.shortcut:draw_line(coords.tea,coords.alley,opened,2.4,true)
	if g.world.get("towpath",false):draw_polyline(PackedVector2Array([coords.hide,Vector2(589,352),coords.alley]),opened,2.4,true)
	var leg:Array=chart.first_road(g,selected)
	for i in range(1,leg.size()):
		if leg[i-1] not in options or leg[i] not in options:continue
		var a:Vector2=coords[leg[i-1]]
		var b:Vector2=coords[leg[i]]
		var along:=a.direction_to(b)
		var mid:=a.lerp(b,.56)
		draw_line(a,b,Color("#e7e5c9"),5,true)
		draw_line(a,b,Color("#17665b"),2.8,true)
		draw_colored_polygon(PackedVector2Array([mid+along*5,mid-along*4+along.orthogonal()*4,mid-along*4-along.orthogonal()*4]),Color("#17665b"))
	for id in coords:
		if id not in options:continue
		var at:Vector2=coords[id]
		draw_circle(at,5,Color("#374a42"),true,-1,true)
		draw_circle(at,2.5,Color("#efe6c9"),true,-1,true)
		var label:=str(g.Guide.PLACES[id][0])
		var width:=SANS.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var line:=at+Vector2(-width/2,20)
		var paper:=Rect2(line-Vector2(3,13),Vector2(width+6,17))
		draw_rect(paper,Color("#f7efd9ec") if id!=focus else Color("#304d46"))
		label_text(line,label,13,PEN if id!=focus else Color("#fff3d4"))
	var foot:Vector2=coords[current]
	draw_circle(foot,5.4,Color("#9e4d37"),true,-1,true)
	draw_circle(foot,2.1,Color("#fff3db"),true,-1,true)
	if not g.map_mark.is_empty():
		var mark_at:Vector2=coords[g.Mark.chart_node(g.map_mark.room,g.map_mark.p)]
		draw_line(mark_at+Vector2(-11,-5),mark_at+Vector2(-5,-11),PEN,2,true)
		draw_line(mark_at+Vector2(-11,-11),mark_at+Vector2(-5,-5),PEN,2,true)
	if pinned!="":chart_flag(coords[pinned]+Vector2(6,-3),Color("#765423"))
	var sel:Vector2=coords[focus]
	draw_arc(sel,9.2,0,TAU,28,Color("#173e39"),2.2,true)
	label_text(Vector2(70,432),"红心 · 脚下　 圆环 · 选中　 青线 · 先走这段　 小旗 · 路签",14,MINT)
	label_text(Vector2(646,137),chart.name_of(g,selected),23,GOLD,true)
	chart_preview(selected)
	var desc:String=g.Mark.detail(g) if selected==g.Mark.ID else ("收起路签，随处走走。" if selected=="" else str(g.Guide.PLACES[selected][3]))
	wrapped_text(Vector2(646,260),desc,219,15,CREAM,20)
	var step:String=chart.opening_step(g,selected,leg) if selected!="" else ""
	if step!="" and step!=desc:wrapped_text(Vector2(646,326),step,219,14,MINT,16)
	var confirm := "自由行走" if selected=="" else "设为路签"
	if selected == g.Mark.ID:
		confirm = "前往落脚处" if g.map_mark.get("from_map",false) else "回到记号"
	chart_button(chart.CONFIRM,"E　"+confirm,true)
	chart_button(chart.MARK_BUTTON,"F　把记号留在脚下")
	chart_button(chart.CLEAR_BUTTON,"X　擦去我的记号" if selected==g.Mark.ID else "自由探索")
	label_text(Vector2(70,473),"方向键或点图选地点　·　W / S 翻选",15,MINT)
func book()->void:
	panel(Rect2(48,32,864,476))
	journal_label(Vector2(79,80),"柳桥堡水街图" if g.journal_page==1 else "阿澄的手记",29,CREAM,true)
	if g.pair_index<0:journal_label(Vector2(657,76),"A / D　见闻  ·  水街图",16,MINT)
	draw_line(Vector2(78,98),Vector2(881,98),Color("#6f8273"),1)
	if g.journal_page==1:
		map_page();label_text(Vector2(740,470),"G / Esc 合上",15,MINT);return
	if g.pair_index>=0:facing_pages();return
	if not g.reading_hint:journal_label(Vector2(308,77),g.question(),15,MINT)
	if not g.reading_hint:note_list();return
	var key:String=g.Hints.topic(g)
	var level:int=g.hint_level if key==g.hint_topic else 1
	label_text(Vector2(80,140),g.Hints.hint(g,key,0),25,GOLD,true)
	wrapped_text(Vector2(80,185),g.Hints.hint(g,key,level),785,19,CREAM,28)
	var next_hint:String=["","H　再想一层","H　看具体按法",""][level]
	label_text(Vector2(80,245),next_hint,15,MINT)
	draw_line(Vector2(80,265),Vector2(880,265),Color("#546860"),1)
	var first:=mini(g.note_scroll,maxi(0,g.notes.size()-5))
	for i in mini(5,g.notes.size()):
		var y:=305+i*30
		var id:String=g.notes[g.notes.size()-1-first-i]
		rect(82,y-8,5,5,GOLD);label_text(Vector2(99,y),g.Notebook.text_for(g,id),16,CREAM)
	label_text(Vector2(80,470),"R 回到见闻",15,MINT)
	label_text(Vector2(745,470),"Tab / Esc 合上",15,MINT)
func loft_window()->void:
	var inside:=Rect2(97,82,766,303)
	var sample:=Rect2(119,144,626,248) if g.loft_look==0 else Rect2(26,579,626,248)
	var magnification:=inside.size/sample.size
	rect(0,0,960,540,Color("#1a2628ed"))
	draw_texture_rect_region(preload("res://assets/market.png"),inside,sample)
	if g.loft_look==0:
		draw_rack(Rect2(inside.position+(Vector2(304,215)-sample.position)*magnification,Vector2(85,61)*magnification),g.world.get("dyeturn",false),g.Dye.veil(g))
		if g.Dye.veil(g)=="table":gauze(Rect2(inside.position+(Vector2(286,365)-sample.position)*magnification,Vector2(32,17)*magnification))
		draw_person("xiaoman",inside.position+(Vector2(276,326)-sample.position)*magnification,0,0,2*magnification.y)
	else:
		var where:Vector2=inside.position+(g.Loft.BACK_STAIR-sample.position)*magnification
		for i in 5:rack_timber(where+Vector2(-16-i*1.5,-7+5*i)*magnification,where+Vector2(18-i*1.5,-7+5*i)*magnification,6*magnification.y)
	for x in [91,865]:
		rack_timber(Vector2(x,72),Vector2(x,394),12)
	for y in [77,390]:rack_timber(Vector2(83,y),Vector2(877,y),12)
	label_text(Vector2(95,54),"临街窗  ·  "+("坊前" if g.loft_look==0 else "南埠"),24,CREAM,true)
	wrapped_text(Vector2(95,432),g.Loft.window_caption(g),768,18,CREAM,25)
	label_text(Vector2(95,498),"A  看坊前布架       D  看南埠后梯",16,MINT)
	label_text(Vector2(766,498),"E  离窗",16,GOLD)

func swatch_detail()->void:
	panel(Rect2(99,50,762,438))
	label_text(Vector2(130,102),"样桌上的布角",27,CREAM,true)
	var sample:=Rect2(255,145,410,189)
	draw_rect(sample.grow(5),Color("#816c51"))
	fabric_face(sample,g.swatch_face)
	var has_veil:bool=g.Dye.veil(g)=="table"
	if has_veil:gauze(Rect2(685 if g.swatch_lift else 410,154,94,196))
	var words:="针脚都伏在靛蓝面里。" if g.swatch_face else "线头留在浅色这面，沿边有一道凸起的针脚。"
	label_text(Vector2(132,398),words,17,CREAM)
	label_text(Vector2(132,449),"E 翻面",16,GOLD)
	if has_veil:label_text(Vector2(326,449),"R 放回薄纱" if g.swatch_lift else "R 掀起薄纱",16,MINT)
	label_text(Vector2(710,449),"Esc 放下",15,MINT)

func cloth_detail()->void:
	panel(Rect2(54,34,852,473))
	label_text(Vector2(85,82),"染坊的双杆样布",27,CREAM,true)
	var front_rod:bool=g.cloth_station==1
	label_text(Vector2(663,79),"前杆　·　浅纱" if front_rod else "后杆　·　花布",18,GOLD,true)
	var cloth:=Rect2(153,151,436,200)
	rack_timber(Vector2(124,126),Vector2(124,371),10)
	rack_timber(Vector2(755,126),Vector2(755,371),10)
	draw_rack(cloth,g.world.get("dyeturn",false),g.Dye.veil(g))
	if g.skiff.post.stage(g)=="hung":draw_texture_rect(g.skiff.post.CLOTH,Rect2(605,143,119,131),false)
	var x:=cloth.position.x+cloth.size.x*.09
	if front_rod:x=cloth.position.x+cloth.size.x*(.52 if g.Dye.veil(g)=="middle" else 1.19)
	draw_colored_polygon(PackedVector2Array([Vector2(x,128),Vector2(x-5,119),Vector2(x+5,119)]),GOLD)
	var line:String=g.cloth_line
	if line=="":
		if front_rod:line="浅纱在样桌上，前杆空出来了。" if g.Dye.veil(g)=="table" else "小木夹夹着一层能透光的纱。"
		else:line="后杆上的蓝布垂到架子的下沿。"
	wrapped_text(Vector2(88,400),line,785,18,CREAM,25)
	label_text(Vector2(88,466),"A / D 换到另一根杆",15,MINT)
	label_text(Vector2(317,466),"E 移纱" if front_rod else "E 翻布",16,GOLD)
	label_text(Vector2(486,466),"R 察看夹子" if front_rod else "R 察看缝边",15,MINT)
	label_text(Vector2(741,466),"Esc 离开",15,MINT)

func fish_watermark(ink:Color)->void:
	draw_arc(Vector2(-6,2),35,.14,2.97,40,ink,2.2,true)
	draw_arc(Vector2(-6,13),35,3.27,6.12,40,ink,2.2,true)
	draw_arc(Vector2(-22,5),13,-1.2,1.2,19,ink,1.5,true)
	draw_polyline(PackedVector2Array([Vector2(-5,-20),Vector2(4,-34),Vector2(12,-20)]),ink,1.7,true)
	draw_polyline(PackedVector2Array([Vector2(24,6),Vector2(49,-10),Vector2(46,26),Vector2(24,8)]),ink,2,true)
	draw_circle(Vector2(-25,6),2.3,ink,true,-1,true)

const SHEET_KEEP:=Rect2(430,421,198,42)
const SHEET_EXIT:=Rect2(682,421,130,42)

func paper_detail()->void:
	panel(Rect2(99,49,762,436))
	label_text(Vector2(129,99),"纸帘里藏着什么？",26,GOLD,true)
	var bend:float=g.paper_tilt*.10
	draw_set_transform(Vector2(480,252),bend,Vector2(1.0-absi(g.paper_tilt)*.08,1))
	var edge:=PackedVector2Array([Vector2(-153,-106),Vector2(-99,-110),Vector2(-22,-106),Vector2(67,-110),Vector2(150,-105),Vector2(154,-39),Vector2(150,38),Vector2(153,103),Vector2(94,99),Vector2(45,106),Vector2(-18,102),Vector2(-81,107),Vector2(-152,101),Vector2(-149,34)])
	draw_colored_polygon(edge,Color("#e5ce99"))
	for i in 86:
		var row:float=-99+i*2.32
		draw_line(Vector2(-146,row),Vector2(148,row+sin(i*.6)*1.4),Color("#8d735215"),1,true)
	for i in 170:
		var x:=fposmod(i*73.17,286.0)-143
		var y:=fposmod(i*47.03,189.0)-94
		draw_line(Vector2(x,y),Vector2(x+2+i%8,y+sin(i*1.4)*2),Color("#96785233"),.8,true)
	var ink:=Color("#826640");ink.a=absi(g.paper_tilt)*.31
	draw_set_transform(Vector2(480,252),bend,Vector2(1.0-absi(g.paper_tilt)*.08,.61))
	fish_watermark(ink)
	draw_set_transform(Vector2.ZERO)
	var words:="从正面看，纸上只有细细的帘纹。"
	if absi(g.paper_tilt)==1:words="纸薄的地方先亮起来。好像还有一笔藏着。"
	elif absi(g.paper_tilt)==2:words="一尾鱼！它的尾巴，就在裁剩的纸角上。"
	label_text(Vector2(134,394),words,18,CREAM)
	var take:bool=g.notes.has("watermark") and not g.notes.has("paper_boat") and not g.world.get("kept_paper",false)
	label_text(Vector2(135,449),"点纸的两侧转动　／　A D",15,MINT)
	if take:
		draw_rect(SHEET_KEEP,Color("#3f544a"));center(SHEET_KEEP.get_center()+Vector2(0,5),"E　留下鱼纹纸角",16,CREAM)
	draw_rect(SHEET_EXIT,Color("#374b42"));center(SHEET_EXIT.get_center()+Vector2(0,5),"Esc　放下",15,CREAM)

func sightline()->void:
	var child:bool=g.look_view=="child_view"
	var seat:String=g.world.get("lamp_seat","bag")
	var made:bool=g.Mill.ready(g.world)
	var view_rect:=Rect2(0,0,960,440)
	if child:
		var region:=Rect2(0,104,1536,704) if made else Rect2(222,70,1110,509)
		draw_texture_rect_region(preload("res://assets/landing_view.png"),view_rect,region)
		draw_rect(view_rect,Color(.035,.07,.09,.18 if seat=="low" else .43))
		if seat=="low":
			var lamp_at:Vector2=(Vector2(1208,409)-region.position)*view_rect.size/region.size
			draw_line(lamp_at-Vector2(0,4),lamp_at+Vector2(0,6),Color("#b28b5a"),1.3,true)
			glow(lamp_at+Vector2(0,15),64)
			draw_texture_rect(LAMP,Rect2(lamp_at-Vector2(13,0),Vector2(26,33)),false)
			if made:
				var light:=Color("#eec782")
				for i in 13:
					light.a=.026
					draw_set_transform(Vector2(630,389),-.1,Vector2(1,.30))
					draw_circle(Vector2.ZERO,104-i*6,light,true,-1,true)
				draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(preload("res://assets/mill.png"),view_rect,Rect2(822,496,684,314))
		draw_rect(view_rect,Color(.035,.07,.09,.36))
		var light_pos:=Vector2(608,176) if seat=="low" else Vector2(579,61)
		timber(Vector2(604,232),Vector2(607,173),5);timber(Vector2(576,224),Vector2(578,61),5)
		if seat!="bag":
			glow(light_pos,54);draw_texture_rect(LAMP,Rect2(light_pos-Vector2(11,0),Vector2(22,30)),false)
		draw_texture_rect_region(preload("res://assets/newboat.png"),Rect2(-76,353,419,95),Rect2(0,270,1000,260))
	rect(0,435,960,105,Color("#142b2c"))
	rect(30,32,153,32,Color("#102829ed"))
	label_text(Vector2(41,55),"豆子眼里的台阶" if child else "从船头望向岸边",17,CREAM,true)
	var words:="坡脚暗着。我看不见那一级。" if child else "水面有反光，岸边还没有灯。"
	if not made:words="下面还缺一段。我和娘得从哪儿过去？" if child else "靠得进岸，台口还接不到船边。"
	elif seat=="low":words="最后一级也亮了。娘，我自己能走。" if child else "矮柱照着台边，船头就靠在那道亮处。"
	elif not child and seat=="high":words="高钩上那盏灯，坐在船里也望得见。豆子那头呢？"
	label_text(Vector2(35,482),words,22,CREAM,true)
	label_text(Vector2(809,513),"E / R　起身",15,MINT)

func supper_scene()->void:
	draw_texture_rect_region(preload("res://assets/meal.png"),Rect2(0,0,960,540),Rect2(0,55,1536,864))
	for i in 45:
		rect(i*9,0,9,540,Color(.035,.08,.08,.78*(1.0-smoothstep(150,403,i*9))))
	label_text(Vector2(41,116),"饭还热着",40,GOLD,true)
	label_text(Vector2(44,177),"爹翻过阿澄给他留的碗，轻轻搁在她手边。" if g.notes.has("rice_saved") else "爹把扣着的碗翻了过来。",18,CREAM)
	label_text(Vector2(44,214),"「回来了。添饭吧。」",22,CREAM,true)
	front_menu()
	label_text(Vector2(44,472),"W / S 选择　 E 确认",14,MINT)

func overlay()->void:
	match g.screen:
		"samples":g.Samples.draw(self,g)
		"keyboard":keyboard_page()
		"scene_glance":g.glance.draw(self,g)
		"bank_hook":g.bank_hook.draw(self,g)
		"lamp_fiber":g.lamp_fiber.draw(self,g)
		"repair_drawer","repair_fit","repair_paper":g.repair_drawer.draw(self,g)
		"hail_scarf":g.hailing_scarf.draw(self,g)
		"float_sketchbook":g.float_sketchbook.draw(self,g)
		"rail_sieve":g.rail_sieve.draw(self,g)
		"bridge_listen":g.bridge_listen.draw(self,g)
		"duck_duet":g.duck_duet.draw(self,g)
		"sill_net":g.sill_net.draw(self,g)
		"mill_rope_match":g.mill_rope.draw(self,g)
		"talk":dialog()
		"journal":book()
		"quay_detail":quay_page()
		"carp_steamer":g.steamer.draw(self)
		"stone_skip":g.skipping.draw(self,g)
		"door_wedge":g.door_wedge.draw(self,g)
		"duck_course":g.duck_course.draw(self,g)
		"bowl_setting":g.bowl_setting.draw(self,g)
		"tofu_fry":g.fry.draw(self,g)
		"tofu_scale":g.tofu.draw(self,g)
		"fog_ferry":g.fog_ferry.draw(self,g)
		"live_fish_pen":g.fish_pen.draw(self,g)
		"quay_fishing":g.fishing.draw(self)
		"cat_pounce":g.cat_pounce.draw(self,g)
		"sandal_mend":g.sandal.draw(self,g)
		"heel_walk":g.heel_walk.draw(self,g)
		"heel_trail":g.heel_trail.draw(self,g)
		"home_window":g.home_window.draw(self,g)
		"sill_sheet","sill_frame":g.window_study.draw(self,g)
		"net_mend":g.net_mend.draw(self,g)
		"reed_hide":g.reed_hide.draw(self,g)
		"paper_boat":g.paper_boat.draw(self,g)
		"paper_current":g.paper_current.draw(self,g)
		"west_catch":g.west_catch.draw(self,g)
		"bridge_trial":g.bridge_trial.draw(self,g)
		"lamp_bench":g.lamp_bench.draw(self,g)
		"lamp_marks":g.lamp_marks.draw(self,g)
		"river_skiff","skiff_pause":
			g.skiff.draw(self,g)
			if g.screen=="skiff_pause":
				rect(0,0,960,540,Color("#182e2bdc"));front_menu()
		"ferry_mooring":g.mooring.draw(self,g)
		"ferry_cargo":g.ferry_cargo.draw(self)
		"skiff_fieldbook":g.fieldbook.draw(self,g)
		"skiff_cast_off":g.cast_off.draw(self)
		"mill_gangway":g.gangway.draw(self)
		"family_letter":g.family_letter.draw(self)
		"rice_split":g.rice_split.draw(self,g)
		"hearth_cuff":g.hearth_cuff.draw(self,g)
		"bamboo_inlet":g.bamboo_inlet.draw(self,g)
		"market_lock":g.market_lock.draw(self)
		"ferry_helm":g.helm.draw(self,g)
		"ferry_seats":g.ferry_seats.draw(self,g)
		"net_haul":g.net_haul.draw(self,g)
		"landing_lamp":lamp_page()
		"lamp_fit":fit_page()
		"float_knot":g.ribbon.draw(self,g)
		"board_pin":hinge_pin_page()
		"rubbing":g.rubbing.Art.paint(self,g)
		"cat_stool":g.cat_stool.draw(self,g)
		"cat_greeting":g.cat_greeting.draw(self,g)
		"caltrop_yoke":g.chestnuts.draw(self,g)
		"travel_bundle":g.travel_bundle.draw(self,g)
		"family_map":g.family_map.draw(self,g)
		"wayside_look":g.wayslip.draw(self,g)
		"eaves_note":g.umbrella.page(self,g)
		"lattice_gate":g.lattice_gate.draw(self,g)
		"witness_chart":g.testimony.draw(self,g)
		"scoop_notice":g.lost_scoop.notice(self,g)
		"scoop_seam":g.lost_scoop.seam(self,g)
		"piling_lines":g.piling_lines.draw(self,g)
		"piling_rubbing":g.piling.draw(self,g)
		"eaves_garden":g.garden.draw(self,g)
		"balsam_pod":g.seeds.draw(self,g)
		"rice_wrap","rice_parcel":g.rice.draw(self,g)
		"shuttlecock":g.jianzi.draw(self,g)
		"tea_sight":g.tea_sight.draw(self,g)
		"window_knock":g.window_knock.draw(self,g)
		"paper_vat":g.vat.draw(self,g)
		"ticket_light":g.ticket_light.draw(self,g)
		"ferry_tickets":g.stub.draw(self,g)
		"balsam_sow":g.seeds.draw_sow(self,g)
		"shared_tea":g.shared_tea.draw(self,g)
		"tea_counter":g.tea_counter.draw(self,g)
		"ford":g.ford.hud(self)
		"ferry_knock":g.ferry_knock.draw(self,g)
		"tide_inquiry":g.tide_inquiry.draw(self,g)
		"tide_window":g.tide_window.draw(self,g)
		"compare_rubbings":g.rubbing.Art.compare(self,g)
		"sketch":sketch_page()
		"ending":supper_scene()
		"returned_bite":g.returned_bite.draw(self,g)
		"supper_serving":g.serving.draw(self,g)
		"shed_bench":shed_bench()
		"loft_window":loft_window()
		"swatch":swatch_detail()
		"cloth":cloth_detail()
		"paper":paper_detail()
		"sightline":sightline()
		"crossing","arriving":
			rect(0,446,960,94,Color("#172b2bec"))
			var caption:="阿渡伸过胳膊。陈和借着他的肩，把伤脚放平。"
			if g.crossing_time>2.5:caption="程素牵住豆子的手，一步一步走下亮着的矮坡。"
			if g.crossing_time>4.9:caption="沈娘轻轻一撑，船离了纸坊。"
			if g.screen=="arriving":caption="船头碰上了熟悉的石阶。沈娘搭稳跳板，一家一家接人上岸。"
			label_text(Vector2(43,488),caption,21,CREAM,true)
			label_text(Vector2(805,516),"E　踏上西渡" if g.screen=="arriving" else ("E　到船头接缆" if g.world.get("own_mooring",false) else "E　直接靠岸"),14,MINT)
		"bag":g.pocket.draw(self,g)
		"pause":pause_page()
		"interact","overwrite":
			if g.screen=="interact":
				var person:Dictionary=g.Conversation.partner(g)
				if not person.is_empty():g.Conversation.paint(self,g,person);return
			if inspecting_hand_lamp():
				lamp_in_hand();front_menu();label_text(Vector2(56,478),"点击或按 E 细看　 Esc 收起",16,MINT);return
			rect(0,0,960,540,Color(.025,.07,.075,.49))
			var h:=mini(9,g.menu_items().size())*40+120;var y:=int((540-h)/2)
			panel(Rect2(260,y,440,h))
			var caption:=""
			match g.screen:
				"overwrite":caption="重新开始会替换这份脚印"
				"interact":
					caption="木托旧灯" if g.source=="lamp_detail" else str(g.closest().get("label","察看"))
			label_text(Vector2(284,y+39),caption,24,GOLD,true)
			front_menu()
			if g.menu_items().size()>9:label_text(Vector2(630,y+37),"%d / %d"%[g.focus+1,g.menu_items().size()],14,MINT)
			var tip:="W / S 选择　 E 确认"
			if g.screen=="interact":tip+="　 Esc 收手"
			label_text(Vector2(284,y+h-20),tip,14,MINT)
func _draw()->void:
	if g==null:return
	if g.screen in ["title","overwrite"]:
		if g.warming_first_room:hud()
		title_page()
	elif g.screen=="walk" and g.punt.aboard(g):g.punt.hud(self,g)
	elif g.screen=="walk":
		if g.bowl_setting.dragging_bowl():
			g.bowl_setting.room_hint(self,g)
			return
		g.scene_walk.draw(self,g)
		if g.bank_hook.available(g):g.bank_hook.draw(self,g)
		g.bowl_setting.room_hint(self,g)
		hud()
		var kind:int=g.Sketch.pocket_kind(g)
		if kind>=0:pocket_sketch(kind)
		g.handoff.draw(self,g)
	if g.screen!="title":overlay()
	if g.fade>0 and g.screen=="walk":rect(0,0,960,540,Color(.03,.08,.08,g.fade*2))


