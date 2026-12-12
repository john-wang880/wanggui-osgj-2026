extends RefCounted

static var WINDOW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/ferry_light_window.webp")
const Lens := preload("res://paper_lens.gd")
const LANTERN:=preload("res://assets/lamp_body.tres")
const PORTABLE := Vector2(376,278)
const ASK := Rect2(749,478,181,49)
var pending := false
var pivot := Vector2.ZERO
var flame := PORTABLE
const ENTRY:=Rect2(621,16,179,35)
const LEAVE:=Rect2(813,16,121,35)
const TILT:=[Rect2(30,402,107,44),Rect2(139,402,107,44)]
const LOCAL:=Rect2(-173,-127,346,254)
const SIGNS:=[Vector2(112,-18),Vector2(-4,76),Vector2(-142,44)]
var sheet_mesh:=ArrayMesh.new()
var previous_pose := Vector3.INF
var previous_light := Vector2.INF
var traces:=[PackedVector2Array([Vector2(-54,-5),Vector2(-40,-3),Vector2(-28,1),Vector2(-18,4),Vector2(-7,5),Vector2(4,1),Vector2(31,-15),Vector2(29,-6),Vector2(27,3),Vector2(31,12),Vector2(38,20),Vector2(16,15),Vector2(4,10),Vector2(-10,9),Vector2(-25,11),Vector2(-43,12)]),PackedVector2Array([Vector2(-3,8),Vector2(14,7),Vector2(26,3)]),PackedVector2Array([Vector2(1,7),Vector2(20,13),Vector2(34,17)])]
var source:=""
var origin:=""
var paper:=Vector2.ZERO
var turn:=0.
var grip:=""
var start:=Vector2.ZERO
var offset:=Vector2.ZERO
var angle_at_start:=0.
var sign_index:=-1
var words:=""

func source_at(g)->String:
	if not g.world.get("home_stub",false):return ""
	if g.room=="home" and (g.screen=="home_window" or (g.local_spots.has("home_window") and g.hero.distance_to(g.local_spots.home_window.p)<84)):return "window"
	if g.world.lit and g.world.lamp and g.world.get("lamp_seat","bag")=="bag":return "lamp"
	return ""

func button(v,g)->void:
	if source_at(g)!="":g.testimony.button(v,ENTRY,"L  把渡条举到"+("窗前" if source_at(g)=="window" else "灯前"))

func open(g,by_lamp:=false)->void:
	source="lamp" if by_lamp and g.world.get("home_stub",false) and g.world.lit and g.fit.carried(g.world) else source_at(g)
	if source=="":return
	origin=g.screen;g.home_window.grip=false;g.stub.dragging=false
	var w:Dictionary=g.world.get("ticket_light_"+source,{})
	flame = g.lamp_bench.WICK if origin == "lamp_bench" else PORTABLE
	paper = w.get("paper",Vector2(310,304) if source=="window" else Vector2(665,265))
	# Older lamp saves used the small travelling lamp as their reference.
	# The same scrap can be held over the full-size lamp on the bench.
	if source=="lamp" and w.has("paper"):
		move(paper + flame - w.get("flame", PORTABLE))
	turn=clampf(float(w.get("turn",0.)),-.55,.55)
	grip="";sign_index=-1;words="";g.screen="ticket_light";g.scene_walk.stop()

func remember(g)->void:
	var pose := {"paper":paper, "turn":turn}
	if source == "lamp": pose["flame"] = flame
	if g.world.get("ticket_light_"+source,{}) == pose: return
	g.world["ticket_light_"+source] = pose
	g.persist()

func close(g)->void:
	grip="";remember(g);g.screen=origin

func light_at()->Vector2:return Vector2(505,246) if source=="window" else flame

func may_ask(g) -> bool:
	return g.notes.has("ticket_fibre") and not g.notes.has("ticket_stock") and g.stub.corner.can_visit(g)

func ask(g) -> void:
	if not may_ask(g): return
	close(g)
	if origin == "ferry_tickets": g.stub.remember(g)
	g.chosen_spot = ""
	g.guide_from_note("ticket_fibre","找沈娘问问")
	if g.scene_walk.can_follow(g): g.scene_walk.toggle_pin(g)

func lens_visible() -> bool:
	return grip == "lens" or illumination(on_paper(SIGNS[1])) > .65

func turn_lens(at: Vector2) -> void:
	tilt(angle_at_start+(at.y-start.y)/144.)
	move(paper + pivot - on_paper(SIGNS[1]))

func optimum()->float:return .28 if source=="window" else -.28

func local_point(at:Vector2)->Vector2:
	var p:=(at-paper).rotated(-turn)
	return Vector2(p.x/maxf(.65,cos(turn*1.2)),p.y)

func on_paper(local:Vector2)->Vector2:
	return paper+Vector2(local.x*cos(turn*1.2),local.y).rotated(turn)

func illumination(at:Vector2)->float:
	return 1.-smoothstep(10.,121. if source=="window" else 95.,at.distance_to(light_at()))

func visibility()->float:
	return illumination(on_paper(SIGNS[1]))*(1.-smoothstep(.07,.28,absf(turn-optimum())))

