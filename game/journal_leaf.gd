extends RefCounted

const HintWalk := preload("res://hint_walk.gd")
const HintInk := preload("res://hint_ink.gd")
const Fold := preload("res://fold_walk.gd")
const PEN := Color("#293a35")
const RUST := Color("#953d28")
const SEPIA := Color("#66513a")
const RULE := Color("#936e4678")
const MOSS := Color("#2e5247")
const PAPER := Color("#fff1c8")
const ATLAS := Rect2(705,51,130,40)
const PICTURE := Rect2(636,123,192,76)
const CORNER := Rect2(819,33,42,33)
const CLOSE := Rect2(703,442,135,38)
const HINT := Rect2(570,442,117,38)
const REVISIT := Rect2(332,375,185,38)
const PREV := Rect2(77,444,95,36)
const NEXT := Rect2(182,444,115,36)
const RETURN := Rect2(394,442,159,38)
var hover := Rect2()
var cup:=preload("res://cup_fit.gd").new()
var music:=preload("res://journal_song.gd").new()
var wind:=preload("res://leaf_wind.gd").new()
var link:=preload("res://quay_thread.gd").new()
var echo:=preload("res://journal_echo.gd").new()

func action(box: Rect2, code: Key, label: String) -> Dictionary:
	return {"box":box, "key":code, "label":label}

# The same visible verbs drive keyboard bindings and pointer hit boxes.
func actions(g) -> Array:
	var out := [action(CLOSE,KEY_TAB,"Tab   合上")]
	var id: String = g.current_note()
	if g.pair_index >= 0:
		out.append(action(RETURN,KEY_R,"R   回到见闻"))
		if link.can_visit(g):out.append(action(link.VISIT,KEY_T,"T   带上这页去问沈娘"))
		if cup.available(g):out.append(action(Rect2(102,439,192,42),KEY_V,"V   看青瓷盏" if g.notes.has(cup.NOTE) else "V   拼一拼青盏"))
		if g.Notebook.related(g.notes,id).size()>1:
			out.append(action(PREV,KEY_W,"W   上一组"))
			out.append(action(NEXT,KEY_S,"S   下一组"))
		return out
	out.append(action(ATLAS,KEY_D,"A / D   水街图"))
	if g.reading_hint:
		var who:=HintWalk.offer(g)
		if who!="":out.append(action(HintWalk.ASK,KEY_O,"O   走到"+g.Conversation.NAMES[who]+"身边"))
		out.append(action(RETURN,KEY_R,"R   回到见闻"))
		if g.hint_level<3:
			out.append(action(HINT,KEY_H,"H   再想想" if g.hint_level<=1 else "H   看做法"))
		return out
	if g.note_scroll>0: out.append(action(PREV,KEY_W,"W   上页"))
	if g.note_scroll+1<g.notes.size(): out.append(action(NEXT,KEY_S,"S   下页"))
	out.append(action(HINT,KEY_H,"H   想一想"))
	if id.is_empty(): return out
	if music.entry(g):out.append(action(music.HEAR,KEY_L,"L   停下" if music.age>=0. else "L   再听脚步"))
	if music.linked(g):out.append(action(music.STRIP,KEY_L,"L   听石缝里的曲子"))
	if music.can_return(g):out.append(action(music.BACK,KEY_B,"B   翻回原页"))
	if wind.entry(g):out.append(action(wind.HEAR,KEY_L,"L   听柳桥的风" if wind.age<0. else "L   停下"))
	if echo.entry(g):out.append(action(echo.HEAR,KEY_L,"L   再听两声"))
	var folded: bool = g.folded_note==id
	if can_ask(g,id):
		var name_: String = g.Conversation.fold_recipient(id)
		out.append(action(Fold.ASK,KEY_T,("T   带着折页去问" if folded else "T   折好这页，去问")+name_))
	if not g.folded_note.is_empty(): out.append(action(g.Notebook.BACK_TO_FOLD,KEY_J,"J   翻到折角"))
	out.append(action(g.Notebook.FOLD_BUTTON,KEY_F,"F   展平这一页" if folded else ("F   移来折角" if g.folded_note!="" else "F   折起这一页")))
	var info: Array = g.Notebook.entry(g,id)
	if info[4]!="": out.append(action(REVISIT,KEY_E,"E   标记"+str(info[4])))
	if g.piling.entry(g): out.append(action(g.testimony.BOOK,KEY_B,"B   展开拓片"))
	elif g.testimony.entry(g): out.append(action(g.testimony.BOOK,KEY_B,"B   摊开见闻图"))
	var album: Rect2 = g.fieldbook.ALBUM_BUTTON
	if id in [cup.NOTE,g.cup_mend.NOTE]:out.append(action(album,KEY_V,"V   看青瓷盏"))
	elif g.petal_press.entry(g):out.append(action(album,KEY_V,"V   看花瓣鱼" if g.world.get("petal_ink",false) else "V   摆一尾鱼"))
	elif g.float_sketchbook.journal(g):out.append(action(album,KEY_V,"V   摊开行水画"))
	elif g.family_letter.journal_entry(g):out.append(action(album,KEY_V,"V   平安家书"))
	elif g.fishing.print_page.journal_entry(g):out.append(action(album,KEY_V,"V   翻看鱼拓"))
	elif g.fieldbook.journal_entry(g):out.append(action(album,KEY_V,"V   白鹭小像"))
	elif not g.Notebook.related(g.notes,id).is_empty():out.append(action(album,KEY_R,"R   对照两页"))
	return out

