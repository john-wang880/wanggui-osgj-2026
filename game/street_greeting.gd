extends RefCounted

var reply:=preload("res://passing_reply.gd").new()
var by_hand:=false
var speaker:=""
var words:=""
var left:=0.0
var next_check:=0.0
var heard:Dictionary={}

func can_follow_leaf(g)->bool:
	if g.room!="street" or g.world.lamp or not g.local_spots.has("lamp") or not g.local_spots.has("boatwoman"):return false
	for flag in ["landing_partner","landing_in_net","met_father","crew","rescued","father_home","home_stub"]:
		if g.world.get(flag,false):return false
	return true

func after_gift(g)->void:
	if not can_follow_leaf(g):return
	clear()
	g.chosen_spot="boatwoman"
	speaker="boatwoman";words=reply.LEAF_LINE;left=6.
	heard[words]=true
	g.renderer.queue_redraw()

func recall(g)->void:
	if speaker!="" or g.screen!="walk" or g.minimap.expanded:return
	if g.mother_walk.can_choose(g):
		hand_words(g,reply.watch_line(g))
		return
	if reply.at_dyer(g):
		hand_words(g,reply.VINE_LINE)
		return
	if reply.can_lead(g) and g.chosen_spot in ["","mother"]:
		hand_words(g,reply.BANK_LINE)
		return
	if g.mother_walk.hand.Boards.together(g) and g.chosen_spot in ["","mother"] and g.scene_walk.pin_id.is_empty():
		hand_words(g,g.mother_walk.hand.Boards.FOURTH)
		return
	if reply.at_quay(g) and heard.has(reply.QUAY_LINE) and g.hero.distance_to(g.local_spots.father.p)<135:
		speaker="father";words=reply.QUAY_LINE;left=6.
		return
	if reply.can_answer_father(g) and heard.has(reply.FATHER_LINE) and g.hero.distance_to(g.local_spots.father.p)<=244:
		speaker="father";words=reply.FATHER_LINE;left=6.
		return
	var id:="mother" if g.room=="home" else "boatwoman"
	if not g.local_spots.has(id) or g.hero.distance_to(g.local_spots[id].p)>152:return
	var line:=""
	if reply.can_ask_shen(g):
		line=reply.SHEN_LINE
	elif g.room=="home" and not g.notes.has("departure") and g.mother_walk.location=="":
		line=reply.SET_LINE if g.notes.has("rice_saved") else reply.BOWL_LINE
	elif heard.has(reply.LEAF_LINE) and can_follow_leaf(g):
		line=reply.LEAF_LINE
	elif g.room=="street" and g.hero.y>=535 and not g.world.lamp and not g.world.get("landing_partner",false) and not g.world.get("met_father",false):
		line=reply.HOOK_LINE if g.world.hook else reply.WATER_LINE
	if heard.has(line):
		speaker=id;words=line;left=3.8

var fresh_doorstep := false
var doorstep_time := 0.0
const Ink:=preload("res://glance_ink.gd")
var doorstep_hover:=false

# Show the invitation beside Shen, not over the child's path. It only
# replaces the one-time hint from the first walk out of the house.
func door_box(g)->Rect2:
	if doorstep_time<=0 or not g.glance.available(g) or g.room!="street":return Rect2()
	if not g.local_spots.has("boatwoman") or g.mother_walk.location==g.room:return Rect2()
	if g.guide_target!="" or g.scene_walk.destination.is_finite() or speaker!="" or g.testimony.pending>=0:return Rect2()
	var foot:Vector2=(g.local_spots.boatwoman.p-g.cam)*g.zoom_factor
	var box:=Rect2(foot+Vector2(131,-130),Vector2(139,44))
	return box if Rect2(24,125,888,275).encloses(box) else Rect2()

func point_out(v,g)->void:
	var box:=door_box(g)
	if not box.has_area():return
	var at:=box.get_center()
	var tone:=Ink.GREEN if doorstep_hover else Ink.HONEY
	Ink.wash(v,at,Vector2(103,35),.98)
	Ink.action(v,box.grow_individual(-7,-5,0,0),"Y","问沈娘",doorstep_hover,tone)
	var start:=box.position+Vector2(-111,53)
	var stem:=PackedVector2Array([start,start+Vector2(78,0),start+Vector2(103,-26),start+Vector2(114,-26)])
	v.draw_polyline(stem,Ink.SHADOW,3.5,true)
	v.draw_polyline(stem,tone,1.5,true)
	Ink.drop(v,start,Ink.SHADOW,7.)
	Ink.drop(v,start,tone,5.)
	var boat:=box.end-Vector2(25,23)
	v.draw_colored_polygon(PackedVector2Array([boat+Vector2(-13,0),boat+Vector2(12,0),boat+Vector2(6,4),boat+Vector2(-8,4)]),tone)
	v.draw_arc(boat,7.,PI,TAU,16,tone,1.4,true)
	v.draw_line(boat+Vector2(-8,8),boat+Vector2(9,8),Color(tone,.65),1.4,true)
	v.draw_line(boat+Vector2(-16,4),boat+Vector2(-5,-7),tone,1.4,true)