func move(at:Vector2)->void:
	paper=at.clamp(Vector2(159,114),Vector2(807,348));words=""

func tilt(a:float)->void:
	turn=clampf(a,-.55,.55);words=""

func inspect(g,at:Vector2)->void:
	var local:=local_point(at)
	if not LOCAL.has_point(local):return
	var index:=-1
	for i in SIGNS.size():
		if ((local-SIGNS[i])/Vector2(49,26)).length()<=1.:index=i;break
	if index==1 and visibility()>=.64:
		g.fact("ticket_fibre");words="两股细丝斜着分开，像鱼尾。放平就淡了，是抄在纸里的纹。";g.persist()
	elif index==0:words="朱砂印压在纸面上。移开光源，还是红的。"
	elif index==2:words="裁纸的毛边，朝哪边倾都是这一道。"
	elif index==1:words="这里的细丝比别处薄。挪到亮处，试着把纸斜过来。"
	else:words="纸上只有些纤维和旧墨。把纸挪一挪，看看哪里会透亮。"

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip=="move":move(at-offset)
		elif grip=="turn":tilt(angle_at_start+(at.y-start.y)/105.)
		elif grip=="lens":turn_lens(at)
		return
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		tilt(turn+(.07 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.07));remember(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip=="":return
		var moved:=at.distance_to(start)>5
		if grip=="lens":
			if moved: turn_lens(at)
			else: inspect(g,on_paper(SIGNS[1]))
			grip = ""
			remember(g)
			return
		if grip=="move" and moved:move(at-offset)
		if grip=="turn" and moved:tilt(angle_at_start+(at.y-start.y)/105.)
		grip="";remember(g)
		if not moved:inspect(g,at)
		return
	if LEAVE.has_point(at):close(g);return
	if may_ask(g) and ASK.has_point(at): ask(g);return
	if lens_visible() and Lens.center(self).distance_to(at) <= Lens.RADIUS:
		sign_index = 1
		start = at
		angle_at_start = turn
		pivot = on_paper(SIGNS[1])
		grip = "lens"
		return
	for i in 2:
		if TILT[i].has_point(at):tilt(turn+(-.07 if i==0 else .07));remember(g);return
	var local:=local_point(at)
	if not LOCAL.has_point(local):return
	sign_index=-1;start=at;offset=at-paper;angle_at_start=turn
	grip="turn" if local.x>117 and local.y>55 else "move"

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_L:close(g);return
		KEY_O:ask(g);return
		KEY_LEFT,KEY_A:move(paper+Vector2.LEFT*14)
		KEY_RIGHT,KEY_D:move(paper+Vector2.RIGHT*14)
		KEY_UP,KEY_W:move(paper+Vector2.UP*14)
		KEY_DOWN,KEY_S:move(paper+Vector2.DOWN*14)
		KEY_Q:tilt(turn-.07)
		KEY_R:tilt(turn+.07)
		KEY_F:sign_index=posmod(sign_index+1,3);words=""
		KEY_E,KEY_ENTER:
			if sign_index>=0:inspect(g,on_paper(SIGNS[sign_index]))
			else:words="F 换一处，E 辨认目光落下的位置。"
			return
		_:return
	remember(g)

func translucent_paper(v,g)->void:
	var pose := Vector3(paper.x,paper.y,turn)
	if pose == previous_pose and previous_light == light_at():
		v.draw_mesh(sheet_mesh,g.stub.HOME)
		return
	previous_pose = pose
	previous_light = light_at()
	sheet_mesh.clear_surfaces()
	var vertices:=PackedVector3Array();var colors:=PackedColorArray();var texcoords:=PackedVector2Array();var indices:=PackedInt32Array()
	for row in 13:
		for col in 17:
			var fraction:=Vector2(col/16.,row/12.)
			var local:=LOCAL.position+LOCAL.size*fraction
			var light:=illumination(on_paper(local))
			var ink:=Color("#b8b19b").lerp(Color("#fff5c9"),light)
			ink.a=1.-light*.23
			vertices.append(Vector3(local.x,local.y,0));colors.append(ink)
			texcoords.append(fraction*Vector2(346,255)/g.stub.HOME.get_size())
			if col<16 and row<12:
				var i:=row*17+col
				indices.append_array(PackedInt32Array([i,i+1,i+17,i+1,i+18,i+17]))
	var arrays:=[];arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_TEX_UV]=texcoords;arrays[Mesh.ARRAY_INDEX]=indices
	sheet_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	v.draw_mesh(sheet_mesh,g.stub.HOME)

func draw(v,g)->void:
	Lens.background(v,g,self)
	v.draw_set_transform(paper,turn,Vector2(cos(turn*1.2),1))
	v.draw_texture_rect(g.stub.HOME,Rect2(LOCAL.position+Vector2(6,8),Vector2(645,255)),false,Color("#3a211342"))
	translucent_paper(v,g)
	v.draw_set_transform(Vector2.ZERO)
	Lens.detail(v,self,on_paper(SIGNS[1]),1.)
	Lens.draw(v,g,self)
