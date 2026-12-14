extends RefCounted

const WASH := preload("res://assets/bowl_wash.tres")

# The inventory close-up and the action beneath it are both live. Prefer the
# dialogue above a resident whenever the speaker is still standing nearby.
const Lantern := preload("res://hand_lantern.gd")
const Ink := preload("res://glance_ink.gd")
const Light := preload("res://room_light.gd")
const BOX := Rect2(26,350,908,178)
const LIGHT := Rect2(231,469,148,41)
const VISIT := Rect2(380,469,178,41)
const OFFER := Rect2(231,469,206,41)
const CLOSE := Rect2(676,469,116,41)
const NEXT := Rect2(806,469,126,41)

static func paper(g) -> bool:
	return g.screen=="talk" and g.source==g.stub.ID and g.speaker=="阿澄" and g.room=="home" \
		and g.after=="" and g.world.get("home_stub",false)

static func cord(g) -> bool:
	return g.screen=="talk" and g.speaker=="阿澄" and g.source in ["lamp","lamp_detail"] \
		and g.last_action=="fiber" and g.notes.has("fiber") and g.fit.carried(g.world)

static func can_ask(g) -> bool:
	return g.room=="street" and not g.notes.has("fiber_witness") and g.local_spots.has("boatwoman")

static func can_pass(g) -> bool:
	if not can_ask(g):return false
	return g.hero.distance_squared_to(g.local_spots.boatwoman.p)<g.REACH_SQUARED

static func follow(g,k: Key) -> bool:
	if k==KEY_U and g.lamp_fiber.question(g):
		g.lamp_fiber.ask(g)
		return true
	if k==KEY_O and Lantern.offer(g):
		Lantern.go(g)
		return true
	if cord(g):
		if k==KEY_L:
			g.lines.clear()
			g.Story.run(g,"dent")
			return true
		if k==KEY_O and can_ask(g) and not can_pass(g):
			g.lines.clear();g.after=""
			g.use_carried(Lantern.ITEM)
			g.alert("",0.)
			g.greeting.reply.choose(g,"strand")
			return true
		if k==KEY_R and can_pass(g):
			g.source="boatwoman"
			g.Story.run(g,"fiber:witness")
			return true
		return false
	if not paper(g): return false
	if k == KEY_L and g.local_spots.has("home_window"):
		g.lines.clear()
		g.screen = "walk"
		g.scene_walk.carry_to_window(g)
		return true
	if k == KEY_O and g.stub.corner.can_visit(g):
		g.lines.clear()
		g.screen = "walk"
		g.stub.corner.follow_to_ferry(g)
		return true
	return false

static func key_at(g, at: Vector2) -> Key:
	if g.source==g.fog_ferry.ID and g.speaker=="周伯": return KEY_E
	if CLOSE.has_point(at): return KEY_ESCAPE
	if g.lamp_fiber.ASK.has_point(at) and g.lamp_fiber.question(g):return KEY_U
	if Lantern.RETURN.has_point(at) and Lantern.offer(g):return KEY_O
	if cord(g):
		if LIGHT.has_point(at):return KEY_L
		if VISIT.has_point(at) and can_ask(g):return KEY_R if can_pass(g) else KEY_O
		return KEY_E
	if paper(g):
		if LIGHT.has_point(at): return KEY_L
		if VISIT.has_point(at): return KEY_O
	elif OFFER.has_point(at) and g.present_label(g.source)!="": return KEY_R
	return KEY_E

