extends RefCounted

const WATCH_LINES:=["娘替你看着菜船。","娘替你看着竹船。","阿澄，要娘帮你招哪条船？"]
const CARGO:=["greens","bamboo"]
const VINE_LINE := "咦，花枝两头各有一只燕子。"
const BANK_LINE := "你带娘走。认得西渡那几级石阶吗？"
const BOWL_LINE := "筷子齐了，还差你爹的碗。"
const SET_LINE := "他一回来，正好坐这儿吃。"
const Eddy:=preload("res://caltrop_eddy.gd")
const LEAF_LINE := "瞧，菱叶绕着桩打转。底下挂着什么？"
const WATER_LINE := "水打着转儿，把什么抵在桩边了？"
const HOOK_LINE := "上头差一截。底下那级还露着。"
const QUAY_LINE := "阿澄，能陪爹走一段吗？"
const FATHER_LINE := "阿澄？慢点儿，石板滑。"
const SHEN_LINE := "窄阶下不了人？我这船走外河。"
const LABELS := {"sew":"一人缝一头吧。","hang":"先看架上的布。","greens":"招卖菜阿婆。","bamboo":"招竹行师傅。","count":"先去数桥板。","boats":"认得，去看船。","closer":"这回不松手。","knock":"娘，桥下有响。","stroll":"扶着我，慢慢走。","straight":"咱们直接回家吧。","summon":"帮我接爹，好吗？","how":"爹怎么上船？","found":"爹，找到你了。","wait":"爹，你别起来。","rice":"我给你留了饭。","bowl":"我去拿碗。","place":"我去摆好。","door":"我给爹留门。","ask":"爹几时走的？","look":"我去低阶看看。","net":"沈娘，帮我撑网吧。"}
const SPOTS := {"sew":"swatch_table","hang":"dyer","greens":"mother","bamboo":"mother","count":"bridge","boats":"mother","closer":"mother","knock":"bridge","jamb":"exit","rail":"bridge","strand":"boatwoman","dry":"rack","stroll":"father","straight":"father","summon":"boatwoman","how":"boatwoman","found":"father","wait":"father","rice":"father","bowl":"rice_bench","place":"chair","door":"exit","ask":"mother","look":"lamp","net":"boatwoman"}
const Ink := preload("res://glance_ink.gd")
const CHART := Rect2(847,12,94,40)
static var dusk: GradientTexture2D
var opened := false
var selected := 0
var choosing_key:Key = KEY_NONE

func close()->void:
	opened=false;selected=0

func toggle(g)->void:
	if opened:
		close()
		return
	opened=true
	selected=0
	g.scene_walk.stop()
	g.scene_walk.hover_id=""
	g.prompts.reset()

# Releasing the same key that chose an answer must not cancel the first step.
func movement(v:Vector2)->Vector2:
	if is_zero_approx(v.y):choosing_key=KEY_NONE
	if is_zero_approx(v.x) and choosing_key!=KEY_NONE:return Vector2.ZERO
	return Vector2.ZERO if opened else v

func at_quay(g)->bool:
	return g.room=="street" and g.world.get("rescued",false) and g.local_spots.has("father") and not g.world.get("father_home",false) and not g.walking_with_father()

func can_answer_father(g)->bool:
	return g.room=="mill" and g.local_spots.has("father") and not g.world.get("met_father",false) and not g.world.get("rescued",false)

func can_ask_shen(g)->bool:
	return g.room=="street" and g.local_spots.has("boatwoman") and g.world.get("met_father",false) and not g.world.get("crew",false) and not g.world.get("rescued",false)

func at_dyer(g)->bool:
	return g.room=="market" and g.mother_walk.hand.joined(g) and g.hero.x<628. and g.hero.y<580. \
		and not g.notes.has("paired_thread") and g.guide_target.is_empty() and not g.scene_walk.destination.is_finite() \
		and g.chosen_spot in ["","mother","swatch_table","dyer"]

