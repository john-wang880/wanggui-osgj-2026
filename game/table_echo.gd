extends RefCounted

# The order comes from the walk across the rail. Each sound has a
# different physical counterpart on the table.
const Art := preload("res://table_echo_ink.gd")
const Echo := preload("res://rail_song.gd")
const HOME := Rect2(489,482,218,42)
const CLOSE := Rect2(816,10,132,45)
const FINISH := Rect2(362,476,236,61)
const PLAY := Rect2(20,95,173,44)
const KETTLE := Rect2(607,234,236,218)
const BOWL := Rect2(359,345,203,114)
const STICKS := Rect2(91,351,249,107)
const OBJECTS := [KETTLE,BOWL,STICKS]
const HIT := preload("res://assets/tea_wood_tap.wav")
const LID := preload("res://assets/tea_lid_answer.wav")
const POUR := preload("res://assets/water_dip.wav")
const KEY := "table_echo_count"
const SAY := [
	"这声脆。我知道了，是西阶的铜环。",
	"淙淙的。石嘴里的水又涨了？",
	"一轻一重，桥东头那两下。"
]
var song := Echo.new()
var step := 0
var hover := -1
var hint := ""
var struck := false
var held := false
var origin := Vector2.ZERO
var hand := Vector2.ZERO
var playing := -1
var time := 0.
var motion := -1
var phase := 0.
var finished := false

func pending(g) -> bool:
	return g.notes.has("rail_song") and not g.notes.has("table_echo")

func offer(g) -> bool:
	if not pending(g) or g.screen!="bridge_listen" or g.bridge_listen.song.index>=0:return false
	# An outing can leave Ma waiting at the wharf or behind the tea shop.
	# The home route is offered only while she is at the table.
	return g.local_spots.has("home") and g.mother_walk.location=="" and g.world.get("mother_walk",{}).is_empty()

func head_home(g) -> void:
	if not offer(g):return
	g.bridge_listen.leave(g)
	g.guide_target="home"
	g.guide_note=""
	g.chosen_spot=""
	g.show_minimap=true
	g.alert("回家，敲给娘听。",2.)
	if g.scene_walk.can_follow(g):g.scene_walk.toggle_pin(g)
	g.persist()

func beside(g,id:String) -> bool:
	return id=="mother" and g.room=="home" and g.screen=="walk" and pending(g)

func open(g) -> void:
	song.enter(g)
	if song.order.size()!=3:
		g.say("阿澄","还差一声。等我再去桥上听一回。")
		return
	var progress=g.world.get(KEY,0)
	step=progress if progress is int and progress in [1,2] else 0
	finished=false
	struck=false
	hover=-1
	hint="哪一声是你最先听见的？" if step==0 else "接着来。后来又听见什么了？"
	rest(g)
	g.greeting.clear()
	g.screen="table_echo"
	g.scene_walk.stop()
	g.moving=false

func rest(g) -> void:
	held=false
	playing=-1
	motion=-1
	phase=0.
	time=0.
	g.sound.stop()
	g.knocking.stop()

func leave(g) -> void:
	rest(g)
	if finished:g.say("阿芸","你爹以前哄你吃饭，也拿筷子这么敲。","我在灶边一听，就知道你俩又把柳桥搬回家了。")
	else:g.screen="walk"

func preview(g) -> void:
	if finished:return
	var active:=playing>=0
	rest(g)
	if not active:
		playing=0
		time=.15

func tick(g,dt:float) -> void:
	var delta:=minf(dt,.18)
	if phase>0.:
		phase=maxf(0.,phase-delta)
		if phase==0.:motion=-1
	if playing<0:return
	var id:=song.order[playing]
	var prior:=time
	time+=delta
	if prior<.24 and time>=.24:
		match id:
			Echo.WOOD:g.knocking.sound(0.,-7.)
			Echo.RING:g.play_foley(g.landing.METAL)
			Echo.WATER:g.play_foley(g.bridge_listen.TRICKLE)
	if id==Echo.WOOD and prior<.64 and time>=.64:g.knocking.sound(0.,-7.)
	if time>=Echo.LENGTH[id]:
		playing+=1
		time=0.
		if playing==3:playing=-1

func use(g,id:int) -> void:
	if finished or held:return
	if playing>=0:rest(g)
	if id<0 or id>=3:return
	motion=id
	phase=.95 if id==Echo.WATER else .36
	g.play_foley([LID,POUR,HIT][id])
	if id!=song.order[step]:
		struck=false
		hint=["这会儿该是铜环碰桩的声音。","还少一点流水声。","桥东那两下，是木头碰木头。"][song.order[step]]
		return
	if id==Echo.WOOD and not struck:
		struck=true
		hint="笃。还有一下呢？"
		return
	struck=false
	hint=SAY[id]
	step+=1
	if step==3:
		finished=true
		g.world.erase(KEY)
		g.fact("table_echo")
		hint="听出来了。你把整座柳桥都搬回家了！"
	else:g.world[KEY]=step
	g.persist()

func item(at:Vector2) -> int:
	for i in 3:
		if OBJECTS[i].has_point(at):return i
		if Rect2(OBJECTS[i].get_center().x-95,467,190,68).has_point(at):return i
	return -1

func pointer(g,event:InputEventMouse,at:Vector2) -> void:
	hand=at
	hover=item(at)
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:return
	if not event.pressed:
		if held:
			held=false
			if hover==Echo.WATER:use(g,Echo.WATER)
			elif hover==Echo.RING and at.distance_to(origin)<22.:use(g,Echo.RING)
		return
	if CLOSE.has_point(at):leave(g);return
	if PLAY.has_point(at):
		if finished:leave(g)
		else:preview(g)
		return
	if finished:
		if FINISH.has_point(at):leave(g)
		return
	if hover==Echo.RING and at.y<467:
		rest(g)
		origin=at
		held=true
	elif hover>=0:use(g,hover)

func key(g,k:Key) -> void:
	if k==KEY_ESCAPE:
		if held or playing>=0:rest(g)
		else:leave(g)
		return
	if finished:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:leave(g)
		return
	if k==KEY_R:preview(g)
	elif k in [KEY_1,KEY_2,KEY_3]:use(g,2-(k-KEY_1))
