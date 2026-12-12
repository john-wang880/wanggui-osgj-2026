extends "res://waterside.gd"

const PAPER=Color("#eee3c9")
const PEN=Color("#1e394e")
const FADED=Color("#4c6370")
const RULE=Color("#adb4aa")
const SCENERY={
	"shed":preload("res://assets/net_shed.png"),
	"court":preload("res://assets/drying_court.webp"),
	"hinge":preload("res://assets/hinge_lane.webp"),
	"loft":preload("res://assets/dye_loft.png"),
	"quay":preload("res://assets/inner_quay.png"),"home":preload("res://assets/rooms.png"),"tea":preload("res://assets/rooms.png"),
	"west":STREET,"bridge":STREET,"alley":preload("res://assets/alley.png"),
	"market":preload("res://assets/market.png"),"gauge":preload("res://assets/market.png"),
	"marsh":preload("res://assets/marsh.png"),"hide":preload("res://assets/marsh.png"),
	"mill":preload("res://assets/mill.png")
}
const SCENE_CENTER={
	"shed":Vector2(770,522),
	"court":Vector2(758,469),
	"hinge":Vector2(780,515),
	"quay":Vector2(780,650),
	"loft":Vector2(746,231),
	"home":Vector2(450,458),"tea":Vector2(1170,448),"west":Vector2(435,650),"bridge":Vector2(753,487),
	"alley":Vector2(903,559),"market":Vector2(353,267),"gauge":Vector2(1044,568),
	"marsh":Vector2(690,193),"hide":Vector2(1355,389),"mill":Vector2(814,376)
}

# The same page can be read from the journal, a conversation or an observation.
# Shape candidate lines only when a page first needs a given width and font size.
var wrapped_rows:Dictionary={}