func can_lead(g)->bool:
	return g.room=="street" and g.mother_walk.hand.joined(g) and g.hero.x<541. and g.hero.y<590. \
		and g.local_spots.has("mother") and g.local_spots.has("bridge") and not g.notes.has("hand_bridge") \
		and not g.notes.has("hand_to_ferry") and g.scene_walk.pin_id.is_empty() and not g.scene_walk.destination.is_finite()

func outing(g,action:String)->Vector2:
	if action=="count":return g.mother_walk.hand.BRIDGE
	return Vector2(503,639) if g.mother_walk.hand.side<0. else Vector2(463,647)

func watch_line(g)->String:
	return WATCH_LINES[g.mother_walk.watch_cargo]

func actions(g)->Array:
	var talk=g.greeting
	if g.screen!="walk" or g.minimap.expanded or g.hold or g.handoff.dragging or g.bowl_setting.drag_from_room:return []
	if talk.speaker=="mother" and talk.words in WATCH_LINES and g.mother_walk.can_choose(g):return CARGO
	if talk.speaker=="mother" and talk.words==VINE_LINE and at_dyer(g):return ["sew","hang"]
	if g.chosen_spot!="" and g.chosen_spot!=talk.speaker:return []
	if talk.speaker=="mother" and talk.words==BANK_LINE and can_lead(g):
		return ["count","boats"]
	if talk.speaker=="mother" and talk.words==g.mother_walk.hand.Boards.FOURTH and g.mother_walk.hand.Boards.together(g):
		return ["closer","knock"]
	if talk.speaker=="boatwoman" and talk.words==SHEN_LINE and can_ask_shen(g):
		return ["summon","how"]
	if talk.speaker=="father" and talk.words==QUAY_LINE and at_quay(g):
		return ["stroll","straight"]
	if talk.speaker=="father" and talk.words==FATHER_LINE and can_answer_father(g):
		return ["rice" if g.notes.has("rice_saved") else "found","wait"]
	if talk.speaker=="mother" and g.room=="home" and talk.words in [BOWL_LINE,SET_LINE] and g.mother_walk.location=="" and not g.notes.has("departure") and not g.world.get("father_home",false):
		return [{"bench":"bowl","hand":"place","table":"door"}.get(g.Map.Supper.where(g.world),"door"),"ask"]
	if talk.speaker=="boatwoman" and g.room=="street" and talk.words in [WATER_LINE,HOOK_LINE,LEAF_LINE] and not g.world.lamp:
		return ["look","net"]
	return []

