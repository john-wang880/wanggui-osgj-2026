extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const Door := preload("res://door_wedge.gd")
const EDGE := Color("#241f1b")
const BACK := Rect2(830,16,115,40)
const LEAN := Rect2(750,477,181,42)
const STRIDE := .235
const BEAT := .69
const STEPS := [Vector2(786,60),Vector2(848,115),Vector2(793,201),Vector2(845,280)]
var rest := 0.
var angle := 0.
var target := 0.
var grip := INF
var pushing := false
var invited := false
var walked := 0
var time := 0.
var paused := false

func available(g)->bool:
	return g.room=="street" and g.walking_with_father() and not g.world.get("father_home",false)

func open(g)->void:
	if not available(g):return
	rest=clampf(g.world.get("door_wedge_gap",0.),0.,Door.MAX_OPEN)
	angle=rest
	target=rest
	time=0.
	walked=0
	invited=false
	paused=false
	release()
	g.scene_walk.stop()
	g.greeting.clear()
	g.moving=false
	g.screen="hold_door"
	g.persist()

func release()->void:
	grip=INF
	pushing=false

func leave(g)->void:
	release()
	g.screen="walk"
	g.chosen_spot=""
	g.persist()

# View from the inner sill. The panel foreshortens as it swings
# towards us. Draw and hit-test the ring in this same projection.
func edge_at(opening:float)->Vector2:
	return Door.HINGE+Vector2(cos(opening*2.85),sin(opening))*Door.LENGTH

func ring()->Vector2:
	return Door.HINGE.lerp(edge_at(angle),.835)+Vector2(0,-Door.HEIGHT*.32)

func push()->void:
	release()
	paused=false
	invited=true
	pushing=true

func input(g,e:InputEvent)->void:
	if e is InputEventKey and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k in [KEY_ESCAPE,KEY_Q] and e.pressed:leave(g)
		elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:
			if e.pressed:push()
			else:pushing=false
	if not e is InputEventMouse:return
	var p:Vector2=g.renderer.make_input_local(e).position
	if e is InputEventMouseMotion:
		if is_finite(grip):
			var lift:=p.y-grip-Door.HINGE.y+Door.HEIGHT*.32
			target=asin(clampf(lift/(Door.LENGTH*.835),0.,sin(Door.MAX_OPEN)))
		return
	if not e is InputEventMouseButton:return
	if e.button_index==MOUSE_BUTTON_RIGHT:release();return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:release();return
	if BACK.has_point(p):leave(g)
	elif LEAN.has_point(p):push()
	elif p.distance_to(ring())<48.:
		release();paused=false;invited=true
		grip=p.y-ring().y
		target=angle

func tick(g,dt:float)->void:
	if paused:return
	var span:=minf(dt,.18)
	var open_to:=Door.MAX_OPEN if pushing else (target if is_finite(grip) else rest)
	# While crossing, keep a little space for the planted foot. A
	# previously fitted wedge actually holds the door against the wind.
	open_to=maxf(open_to,maxf(rest,.218 if walked>0 else 0.))
	var prior:=angle
	angle=move_toward(angle,open_to,span*(.68 if open_to>angle else .21))
	if prior<STRIDE and angle>=STRIDE:g.play_foley(Door.TAP)
	if not invited or (angle<STRIDE and walked<STEPS.size()):return
	time+=span
	if time<BEAT:return
	time-=BEAT
	if walked<STEPS.size():
		walked+=1
		g.play_foley(preload("res://assets/step_wood.wav") if walked>2 else preload("res://assets/step_stone.wav"))
		return
	release()
	g.fact("held_door")
	g.enter("home",Vector2(383,858),3)
	if not g.notes.has("door_came_home") and not g.door_wedge.silk.tied(g):
		g.alert("爹抬了抬左脚：「这回，鞋跟也跟我一块儿进来了。」" if g.notes.has("sandal_father") else "爹在身后敲了两下门框。「好了，松手吧。」",4.)

func words(g)->String:
	if paused:return "等你回来，爹还扶着门框。"
	if walked>=STEPS.size():return "听，最后一脚也落在屋里了。"
	if angle<STRIDE:
		if walked>0:return "风把门往回带了。爹站稳了，再撑开一点。"
		if rest>0.:return "出门时塞的木楔还在。给爹再多让一步。"
		return "把铜环往下拉，给爹让出一步。"
	if not invited:return "木楔留住了整整一步。握一下门环，招呼爹进来。"
	if walked in [1,2] and g.door_wedge.silk.tied(g):
		return "爹笑了。「一根金线，一根红线。我认得你娘的针脚。」" if g.notes.has("paired_thread") else "爹放慢了脚步。「哪来的小燕子，跟着门扇飞？」"
	if walked>0 and g.notes.has("sandal_father"):return "刚补好的左草鞋，踩在木头上没打滑。"
	return "爹，慢慢来。我扶着呢。"

func draw(v,g)->void:
	v.draw_texture_rect(Door.FLOOR,Rect2(0,0,960,540),false)
	var tip:=edge_at(angle)
	var light:=clampf(angle/Door.MAX_OPEN,0.,1.)
	Ink.Light.wash(v,Vector2(777,243),Vector2(475,241),0.,Color(1.,.76,.39,.29*light))
	for i in walked:
		var p:Vector2=STEPS[i]
		var wet:=smoothstep(.0,.23,time) if i==walked-1 else 1.
		var size:=Vector2(28,62)
		v.draw_set_transform(p,PI+(-.1 if i%2 else .12))
		v.draw_texture_rect(g.sandal.SOLE,Rect2(-size*.5,size),false,Color(.30,.22,.14,.49*wet))
		for j in 4:
			v.draw_circle(Vector2(-14+j*8,35+4.*sin(i+j*9.)),1.3,Color(.27,.16,.08,.55*wet))
		v.draw_set_transform(Vector2.ZERO)
	if rest>0.:
		var toe:=Door.HINGE.lerp(edge_at(rest),.77)
		Door.wood(v,toe,.91)
	g.door_wedge.leaf(v,tip)
	Art.mist(v,Rect2(0,0,960,97),Color(EDGE,.93),Color(EDGE,0))
	Art.mist(v,Rect2(0,350,960,190),Color(EDGE,0),EDGE)
	var at:=ring()
	var lit:=angle>=STRIDE
	var tint:Color=Ink.GREEN if lit else Ink.HONEY
	Ink.Light.wash(v,at,Vector2(68,58),0.,Color(tint,.25))
	v.draw_arc(at,35,0,TAU,48,Color(EDGE,.75),3.,true)
	v.draw_arc(at,35,0,TAU,48,tint,1.3,true)
	if g.door_wedge.silk.tied(g):
		g.door_wedge.silk.tag(v,g,at+Vector2(0,19),1.,-angle*.27)
	elif not lit:
		for i in 3:
			Ink.drop(v,at+Vector2(0,49+12*i),Ink.HONEY,3.7-i*.65)
	Ink.heading(v,"门槛里的脚印",Vector2(127,41),Ink.HONEY)
	Ink.action(v,BACK,"Esc","回街上",false,v.CREAM)
	v.label_text(Vector2(32,465),words(g),20,v.CREAM,true)
	v.label_text(Vector2(34,506),"拖住门环或按住 E　　木楔撑得够宽，就能松手",15,Color("#ead6b4"))
	Ink.action(v,LEAN,"E","招呼爹进来" if not invited and rest>=STRIDE else "撑住门",pushing,tint)