func door_input(g,e:InputEvent)->bool:
	if doorstep_time<=0:return false
	var box:=door_box(g)
	if e is InputEventMouse:
		var over:bool=box.has_point(g.renderer.make_input_local(e).position)
		if doorstep_hover!=over:
			doorstep_hover=over;g.renderer.queue_redraw()
		if not over:return false
		if e is InputEventMouseMotion:
			if g.scene_walk.hover_id!="":
				g.scene_walk.hover_id="";g.renderer.queue_redraw()
			return true
		if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	elif not (e is InputEventKey and e.pressed and not e.echo and KEY_Y in [e.keycode,e.physical_keycode] and box.has_area()):return false
	g.scene_walk.visit(g,"boatwoman")
	return true

func home_doorstep(g)->void:
	if not fresh_doorstep:
		return
	fresh_doorstep = false
	if g.room == "street" and not g.notes.has("mooring") and not g.world.lamp and not g.notes.has("report"):
		doorstep_time = 9.0
		doorstep_hover=false
		g.renderer.queue_redraw()

func hand_words(g,line:String)->void:
	clear()
	by_hand=true;speaker="mother";words=line;left=3.1
	g.notice_time=0.
	g.renderer.queue_redraw()

func clear()->void:
	by_hand=false
	reply.close();speaker="";words="";left=0;next_check=0;doorstep_time=0