func page_rows(content:String,width:float,size:int)->PackedStringArray:
	var format_key:=Vector2(width,size)
	if not wrapped_rows.has(format_key):wrapped_rows[format_key]={}
	var pages:Dictionary=wrapped_rows[format_key]
	if pages.has(content):return pages[content]
	var rows:=PackedStringArray()
	var start:=0
	while start<content.length():
		var remaining:=content.substr(start)
		if SANS.get_string_size(remaining,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width:
			rows.append(remaining)
			break
		var lo:=1
		var hi:=remaining.length()
		while lo+1<hi:
			var mid:=(lo+hi)>>1
			if SANS.get_string_size(remaining.left(mid),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width:lo=mid
			else:hi=mid
		if lo>1 and (remaining[lo] in "，。、；：！？）》」』”％" or remaining[lo-1] in "《（「『“"):lo-=1
		rows.append(remaining.left(lo))
		start+=lo
	pages[content]=rows
	return rows

func wrapped_text(at:Vector2,content:String,width:float,size:int,col:Color,pitch:float)->float:
	for row in page_rows(content,width,size):
		label_text(at,row,size,col)
		at.y+=pitch
	return at.y

func note_scene(id:String,card:Rect2)->void:
	if id in ["door_left_ajar","door_came_home"]:
		draw_texture_rect(g.door_wedge.FLOOR,card,false);g.door_wedge.wood(self,card.get_center()-Vector2(31,5),1.4);return
	if id=="duck_gates":
		draw_texture_rect(g.duck_course.COVE,card,false);g.duck_course.duck(self,Rect2(card.get_center()-Vector2(49,29),Vector2(98,58)));return
	if id=="bowl_by_window":
		draw_texture_rect(g.bowl_setting.TABLE,card,false);draw_texture_rect(g.bowl_setting.BOWL,Rect2(card.get_center()-Vector2(44,44),Vector2(88,88)),false);return
	if id=="tofu_fried":
		draw_texture_rect(g.fry.STOVE,card,false)
		g.fry.draw_plate(self,Rect2(card.position+card.size*Vector2(.28,.04),card.size*Vector2(.44,.88)),g.world.get("tofu_fried",[]));return
	if id in ["tofu_weighed","tofu_home"]:
		draw_texture_rect(g.tofu.BOARD,card,false);draw_texture_rect(g.tofu.PARCEL,Rect2(card.position+card.size*Vector2(.22,.11),card.size*Vector2(.52,.72)),false)
		return
	if id in ["tofu_ferry_in","tofu_boat_witness"]:
		draw_texture_rect(g.fog_ferry.RIVER,card,false)
		draw_texture_rect(g.fog_ferry.SKIFF,Rect2(card.position+card.size*Vector2(.36,.11),card.size*Vector2(.20,.68)),false)
		return
	if id in ["west_pen_stock","west_pen_feed","west_pen_river"]:
		draw_texture_rect(g.fish_pen.WATER,card,false)
		draw_texture_rect(g.fish_pen.FISH,Rect2(card.position+card.size*Vector2(.20,.35),card.size*Vector2(.57,.22)),false)
		return
	if id in ["scoop_notice","scoop_find","scoop_home"]:
		draw_texture_rect(g.lost_scoop.STONE if id=="scoop_find" else g.piling.PAPER,card,false)
		if id=="scoop_notice":draw_texture_rect(g.lost_scoop.BOARD,Rect2(card.position+card.size*Vector2(.25,.01),card.size*Vector2(.5,.98)),false)
		else:draw_texture_rect(g.lost_scoop.SPOON,Rect2(card.position+card.size*Vector2(.07,.32),card.size*Vector2(.86,.43)),false)
		return
	if id in ["piling_lines_fit","piling_lines_owner"]:
		draw_texture_rect(g.piling.WOOD,card,false);g.piling_lines.pocket_symbol(self,card.position+card.size*Vector2(.28,.74),card.size*Vector2(.48,.48));return
	if id in ["cat_hopper_shelf","cat_hopper_mat"]:
		draw_texture_rect(g.cat_pounce.MAT if id=="cat_hopper_mat" else g.cat_greeting.SHED,card,false)
		var width:float=card.size.x*.65;var sz:Vector2=g.cat_pounce.LOW.get_size()*width/g.cat_pounce.LOW.get_width()
		draw_texture_rect(g.cat_pounce.LOW,Rect2(card.get_center()-sz*.5,sz),false);return
	if id in ["sandal_lesson","sandal_father"]:
		var art=g.sandal.BENCH;var half:float=art.get_height()*.5
		draw_texture_rect_region(art,card,Rect2(0,half if id=="sandal_father" else 0,art.get_width(),half))
		draw_texture_rect(g.sandal.SOLE,Rect2(card.get_center()-Vector2(18,43),Vector2(36,86)),false);return
	if id in ["heel_walk_west","heel_walk_bridge"]:
		var marks=g.heel_trail.PLATE
		draw_texture_rect_region(marks,card,Rect2(0,marks.get_height()*.5,marks.get_width(),marks.get_height()*.5));g.heel_trail.ink(self,card.get_center(),-.29,id=="heel_walk_west",Vector2(43,72));return
	if id in ["tea_window_float","tea_window_shaving"]:
		draw_texture_rect(g.tea_sight.RIVER,card,false);return
	if id in ["window_pact","window_answer","window_heard"]:
		draw_texture_rect(g.window_knock.DESK if id!="window_answer" else g.bridge_trial.BANK,card,false);return
	if id=="shuttle_duet":
		draw_texture_rect(g.jianzi.YARD,card,false)
		var h:=card.size.y*.71;var tex:Texture2D=g.jianzi.partner.KICK
		var size_:=Vector2(h*tex.get_width()/tex.get_height(),h)
		draw_texture_rect(tex,Rect2(card.position+card.size*Vector2(.65,.9)-size_*Vector2(.55,1),size_),false);return
	if id=="shuttle_ring":
		draw_texture_rect(g.jianzi.YARD,card,false);g.jianzi.plume(self,card.position+card.size*Vector2(.61,.77),.32,1.2);return
	if id in ["vat_made","vat_ferrier","vat_boat"]:
		draw_texture_rect(g.vat.TABLE,card,false);draw_texture_rect(g.vat.SCREEN,Rect2(card.position+card.size*Vector2(.17,.32),card.size*Vector2(.46,.47)),false);return
	if id in ["ticket_fibre","ticket_stock"]:
		draw_texture_rect(g.ticket_light.WINDOW,card,false)
		draw_texture_rect_region(g.stub.HOME,Rect2(card.position+card.size*Vector2(.16,.21),card.size*Vector2(.65,.61)),Rect2(0,0,346,255));return
	if id in ["rice_packed","rice_shared"]:
		draw_texture_rect(g.rice.TABLE,card,false);draw_texture_rect(g.rice.PACKET,Rect2(card.position+card.size*Vector2(.19,.26),card.size*Vector2(.62,.51)),false);return
	if id=="kite_span":
		draw_texture_rect(g.piling.PAPER,card,false);g.kite.body(self,card.get_center(),card.size.x*.76,-.09);return
	if id=="skipping_arch":
		draw_texture_rect(g.skipping.BANK,card,false);g.skipping.stone(self,0,card.position+card.size*Vector2(.25,.92),card.size.x*.15);return
	if id in ["fold_ferry_word","ferry_guest_stub","ferry_guest_pair","ferry_guest_names"]:
		draw_texture_rect(g.stub.DESK,card,false)
		var size_:=Vector2(card.size.x*.76,card.size.x*.76*g.stub.SPREAD.size.y/g.stub.SPREAD.size.x)
		var pos_:=card.get_center()-size_*.5
		if id in ["fold_ferry_word","ferry_guest_stub"]:pos_.x+=size_.x*.24
		draw_texture_rect(g.stub.HOME,Rect2(pos_,size_),false)
		if id not in ["fold_ferry_word","ferry_guest_stub"]:draw_texture_rect(g.stub.OTHERS[1],Rect2(pos_,size_),false)
		return
	if id=="balsam_seedcloth":
		draw_texture_rect(g.seeds.BRANCH,card,false);draw_texture_rect(g.seeds.CLOTH,Rect2(card.position+card.size*Vector2(.34,.54),card.size*Vector2(.55,.37)),false);return
	if id=="balsam_eaves":
		draw_texture_rect(g.garden.WALL,card,false)
		var height:=card.size.y*.81
		g.garden.plant(self,Rect2(card.get_center().x-height*.37,card.end.y-height,height*.74,height),1)
		return
	if id in ["piling_hemp","piling_twist"]:
		g.piling.impression(self,card,g.piling.masks(g))
		g.piling.thread.strand(self,card.position+card.size*Vector2(.19,.72),card.position+card.size*Vector2(.81,.69),card.size.x/245.,true)
		return
	if id in ["piling_print","piling_reader"]:
		g.piling.impression(self,card,g.piling.masks(g));return
	if id=="tide_letter":
		var letter:Dictionary=g.rubbing.tide_letter(g.world)
		if not letter.is_empty():
			var paper_size:Vector2=g.rubbing.Art.STONE_PAPER.size
			var scale_factor:=minf(card.size.x/(2*paper_size.x+20),
				card.size.y/(paper_size.y+2*g.rubbing.Art.ROW_STEP))
			draw_rect(card,Color("#324b44"))
			for i in 2:
				var slip:Dictionary=letter.cabinet if i==0 else letter.book
				var size_:=paper_size*scale_factor
				var pos:=card.position+Vector2(i*card.size.x/2+(card.size.x/2-size_.x)/2,slip.slot*g.rubbing.Art.ROW_STEP*scale_factor)
				g.rubbing.Art.impression(self,Rect2(pos,size_),slip.slot,slip.mask)
			return
	if id=="tide_print":
		var slip:Dictionary=g.rubbing.saved(g.world)
		if not slip.is_empty():
			g.rubbing.Art.impression(self,card,slip.slot,slip.mask)
			return
		draw_rect(card,Color("#d9ceb1"))
		draw_rect(card.grow(-4),PEN,false,1)
		journal_label(card.position+Vector2(18,46),"拓片留在茶柜边",16,PEN,true)
		return
	var info:Array=g.Notebook.entry(g,id)
	var hub:String=info[2]
	var where:Vector2=SCENE_CENTER[hub]
	var texture:Texture2D=SCENERY[hub]
	var span:=410.0
	if id in ["rice_saved","night","departure"]:where=Vector2(551,441);span=175
	elif id in ["supper","first_bites","returned_bite"]:texture=preload("res://assets/meal.png");where=Vector2(881,589)
	elif id=="plank":where=Vector2(935,559);span=120
	elif id=="sieve_mark" or (id=="water" and g.world.get("float_proof_site","")=="rail"):where=g.rail_sieve.PROP.get_center();span=105
	elif id=="float_west" or (id=="water" and hub=="west"):where=g.Channel.WEST;span=125
	elif id in ["mouth","water","float_mouth"]:where=Vector2(953,658);span=140
	elif id=="wrongwater" and info[3]=="ditch":where=Vector2(1005,785);span=150
	elif id in ["wrongwater","float_out"]:where=g.Channel.SOUTH;span=140
	elif id in ["watermark","paper_boat"]:where=Vector2(627,283)
	elif id in ["cat_home","cat_bell"]:where=Vector2(170,428)
	var sample:=Vector2(span,span*card.size.y/card.size.x)
	var origin:Vector2=(where-sample*.5).clamp(Vector2.ZERO,texture.get_size()-sample)
	draw_rect(card.grow(2),PEN)
	draw_texture_rect_region(texture,card,Rect2(origin,sample))
	var scale_xy:=card.size/sample
	draw_set_transform(card.position-origin*scale_xy,0,scale_xy)
	if id in ["rice_saved","night","departure"]:
		var left_for_father:bool=id=="rice_saved" or (id=="departure" and g.notes.has("rice_saved"))
		preload("res://kitchen_piece.gd").paint_table(self,g.Map.Supper.TABLE,"table" if left_for_father else "bench",Rect2(origin,sample))
	if id in ["hinge_pin","hinge_cross"]:
		timber(Vector2(675,509),Vector2(882,509),30);draw_line(Vector2(676,525),Vector2(882,525),Color("#574934"),2,true)
	if id=="plank":plank_at(Vector2(941,574),.8)
	if id=="sieve_mark" or (id=="water" and g.world.get("float_proof_site","")=="rail"):
		draw_texture_rect(g.rail_sieve.BASKET,g.rail_sieve.PROP,false);channel_piece(g.rail_sieve.PROP.get_center(),29,g.world.get("sieve_first_knot",0))
	elif id=="float_west" or (id=="water" and hub=="west"):
		timber(Vector2(535,682),Vector2(565,672),3);channel_piece(g.Channel.WEST,34,g.world.get("float_west_mark",0))
	elif id=="float_mouth" or id=="water":channel_piece(Vector2(950,662),34,g.world.get("float_mouth_mark",0))
	elif id=="wrongwater":channel_piece(where,32,g.world.get("float_gutter_mark",-1))
	elif id=="float_out":channel_piece(g.Channel.OUT_POINTS[-1],32,g.world.get("float_out_mark",0))
	draw_set_transform(Vector2.ZERO)

func note_list()->void:
	var id:String=g.current_note()
	if id=="":return
	var info:Array=g.Notebook.entry(g,id)
	var count:int=g.notes.size()
	var first:int=g.Notebook.first_row(g)
	journal_label(Vector2(80,131),"见闻",18,MINT,true)
	journal_label(Vector2(228,130),"%d / %d"%[g.note_scroll+1,count],14,MINT)
	for i in range(first,mini(first+7,count)):
		var key:String=g.notes[count-1-i]
		var row_y:=146+(i-first)*38
		var title:String=g.Notebook.ENTRIES.get(key,[key])[0]
		if i==g.note_scroll:
			rect(77,row_y,220,34,Color("#385650"));rect(77,row_y,3,34,GOLD)
		journal_label(Vector2(90,row_y+23),title,16,CREAM if i==g.note_scroll else MINT)
		if key==g.folded_note:
			draw_colored_polygon(PackedVector2Array([Vector2(280,row_y+3),Vector2(293,row_y+3),Vector2(293,row_y+16)]),GOLD)
	if g.folded_note!="":
		journal_label(g.Notebook.BACK_TO_FOLD.position+Vector2(9,21),"J  翻到折角",15,GOLD)
	var card:=Rect2(314,115,565,313)
	draw_rect(card,PAPER)
	journal_label(Vector2(340,153),g.Notebook.source_for(g,id),16,FADED)
	journal_label(Vector2(340,197),str(info[0]),28,PEN,true)
	if g.Notebook.ENTRIES.has(id):
		note_scene(id,Rect2(662,130,197,78))
	draw_line(Vector2(340,224),Vector2(854,224),RULE,1)
	journal_body(Vector2(341,265),g.Notebook.text_for(g,id),510,20,PEN,33)
	if info[4]!="":journal_label(Vector2(340,399),"重访处  ·  "+str(info[4]),16,FADED)
	if g.piling.entry(g):g.testimony.button(self,g.testimony.BOOK,"B  展开缆痕拓片")
	elif g.testimony.entry(g):g.testimony.button(self,g.testimony.BOOK,"B  摊开见闻图")
	var recipient:String=g.Conversation.fold_recipient(id)
	if recipient!="":journal_label(Vector2(341,365),("这页折好了，带去问" if id==g.folded_note else "折起这页，可以问")+recipient,15,Color("#79523f"))
	var button:Rect2=g.Notebook.FOLD_BUTTON
	draw_rect(button,Color("#d4c8ae"))
	journal_label(button.position+Vector2(13,25),"F  展平这一页" if id==g.folded_note else ("F  把折角移来" if g.folded_note!="" else "F  折起这一页"),16,PEN)
	journal_label(Vector2(79,469),"W / S 翻页",15,MINT)
	if info[4]!="":journal_label(Vector2(234,469),"E 标记重访处",15,GOLD)
	if g.float_sketchbook.journal(g):journal_label(g.fieldbook.ALBUM_BUTTON.position+Vector2(4,25),"V 摊开行水画",15,GOLD)
	elif g.family_letter.journal_entry(g):journal_label(g.fieldbook.ALBUM_BUTTON.position+Vector2(4,25),"V 展开平安家书",15,GOLD)
	elif g.fieldbook.journal_entry(g):journal_label(g.fieldbook.ALBUM_BUTTON.position+Vector2(4,25),"V 翻看白鹭小像",15,GOLD)
	elif not g.Notebook.related(g.notes,id).is_empty():journal_label(Vector2(405,469),"R 对照两页",15,GOLD)
	journal_label(Vector2(603,469),"H 想一想",15,MINT)
	journal_label(Vector2(749,469),"Tab / Esc 合上",15,MINT)

# Use the two-times glyphs prepared at import. Keeping this atlas independent
# of the window scale prevents rasterizing another copy when the journal opens.
func journal_label(at:Vector2,words:String,size:int,col:Color,serif:=false)->void:
	# At larger than 1080p let Godot rasterize for the actual output.
	if get_viewport().get_stretch_transform().get_scale().x>2.0:
		label_text(at,words,size,col,serif)
		return
	var font:Font=SERIF if serif else SANS
	draw_set_transform(Vector2.ZERO,0,Vector2(.5,.5))
	font.draw_string(get_canvas_item(),at*2,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size*2,col,TextServer.JUSTIFICATION_WORD_BOUND|TextServer.JUSTIFICATION_KASHIDA,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,1.0)
	draw_set_transform(Vector2.ZERO)

func journal_body(at:Vector2,words:String,width:float,size:int,col:Color,pitch:float)->void:
	for row in page_rows(words,width*2,size*2):
		journal_label(at,row,size,col)
		at.y+=pitch

func facing_pages()->void:
	var pairs:Array=g.Notebook.related(g.notes,g.current_note())
	if pairs.is_empty():return
	var pair:Array=pairs[g.pair_index]
	for i in 2:
		var x:=80+i*408
		var key:String=pair[i]
		var info:Array=g.Notebook.entry(g,key)
		draw_rect(Rect2(x,119,393,209),PAPER)
		journal_label(Vector2(x+18,149),g.Notebook.source_for(g,key),15,FADED)
		journal_label(Vector2(x+18,184),str(info[0]),23,PEN,true)
		draw_line(Vector2(x+18,200),Vector2(x+373,200),RULE,1)
		journal_body(Vector2(x+19,229),g.Notebook.text_for(g,key),354,17,PEN,26)
	journal_label(Vector2(82,366),"放在一处看",19,GOLD,true)
	journal_body(Vector2(82,399),pair[2],790,18,CREAM,26)
	if pairs.size()>1:journal_label(Vector2(82,470),"W / S 换一组   %d / %d"%[g.pair_index+1,pairs.size()],15,MINT)
	journal_label(Vector2(625,470),"R / Esc 回到这一页　 Tab 合上",15,MINT)