static func still_life(v, g) -> void:
	var p := Vector2(131,432)
	Light.wash(v,p,Vector2(119,105),0.,Color("#dea15b47"))
	if paper(g):
		v.draw_set_transform(p,-.135)
		g.pocket.symbol(v,g.stub.ITEM,Vector2.ZERO,Vector2(170,129))
		v.draw_set_transform(Vector2.ZERO)
	elif Lantern.found(g):
		g.lamp_marks.crescent.note(v,g,Rect2(43,397,177,70))
	elif cord(g):
		v.draw_texture_rect(g.lamp_fiber.POLISHED,Rect2(35,405,182,42),false)
	elif g.source=="home_umbrella":
		v.draw_set_transform(p,.69)
		v.draw_texture_rect(g.umbrella.FOLDED,Rect2(-12,-78,24,156),false)
		v.draw_set_transform(Vector2.ZERO)
	elif g.source=="rice_bench" and g.Map.Supper.where(g.world)=="bench":
		v.draw_texture_rect(g.bowl_setting.BOWL,Rect2(p-Vector2(57,57),Vector2(114,114)),false)
	elif g.source==g.tofu.HOME:
		if g.world.has("tofu_fried"):g.fry.draw_plate(v,Rect2(68,382,106,101),g.world.tofu_fried)
		elif g.world.has("tofu_frying"):g.fry.draw_saved_wok(v,Rect2(55,379,132,111),g.world.tofu_frying)
		else: v.draw_texture_rect(g.tofu.PARCEL,Rect2(55,379,132,111),false)
	else:
		v.illustration(g.source)

static func paint(v,g) -> void:
	var practice: bool = g.whistle.learning(g)
	var left := 321 if practice else 243
	var words: String = "" if g.lines.is_empty() else g.lines[0]
	var rows: PackedStringArray = v.Voice.spoken_rows(v, words, "", 913.-left, 20)
	var shift := maxf(0,rows.size()-2)*27
	v.draw_texture_rect(WASH,Rect2(0,249-shift,960,291+shift),false)
	if practice: g.whistle.lesson(v,g)
	else: still_life(v,g)
	var title := Vector2(left,386-shift)
	Light.wash(v,title+Vector2(22,-9),Vector2(109,44),0., Color("#0c1c1cab"))
	v.label_text(title,g.speaker,22,Ink.HONEY,true)
	var width: float = v.SERIF.get_string_size(g.speaker,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	var tip := title+Vector2(width+16,-7)
	Ink.drop(v,tip,Ink.HONEY,4.5)
	v.draw_line(tip+Vector2(6,0),tip+Vector2(76,0),Color("#e2bf8178"),1,true)
	var pos := Vector2(left,421-shift)
	for row in rows:
		v.label_text(pos,row,20,v.CREAM)
		pos.y += 28
	if g.fry.invited(g):
		Ink.action(v,g.fry.INVITE,"T","接着煎锅里的豆腐" if g.world.has("tofu_frying") else "解开荷叶，煎一盘豆腐",false,Ink.GREEN)
	elif g.lamp_fiber.question(g):
		Ink.action(v,g.lamp_fiber.ASK,"U","问问身边的娘",false,Ink.HONEY)
	elif Lantern.offer(g):
		Ink.action(v,Lantern.RETURN,"O","提灯回家给娘看",false,Ink.HONEY)
	elif cord(g):
		Ink.action(v,LIGHT,"L","翻看灯底",false,Ink.GREEN)
		if can_pass(g):Ink.action(v,VISIT,"R","递给沈娘摸",false,Ink.HONEY)
		elif can_ask(g):Ink.action(v,VISIT,"O","带去请沈娘辨认",false,Ink.HONEY)
	elif paper(g):
		if g.local_spots.has("home_window"): Ink.action(v,LIGHT,"L","去窗前照照",false,Ink.GREEN)
		if g.stub.corner.can_visit(g): Ink.action(v,VISIT,"O","带去找沈娘",false,Ink.HONEY)
	elif g.present_label(g.source)!="":
		Ink.action(v,OFFER,"R",g.present_label(g.source),false,Ink.GREEN)
	Ink.action(v,CLOSE,"Esc","收起",false,v.MINT)
	Ink.action(v,NEXT,"E","继续" if g.lines.size()>1 or g.after!="" else "走吧",false,Ink.HONEY)