func update(g,dt:float)->void:
	if doorstep_time > 0:
		doorstep_time = maxf(0.0,doorstep_time - dt)
		if g.screen != "walk" or g.room != "street" or g.notes.has("mooring") or g.world.lamp:
			doorstep_time = 0
		if doorstep_time <= 0:
			g.renderer.queue_redraw()
	if g.screen!="walk" or not g.scene_walk.pin_id.is_empty():
		if speaker!="":clear();g.renderer.queue_redraw()
		return
	if g.testimony.pending>=0:
		var id_:String=g.testimony.PEOPLE[g.testimony.pending]
		if not g.local_spots.has(id_) or g.hero.distance_squared_to(g.local_spots[id_].p)>=g.REACH_SQUARED:
			g.testimony.pending=-1
			g.renderer.queue_redraw()
		elif g.testimony.ask.here(g):return
	if left>0:
		if not reply.opened:left-=dt
		if left<=0 or not g.local_spots.has(speaker) or g.hero.distance_squared_to(g.local_spots[speaker].p)>(264*264 if speaker=="father" else 215*215):
			clear();g.renderer.queue_redraw()
		return
	next_check-=dt
	if next_check>0:return
	next_check=.18
	# Give the first word on the steps to Father, before a second
	# farewell from the ferrier. Nothing is committed until we reach him.
	if reply.at_quay(g) and not heard.has(reply.QUAY_LINE) and not g.minimap.expanded and g.chosen_spot=="" and not g.scene_walk.destination.is_finite():
		if g.hero.distance_squared_to(g.local_spots.father.p)<135*135:
			speaker="father";words=reply.QUAY_LINE;left=8.;heard[words]=true
			g.renderer.queue_redraw()
			return
	# The ladder is farther from Dad than the usual passing distance.
	# Keep walking and ordinary conversations available while he calls.
	if reply.can_answer_father(g) and not heard.has(reply.FATHER_LINE) and not g.minimap.expanded and g.chosen_spot=="" and not g.scene_walk.destination.is_finite():
		if g.hero.distance_squared_to(g.local_spots.father.p)<=244*244:
			speaker="father";words=reply.FATHER_LINE;left=7.;heard[words]=true
			g.renderer.queue_redraw()
			return
	var id:="xiaoman" if g.room=="market" else ("boatwoman" if g.room=="street" else "")
	if g.room=="home" and not g.world.get("met_father",false) and not g.notes.has("departure") and not g.world.lamp:id="mother"
	if g.local_spots.has("douzi") and g.world.get("rescued",false) and g.hero.distance_squared_to(g.local_spots.douzi.p)<104*104:id="douzi"
	if g.mother_walk.location==g.room:
		if g.hero.distance_to(g.mother_walk.foot)<130:id="mother"
		elif id=="mother":return
	if id.is_empty() or not g.local_spots.has(id):return
	var visitor:int=g.testimony.visit_index(g)
	if visitor>=0 and id==g.testimony.PEOPLE[visitor]:return
	if id=="mother" and g.hoop.volley.active(g):return
	var feet:Vector2=g.local_spots[id].p
	if g.hero.distance_squared_to(feet)>152*152:return
	var cue:=""
	if id=="douzi":
		if not g.world.get("sketch_site","").is_empty():cue="娘，你看，我从这里上岸！"
		elif not g.world.get("sketch_started",false):cue="娘，我画的桥怎么像条鱼？"
		elif g.Sketch.knows_both(g):cue="你回来啦。快把纸摊开！"
		else:cue="我在船里看见的，就是这个样子。"
	elif id=="mother" and g.mother_walk.location==g.room:
		if g.mother_walk.mode=="hand":
			if reply.at_dyer(g):cue=reply.VINE_LINE
			elif g.room=="street" and not g.mother_walk.hand.Boards.on_bridge(g):cue=reply.BANK_LINE
			else:return
		elif g.mother_walk.mode=="waiting":
			if g.hero.distance_to(g.mother_walk.foot)<80:return
			cue="我在这儿。你看好了，咱们再走。"
		elif g.mother_walk.mode=="back":cue="别急，娘认得回去的路。"
		elif g.room=="home":cue="我在门边等你。咱们去认一认过路的船。"
		elif g.mother_walk.mode=="lead":cue="走这边。低阶离船近，喊一声能听见。"
		elif g.mother_walk.can_choose(g):cue=reply.watch_line(g)
		elif g.mother_walk.mode=="watch":cue="等菜船近些，就能问这一路的水情。" if g.mother_walk.kind()==0 else "那船装着竹料，桨边盖着一角蓝布。"
		elif g.mother_walk.mode=="tied" and g.mother_walk.on_step(g):
			cue="阿澄，问问阿婆，打哪儿来的？" if g.mother_walk.kind()==0 else "阿澄，问问师傅，竹子往哪儿送？"
		else:return
	elif id=="mother":
		cue=reply.BOWL_LINE if not g.notes.has("rice_saved") else reply.SET_LINE
	elif id=="boatwoman":
		doorstep_time = 0.0
		if g.world.get("home_stub", false) and not g.notes.has("ferry_guest_pair"):
			cue = "这半枚朱印……拿来，我找找存根。"
		elif g.world.get("rescued",false):cue="船缆系好了。慢慢上岸。"
		elif reply.can_ask_shen(g):cue=reply.SHEN_LINE
		elif g.world.lamp and g.world.lit:
			if g.scene_walk.reply_action=="rail" or not g.fit.carried(g.world):return
			cue="灯提稳些，桥上的风大。"
		elif g.world.lamp:cue="木托边还滴着水呢。"
		elif g.hero.y<535:return
		elif g.world.get("ferry_board_up",false) and not g.told.has("ferry_answer"):
			if g.hero.x>525:return
			cue="看见你的白牌啦。你爹的桩空着，低阶下倒有个木托。"
			g.told["ferry_answer"]=true
			g.persist()
		elif g.world.get("landing_partner",false):cue="上头这截绳我握着呢。"
		elif heard.has(reply.LEAF_LINE) and can_follow_leaf(g):return
		elif g.world.hook:cue=reply.HOOK_LINE
		else:cue=reply.WATER_LINE
	else:
		if g.skiff.post.stage(g)=="carrying":cue="那一角靛蓝……是河邮给我的布样吗？"
		elif g.skiff.post.stage(g)=="hung" and not heard.has("风一起，白鹭的翅尖就动了。"):cue="风一起，白鹭的翅尖就动了。"
		elif not g.notes.has("cloth_vine"):cue="明明是一根花枝，怎么缺了一截？"
		elif g.Dye.veil(g)=="table":cue="纱样在桌角，可别叫风卷跑了。"
		else:cue="两只燕子这回能凑一块儿了。"
	if heard.has(cue):return
	heard[cue]=true;speaker=id;words=cue
	if cue in reply.WATCH_LINES:by_hand=true
	left=6. if cue in [reply.BOWL_LINE,reply.SET_LINE,reply.SHEN_LINE,reply.BANK_LINE,reply.VINE_LINE] else 3.8
	g.renderer.queue_redraw()