func row(g, index: int) -> Rect2:
	var rect: Rect2 = g.Notebook.NOTE_ROWS
	rect.size.y = 38
	rect.position.y += (index-g.Notebook.first_row(g))*38.
	return rect

func pointer(g, e: InputEventMouse, at: Vector2) -> bool:
	if link.drag>=0 and e is InputEventMouseMotion:return link.move(e,at)
	if g.pair_index>=0 and link.pointer(g,e,at):return true
	if e is InputEventMouseButton and not e.pressed: return false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		hover = Rect2()
		g.journal_key(KEY_R if g.pair_index>=0 or g.reading_hint else KEY_TAB)
		return true
	if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		hover = Rect2()
		if not g.reading_hint: g.journal_key(KEY_W if e.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_S)
		return true
	var box := Rect2()
	var code := KEY_NONE
	for button in actions(g):
		if button.box.has_point(at):
			box = button.box
			code = button.key
			break
	if link.KNOT.has_point(at) and link.can_visit(g):
		box=link.VISIT
		code=KEY_T
	if g.reading_hint and g.hint_level<3 and HintInk.picture(g.hint_topic,g.hint_level).has_point(at):
		box=HintInk.ROW
		code=KEY_H
	if music.entry(g):
		for i in 5:
			if music.box(i).has_point(at):
				box=music.box(i)
				code=music.KEYS[i]
				break
	if link.SKETCHES.has_point(at) and link.facing(g):
		code=KEY_R
		box=link.SKETCHES
	if PICTURE.has_point(at) and wind.entry(g):
		code=KEY_L
		box=PICTURE
	if echo.LINE.has_point(at) and echo.entry(g):
		code=KEY_L
		box=echo.HEAR
	if not g.reading_hint and g.pair_index<0 and CORNER.has_point(at):
		code=KEY_F
		box=CORNER
	if not g.reading_hint and g.pair_index<0 and g.wayslip.carp.found(g) and g.wayslip.carp.MARK.has_point(at):
		code=KEY_F if g.folded_note=="" else KEY_J
		box=g.wayslip.carp.MARK
	if g.pair_index<0 and not g.reading_hint and PICTURE.has_point(at) and g.fishing.print_page.journal_entry(g):
		box=PICTURE
		code=KEY_V
	var index := -1
	if code==KEY_NONE and g.pair_index<0 and g.Notebook.NOTE_ROWS.has_point(at):
		index=g.Notebook.first_row(g)+floori((at.y-g.Notebook.NOTE_ROWS.position.y)/38.)
		if index<g.notes.size():box=row(g,index)
		else:index=-1
	if e is InputEventMouseMotion:
		if hover==box: return false
		hover=box
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		hover=Rect2()
		if code!=KEY_NONE: g.journal_key(code)
		elif index>=0:
			wind.stop(g)
			echo.stop(g)
			music.stop(g)
			music.source=""
			g.reading_hint=false
			g.note_scroll=index
		return true
	return false

# Open the same field book on two leaves. The binding shifts to the centre
# when both sides contain testimony instead of an index.
func desk(v,g,spine: float) -> void:
	var desk_tex: Texture2D = g.fieldbook.DESK
	var strip := Rect2(125,0,1074,675)
	v.draw_texture_rect_region(desk_tex,Rect2(spine,0,960-spine,540),strip)
	v.draw_set_transform(Vector2(spine,0),0,Vector2(-1,1))
	strip.size.x=919.
	v.draw_texture_rect_region(desk_tex,Rect2(0,0,spine,540),strip,Color("#e8e6d6") if spine<400 else Color("#faf6ed"))
	v.draw_set_transform(Vector2.ZERO)
	v.draw_line(Vector2(spine,42),Vector2(spine,489),Color("#56251575"),2,true)
	for i in 5:
		var at := Vector2(spine,96+83*i)
		for d in [-6.,6.]: v.draw_circle(at+Vector2(d,0),2.1,Color("#594029"),true,-1,true)
		v.draw_line(at-Vector2(6,0),at+Vector2(6,0),Color("#e9c093"),2,true)