func say_box(v,g)->Rect2:
	var person:Vector2=(g.local_spots[g.greeting.speaker].p-g.cam)*g.zoom_factor
	var w:float=v.SANS.get_string_size(g.greeting.words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+94
	var x:=clampf(person.x-w*.5,15,945-w)
	var y:=clampf(person.y-153,14,365)
	# The delivery route leaves the child a step above Shen.
	# Keep the question above both faces and clear of the answer wash.
	if g.greeting.words in [LEAF_LINE,g.mother_walk.hand.Boards.FOURTH]:
		var child:Vector2=(g.drawn_hero-g.cam)*g.zoom_factor
		y=clampf(minf(child.y,person.y)-181,14,365)
	if g.show_minimap and x+w>756 and y<129:x=maxf(15,745-w)
	return Rect2(x,y,w,38)

func focus_at(g,action:String)->Vector2:
	var id:String=SPOTS[action]
	if not g.local_spots.has(id):return Vector2.INF
	if action in ["count","boats"]:
		return (outing(g,action)-g.cam)*g.zoom_factor
	if action=="look" and g.greeting.words==LEAF_LINE:
		return (g.landing.float_box(g).get_center()-g.cam)*g.zoom_factor
	var spot:Dictionary=g.local_spots[id]
	var at:Vector2=(g.renderer.focus_point(spot)-g.cam)*g.zoom_factor
	if spot.person:at.y-=50.
	return at

func stamp(g,action:String)->Vector2:
	# Both answers go to the same person. Do not cover their face
	# with two numbered markers in the same place.
	if SPOTS[action]=="father" or action in CARGO or action in ["summon","how","closer","knock"]:return Vector2.INF
	var at:=focus_at(g,action)
	if not at.is_finite():return at
	if action in ["ask","net"]:at.x+=-36 if (action=="ask" and at.x>65) or at.x>=820 else 36
	else:at+=Vector2(0,-31)
	if not Rect2(17,22,926,486).has_point(at):return Vector2.INF
	return at

func answers_box(g)->Rect2:
	var hero:Vector2=(g.drawn_hero-g.cam)*g.zoom_factor
	var options:=actions(g)
	var points:=PackedVector2Array()
	var glints:=PackedVector2Array()
	for action in options:
		points.append(focus_at(g,action))
		glints.append(stamp(g,action))
	var best:=Rect2()
	var cost:=INF
	# Put the words on the child's free side. Keep the person, the object
	# and both of their numbered glints available for a direct reply.
	for side in [1,-1]:
		var x:float=hero.x+45 if side==1 else hero.x-239
		if x<26 or x>740:continue
		for offset in [-76.,-131.,12.]:
			var b:=Rect2(x,clampf(hero.y+offset,150,340),194,82)
			var score:=absf(offset+76.)
			for i in options.size():
				if b.grow(26).has_point(glints[i]):score+=1100
				if b.grow(36).has_point(points[i]):score+=600
			if score<cost:
				best=b;cost=score
	return best

func pick_at(g,options:Array,p:Vector2)->int:
	var box:=answers_box(g)
	for i in options.size():
		if line_box(box,i).has_point(p):return i
	for i in options.size():
		var action:String=options[i]
		if action=="look" and Eddy.touched(g,p):return i
		var at:=stamp(g,action)
		if not at.is_finite():continue
		if p.distance_to(at)<=20.:return i
		var d:=p-focus_at(g,action)
		if action in ["ask","net"]:
			if absf(d.x)<24 and absf(d.y)<43:return i
		elif d.length()<24:return i
	return -1

func row(g,i:int)->Rect2:
	return line_box(answers_box(g),i)

func line_box(b:Rect2,i:int)->Rect2:
	return Rect2(b.position+Vector2(0,i*43),Vector2(b.size.x,39))

# One transparent pool for both speakers. Its centre follows them, even
# when the camera is stopped against the edge of a room.
func hush(v,g,who:Vector2)->void:
	if not dusk:
		var ramp:=Gradient.new()
		ramp.offsets=PackedFloat32Array([0.,.2,.38,.64,.93,1.])
		ramp.colors=PackedColorArray([Color("#061b2000"),Color("#061b2000"),Color("#05191f46"),Color("#06192098"),Color("#061820ba"),Color("#061820ba")])
		dusk=GradientTexture2D.new()
		dusk.gradient=ramp
		dusk.width=256;dusk.height=144
		dusk.fill=GradientTexture2D.FILL_RADIAL
		dusk.fill_from=Vector2(.5,.5)
		dusk.fill_to=Vector2(1.,.5)
	var hero:Vector2=(g.drawn_hero-g.cam)*g.zoom_factor
	var span:=Vector2(621,424)
	var focus:=((hero+who)*.5-Vector2(0,40)).clamp(Vector2(960,540)-span,span)
	v.draw_texture_rect(dusk,Rect2(focus-span,span*2.),false)

func compass(v)->void:
	var at:=CHART.position+Vector2(18,20)
	var gold:Color=v.Hud.GOLD
	var tilt:=Vector2(3,-9)
	var rib:=Vector2(3,1)
	v.draw_arc(at,11.,0.,TAU,32,Color("#f7dfacb4"),1.,true)
	for sign_ in [-1,1]:
		v.draw_colored_polygon(PackedVector2Array([at-rib,at+tilt*sign_,at+rib]),gold if sign_==1 else v.MINT)
	v.label_text(at+Vector2(20,5),"M  地图",15,v.CREAM,true)

func draw(v,g,options:Array)->void:
	var balloon:=say_box(v,g)
	var who:Vector2=(g.local_spots[g.greeting.speaker].p-g.cam)*g.zoom_factor
	if opened:
		hush(v,g,who)
		compass(v)
	v.Voice.callout(v, g, balloon, who.x)
	v.label_text(balloon.position + Vector2(12,25), g.greeting.words, 17, v.CREAM)
	var button := Rect2(balloon.end.x - 68, balloon.position.y + 6, 60, 26)
	v.draw_line(button.position + Vector2(-3,4), button.position + Vector2(-3,22), v.Voice.FINE_LINE, 1)
	v.center(button.get_center() + Vector2(0,5), "收起" if opened else "Y  回话", 15, v.GOLD)
	if not opened:return
	var box:=answers_box(g)
	var mid:=box.get_center()
	Ink.wash(v,mid+Vector2(0,6),Vector2(165,104))
	Ink.wash(v,mid+Vector2(0,5),Vector2(139,82),.7)
	for side in [-1.,1.]:
		var tip:=mid+Vector2(side*87,-47)
		v.draw_line(mid+Vector2(side*10,-47),tip,Color("#e6cf985f"),1.,true)
		Ink.drop(v,tip,v.Hud.REED,2.4)
	Ink.drop(v,mid+Vector2(0,-47),Ink.HONEY,5.5)
	for i in options.size():
		var hot:=i==selected
		var ink:Color=v.Hud.GOLD if hot else Color("#c6dad0")
		var point:=stamp(g,options[i])
		if point.is_finite():
			var focus:=focus_at(g,options[i])
			if hot:v.Hud.Ink.Light.wash(v,focus,Vector2(41,35),0.,Color("#ffda704d"))
			var from:=point.move_toward(focus,11)
			v.draw_line(from,from.move_toward(focus,9),ink,1.4,true)
			v.draw_circle(point,11.,ink if hot else Color("#102b2a"),true,-1,true)
			v.draw_arc(point,11.,0.,TAU,28,Color("#0b2120") if hot else ink,1.2,true)
			v.center(point+Vector2(0,5),str(i+1),15,Color("#15312b") if hot else ink,true)
		var at:=line_box(box,i).position+Vector2(21,19)
		if hot:
			v.Hud.underline(v,at+Vector2(19,17),141)
		v.draw_circle(at,10.,ink if hot else Color("#0c2527"),true,-1,true)
		if not hot:v.draw_arc(at,10.,0.,TAU,28,Color("#b1d6c487"),1.,true)
		v.center(at+Vector2(0,5),str(i+1),15,Ink.SHADOW if hot else ink,true)
		var label:String=LABELS[options[i]]
		if options[i] in CARGO and g.mother_walk.watch_cargo==i:label="我自己来吧。"
		v.label_text(at+Vector2(19,6),label,18,ink,true)
	v.center(box.get_center()+Vector2(0,58),"↑ ↓  选话    E  回答",14,v.MINT,true)

func choose(g,action:String)->void:
	var target:String=SPOTS[action]
	g.greeting.clear()
	if not g.local_spots.has(target):return
	if action in ["sew","hang"]:
		if not at_dyer(g):return
		g.scene_walk.stop()
		g.scene_walk.spot_id=target
		g.scene_walk.by_cloth=action=="hang"
		g.scene_walk.route_to(g,g.local_spots[target].p)
		return
	if action in CARGO:
		g.mother_walk.keep_watch(g,CARGO.find(action))
		return
	if action in ["count","boats"]:
		if can_lead(g):
			g.scene_walk.stop()
			if action=="boats":g.scene_walk.walk_to_steps(g,outing(g,action))
			else:g.scene_walk.route_to(g,outing(g,action))
		return
	if action=="closer":
		if g.mother_walk.hand.Boards.together(g):
			g.scene_walk.stop()
			g.greeting.hand_words(g,"好。娘还牵得动你呢。")
		return
	g.scene_walk.stop();g.scene_walk.spot_id=target;g.scene_walk.reply_action=action
	g.scene_walk.route_to(g,g.local_spots[target].p)

func reach(g,action:String)->void:
	var id:String=SPOTS[action]
	g.source=id
	match action:
		"summon","how":
			if not can_ask_shen(g):return
			if action=="summon":
				g.Mill.act(g,"summon")
			else:
				g.say("沈娘","我把船靠在纸坊外侧，阿渡带夹具。你见过那两块板吧？","一长一短，搭好了，扶着栏杆就能走。一会儿想走了，喊我一声。")
		"stroll","straight":
			if at_quay(g):g.Mill.act(g,"walk_home" if action=="stroll" else "home")
		"found","wait","rice":
			if not can_answer_father(g):return
			var verb: String={"found":"found","wait":"meet","rice":"saved_bowl"}[action]
			g.Mill.act(g,verb)
		"bowl":
			if g.Map.Supper.where(g.world)=="bench":g.Map.Supper.handle(g,id)
		"place":
			if g.bowl_setting.may_open(g):g.bowl_setting.open(g)
		"ask":g.Story.run(g,"asktime")
		"knock":
			if g.bridge_listen.available(g):g.bridge_listen.open(g)
		"rail":
			if g.lamp_bench.can_listen(g):g.bridge_listen.open(g)
		"strand":
			if g.renderer.Narration.can_pass(g) and g.notes.has("fiber") and g.fit.carried(g.world):
				g.Story.run(g,"fiber:witness")
		"dry":
			if g.lamp_bench.available(g):g.lamp_bench.open(g)
		"jamb":g.fish_jamb.open(g)
		"door":g.door_wedge.open(g)
		"look":
			if not g.world.lamp:g.landing.open(g,"hook" if g.active=="hook" else "look")
		"net":
			if not g.world.lamp:g.landing.unfold(g)

func input(g,e:InputEvent)->bool:
	if e is InputEventKey and not e.pressed and choosing_key in [e.keycode,e.physical_keycode]:choosing_key=KEY_NONE
	if g.screen!="walk":close();return false
	if e is InputEventKey and e.pressed and not e.echo and KEY_Y in [e.keycode,e.physical_keycode]:g.greeting.recall(g)
	var options:=actions(g)
	if options.is_empty():close();return false
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k==KEY_Y:toggle(g);return true
		if not opened:return false
		if k in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:
			choosing_key=k
			selected=posmod(selected+(-1 if k in [KEY_UP,KEY_W] else 1),options.size())
			return true
		if k in [KEY_1,KEY_2,KEY_ENTER,KEY_E]:
			choose(g,options[0 if k==KEY_1 else (1 if k==KEY_2 else selected)]);return true
		close();return k in [KEY_ESCAPE,KEY_Q,KEY_SPACE]
	if not e is InputEventMouse:return false
	var p:Vector2=g.renderer.make_input_local(e).position
	if e is InputEventMouseMotion:
		if not opened:return false
		var index:=pick_at(g,options,p)
		if index>=0 and index!=selected:
			selected=index
			g.renderer.queue_redraw()
		return true
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if opened and CHART.has_point(p):
		g.minimap.fold.open(g.minimap)
		return true
	if say_box(g.renderer,g).has_point(p):
		toggle(g);return true
	if not opened and Eddy.touched(g,p):
		choose(g,"look");return true
	if opened:
		var index:=pick_at(g,options,p)
		if index>=0:choose(g,options[index])
		else:close()
		return true
	return false
