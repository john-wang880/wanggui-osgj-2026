extends RefCounted

static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/bridge_piling.webp")
const WOOD:=preload("res://assets/river_splinter.webp")
const KNOCK:=preload("res://assets/knock.wav")
const RING:=Vector2(201,282)
const CONTACT:=Vector2(737,322)
const NOTE:=Rect2(716,440,220,48)
const CLOSE:=Rect2(816,19,120,35)
const IRON:=0
const BOARD:=1
const WORLD_WOOD:=Rect2(899,553,52,30)
const RAIL:=Rect2(623,472,236,18)

const Ink:=preload("res://bridge_waves.gd")
# Bits 0,1 are audible knocks, 2,3 are waves that passed in silence.
var paused:=false
var knocks:=0
var surge:=0.
var focus:=-1
var held:=-1
var grip_key:=0
var next_first:=true
var until_hit:=.32
var elapsed:=0.0
var wave:=0.0
var blow:=0.0
var first_observed:=false
var silenced_pair:=false
var await_return:=false
var caption:=""

func open(g)->void:
	g.window_knock.bridge(g)
	g.knocking.end_listening()
	g.knocking.stop()
	clear_grip()
	focus=-1
	elapsed=0
	knocks=0;surge=0.;paused=false
	wave=0
	blow=0
	next_first=true
	until_hit=.32
	caption="笃，笃。桥底下，什么东西在碰？"
	g.screen="bridge_trial"

func clear_grip()->void:
	held=-1
	grip_key=0
	first_observed=false
	silenced_pair=false
	await_return=false

func wood_center()->Vector2:
	var base:=CONTACT-Vector2(105,0)
	if held==BOARD:return base+Vector2(-28,12)
	return base+Vector2(-24+24*blow,6+sin(elapsed*3.1)*2-6*blow)

func object_at(at:Vector2)->int:
	if ((at-RING)/Vector2(51,70)).length_squared()<=1:return IRON
	var local:=(at-wood_center()).rotated(.06)
	if Rect2(-110,-20,220,40).has_point(local):return BOARD
	return -1

func grasp(g,target:int,using_key:int)->void:
	if held>=0:return
	g.window_knock.words=""
	focus=target
	held=target
	grip_key=using_key
	first_observed=false
	silenced_pair=false
	if held==BOARD:
		await_return=false
		blow=0
		caption="我按住了木片，等下一股水推过来。"
	else:
		g.play_foley(g.landing.METAL)
		caption="铜环压在石沿上了。再听一听。"

func release_hand()->void:
	if held==BOARD:
		await_return=silenced_pair
		caption="我松了手。下一股水快到了。" if silenced_pair else "水还没推到跟前。再按一会儿试试。"
	held=-1
	grip_key=0
	first_observed=false
	silenced_pair=false

func strike(g,first:bool)->void:
	wave=1
	if first:knocks=0
	var bit:=0 if first else 1
	if held==BOARD:bit+=2
	knocks|=1<<bit
	if held==BOARD and first and g.window_knock.echoes.is_empty() and g.window_knock.taps.is_empty() and g.window_knock.reply_at<0:
		g.play_foley(g.bridge_listen.TRICKLE)
	if held!=BOARD:
		blow=1
		g.play_foley(KNOCK)
	if first:
		first_observed=true
		return
	if not first_observed:return
	first_observed=false
	if held==BOARD:
		silenced_pair=true
		caption="水推了两回。手底下静了，只剩水声。"
		return
	if not g.notes.has("two_knocks"):
		g.fact("two_knocks")
		g.persist()
	if await_return:
		await_return=false
		g.fact("plank")
		g.world["tested_bridge_wood"]=true
		g.persist()
		caption="又是两下。原来是木片拍桩。回去说给娘听。"
	elif held==IRON:caption="环在我手里，那两下还是照样响。"

func tick(g,dt:float)->void:
	if paused:return
	elapsed+=dt
	wave=maxf(0,wave-dt*1.3)
	blow=maxf(0,blow-dt*3.4)
	# Keep the two sounds and the visual pulses separate after a very slow frame.
	until_hit-=minf(dt,.2)
	surge=clampf(1.-until_hit/.65,0.,1.)
	while until_hit<=0:
		strike(g,next_first)
		until_hit+=.4 if next_first else 1.7
		next_first=not next_first

func can_read(g)->bool:
	return held<0 and not await_return and g.world.get("tested_bridge_wood",false) and g.notes.has("plank") \
		and g.window_knock.taps.is_empty() and g.window_knock.echoes.is_empty() and g.window_knock.reply_at<0.

func read(g)->void:
	if not can_read(g):return
	leave(g)
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find("plank")
	g.play_foley(g.repair_drawer.RUSTLE)

func leave(g)->void:
	g.window_knock.quiet();clear_grip();g.sound.stop()
	g.screen="walk"

func pointer(g,event:InputEventMouse,at:Vector2)->void:
	if paused or g.window_knock.pointer(g,event,at):return
	if event is InputEventMouseMotion:
		if held<0:focus=object_at(at)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			if CLOSE.has_point(at):leave(g);return
			if NOTE.has_point(at):read(g);return
			var target:=object_at(at)
			if target>=0:grasp(g,target,-1)
		elif held>=0 and grip_key==-1:release_hand()

func key(g,k:Key,pressed:bool)->void:
	if paused and k not in [KEY_ESCAPE,KEY_Q]:return
	if not pressed:
		if held>=0 and grip_key==k:release_hand()
		return
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if k==KEY_TAB:read(g);return
	if g.window_knock.agreed(g):
		if k==KEY_Z:g.window_knock.hit(g,g.window_knock.PILE.get_center());return
		if k==KEY_C:g.window_knock.replay(g);return
	if held>=0:return
	match k:
		KEY_A,KEY_LEFT:focus=IRON
		KEY_D,KEY_RIGHT:focus=BOARD
		KEY_E,KEY_ENTER,KEY_SPACE:grasp(g,focus if focus>=0 else BOARD,k)

func draw(view,g)->void:
	view.draw_texture_rect(BANK,Rect2(0,0,960,540),false)
	var center:=wood_center()
	Ink.incoming(view,self)
	if wave>0:
		var spread:=1.0-wave
		view.draw_set_transform(CONTACT+Vector2(-20,9),-.08,Vector2(1,.26))
		for i in 2:
			view.draw_arc(Vector2.ZERO,26+spread*100+i*14,.25,3.0,36,Color(.84,.89,.78,wave*.76),2.4,true)
	view.draw_set_transform(center,-.06)
	view.draw_texture_rect(WOOD,Rect2(-101,-7,207,28),false,Color("#55625370"))
	view.draw_texture_rect(WOOD,Rect2(-105,-14,210,30),false,Color("#f4f3da"))
	view.draw_set_transform(Vector2.ZERO)
	Ink.draw(view,g,self)
	g.window_knock.draw_bridge(view,g)