func rule(v, x: float, y: float, width: float) -> void:
	v.draw_line(Vector2(x,y),Vector2(x+width,y),RULE,1,true)

func label(v, at: Vector2, words: String, size: int, width: float, color: Color, serif:=false) -> void:
	var font: Font = v.SERIF if serif else v.SANS
	while size>12 and font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size*2).x>width*2: size-=1
	v.journal_label(at,words,size,color,serif)

func index_page(v,g) -> void:
	v.journal_label(Vector2(83,88),"阿澄的手记",27,PEN,true)
	var seal := Rect2(231,66,25,25)
	v.draw_texture_rect(g.piling.PAPER,seal,false,Color("#a83d28"))
	v.journal_label(seal.position+Vector2(4,18),"澄",17,Color("#f5d6a0"),true)
	v.journal_label(Vector2(83,130),"见 闻",16,RUST,true)
	v.journal_label(Vector2(203,130),"%d / %d"%[g.note_scroll+1,g.notes.size()],14,SEPIA)
	rule(v,79,140,206)
	if g.notes.size()<=4:
		var bird: Texture2D = g.fieldbook.DRAWINGS[2]
		var height := minf(117.,230.-g.notes.size()*38)
		var size := bird.get_size()*height/bird.get_height()
		var foot := Vector2(169,403)
		v.draw_texture_rect(bird,Rect2(foot-Vector2(size.x*.5,height),size),false,Color("#4d3f2bbb"))
	var first: int = g.Notebook.first_row(g)
	for i in range(first,mini(first+7,g.notes.size())):
		var key: String = g.notes[g.notes.size()-1-i]
		var title: String = g.Notebook.ENTRIES.get(key,[key])[0]
		var rect := row(g,i)
		var chosen: bool = i==g.note_scroll and not g.reading_hint
		if chosen or hover==rect:
			v.draw_texture_rect(g.piling.PAPER,rect.grow(-1),false,MOSS if chosen else Color("#ba8e5a73"))
		else: rule(v,rect.position.x+7,rect.end.y,194)
		var color := PAPER if chosen else PEN
		var at := rect.position+Vector2(15,24)
		label(v,at,title,16,177,color,true)
		if key==g.folded_note:
			var p:=rect.position+Vector2(194,2)
			v.draw_colored_polygon(PackedVector2Array([p,p+Vector2(12,0),p+Vector2(12,26),p+Vector2(6,21),p+Vector2(0,26)]),Color("#ac442d"))
			v.draw_line(p+Vector2(3,2),p+Vector2(3,20),Color("#f2c180"),1,true)

func corner(v, folded: bool) -> void:
	var tip := Vector2(858,35)
	var size := 31. if folded or hover==CORNER else 14.
	var a := tip+Vector2(-size,0)
	var b := tip+Vector2(0,size)
	if folded: v.draw_colored_polygon(PackedVector2Array([a,tip,b]),Color("#9a3829"))
	var fold := a+Vector2(0,size)
	v.draw_colored_polygon(PackedVector2Array([a,b,fold+Vector2(-3,4)]),Color("#5c38184d"))
	v.draw_colored_polygon(PackedVector2Array([a,b,fold]),Color("#fbebc2"))
	v.draw_line(a,b,Color("#b59162"),1,true)

func can_ask(g,id: String) -> bool:
	return g.came_from=="walk" and not Fold.destination(g,id).is_empty()

func record(v,g) -> void:
	var id: String = g.current_note()
	if id.is_empty():return
	var info: Array = g.Notebook.entry(g,id)
	corner(v,g.folded_note==id)
	label(v,Vector2(344,78),g.question(),16,347,SEPIA,true)
	rule(v,344,100,486)
	v.journal_label(Vector2(344,140),g.Notebook.source_for(g,id),15,RUST)
	label(v,Vector2(343,187),str(info[0]),28,278,PEN,true)
	if link.facing(g):
		link.sketches(v,g,hover==link.SKETCHES or hover==g.fieldbook.ALBUM_BUTTON)
	elif g.Notebook.ENTRIES.has(id):
		var card:=PICTURE
		v.draw_rect(card.grow(5),RUST if hover==card else Color("#73553850"))
		v.draw_rect(card.grow(3),Color("#fff4db"))
		v.note_scene(id,card)
		for p in [card.position,card.end]:
			v.draw_line(p+Vector2(-10,11),p+Vector2(10,-11),Color("#be8e54af"),5,true)
	var words: String = g.Notebook.text_for(g,id)
	var n := 20
	while n>15 and v.page_rows(words,964,n*2).size()>4: n-=1
	v.journal_body(Vector2(344,241),words,482,n,PEN,27)
	if echo.entry(g):echo.draw(v)
	if music.entry(g):music.draw(v,g,hover)
	var person: String = g.Conversation.fold_recipient(id)
	if not person.is_empty() and not can_ask(g,id) and not Fold.answered(g,id):
		var prompt := "折角留好了，带去问" if id==g.folded_note else "折起这一页，可以问"
		v.journal_label(Vector2(344,363),prompt+person,15,RUST,true)
	rule(v,344,425,486)

func hint(v,g) -> void:
	var topic: String = g.Hints.topic(g)
	var level: int = g.hint_level if topic==g.hint_topic else 1
	v.journal_label(Vector2(344,78),"想一想",21,RUST,true)
	rule(v,344,100,486)
	label(v,Vector2(344,153),g.Hints.hint(g,topic,0),25,488,PEN,true)
	v.journal_body(Vector2(344,207),g.Hints.hint(g,topic,level),483,20,PEN,31)
	HintInk.draw(v,g,topic,level,hover)
	for i in 3:
		var p := Vector2(351+i*21,396)
		v.draw_circle(p,4.5,RUST,i<level,-1. if i<level else 1.4,true)
	rule(v,344,425,486)

func compare(v,g) -> void:
	var pairs: Array = g.Notebook.related(g.notes,g.current_note())
	if pairs.is_empty():return
	var pair: Array = pairs[g.pair_index]
	var linking:=link.available(g)
	for i in 2:
		var x := 95.+416*i
		var key: String = pair[i]
		var info: Array = g.Notebook.entry(g,key)
		if linking:
			Fold.portrait(v,g,"mother" if i==0 else "boatwoman",Vector2(x+20,82))
		v.journal_label(Vector2(x+46 if linking else x,90),g.Notebook.source_for(g,key),15,RUST)
		label(v,Vector2(x,134),str(info[0]),25,338,PEN,true)
		rule(v,x,154,338)
		v.journal_body(Vector2(x,188),g.Notebook.text_for(g,key),338,17,PEN,26)
	if cup.available(g):
		cup.shard(v,0,Vector2(278,261),-.10,.84)
		cup.shard(v,1,Vector2(686,296),.10,.93)
	if linking:link.paint(v,g)
	if echo.comparison(g):echo.spread(v,g)
	var slip := Rect2(88,311,784,111)
	v.draw_texture_rect(g.piling.PAPER,Rect2(slip.position+Vector2(2,5),slip.size),false,Color("#32271860"))
	v.draw_texture_rect(g.piling.PAPER,slip,false,MOSS)
	if linking:
		link.caption(v,g)
		return
	v.journal_label(Vector2(115,345),"放在一处看　　%d / %d"%[g.pair_index+1,pairs.size()],17,Color("#ffdc95"),true)
	v.journal_body(Vector2(115,376),pair[2],730,17,PAPER,24)

func draw(v,g) -> void:
	if g.fishing.print_page.active:
		g.fishing.print_page.draw(v,g.fishing)
		return
	if cup.opened:
		cup.draw(v,g)
		return
	var pair: bool = g.pair_index>=0
	desk(v,g,480. if pair else 308.)
	if pair: compare(v,g)
	else:
		index_page(v,g)
		if g.reading_hint: hint(v,g)
		else:
			record(v,g)
			if g.wayslip.carp.found(g):g.wayslip.carp.Paint.bookmark(v,g,hover==g.wayslip.carp.MARK)
	for item in actions(g):
		var box: Rect2 = item.box
		var hot: bool = box==hover or (hover==link.SKETCHES and item.key==KEY_R and link.facing(g)) or (hover==CORNER and item.key==KEY_F) or (hover==HintInk.ROW and item.key==KEY_H)
		var color := RUST if item.key in [KEY_J,KEY_F,KEY_B] else MOSS
		if box==link.VISIT:color=RUST
		if hot:
			v.draw_texture_rect(g.piling.PAPER,box,false,color)
			color = PAPER
		if box==music.STRIP:music.draw_strip(v,g,hot)
		if item.key in [KEY_T,KEY_O]:
			var note:String=link.NOTE if box==link.VISIT else g.current_note()
			var who: String=HintWalk.offer(g) if item.key==KEY_O else g.Conversation.FOLDS[note][0]
			Fold.portrait(v,g,who,box.position+Vector2(25,20))
			label(v,box.position+Vector2(52,26),item.label,17,box.size.x-55,PAPER if hot or box==link.VISIT else RUST,true)
		else:
			label(v,box.position+Vector2(10,23),item.label,16,box.size.x-17,color,true)
