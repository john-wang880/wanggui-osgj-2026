extends RefCounted

const Portrait := preload("res://lamp_turn.gd")
const BODY:=preload("res://assets/lamp_body.tres")
static var BACK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/lamp_underneath.webp")
const BACK_CROP:=Rect2(84,95,1504,846)
const BODY_BOX:=Rect2(375,38,210,345)
const CLOSE:=Rect2(822,19,116,36)
const MATCH_PAPER:=Rect2(664,17,145,36)
const TURN_DISTANCE:=115.0
const ROLL_SECONDS:=.46
const SPOTS:=[Vector2(190,110),Vector2(306,271),Vector2(721,239)]
const RADII:=[23.0,46.0,42.0]
const MARKS:=["压边的铆钉","补片上的凹痕","斜过灯底的擦痕"]

var pair:=preload("res://paired_crescent.gd").new()
var crescent := preload("res://lamp_crescent.gd").new()
var turned:=false
var dragging:=false
var start_y:=0.0
var tilt:=0.0
var focus:=-1
var feedback:=""

func open(g)->void:
	pair.close()
	crescent.reset()
	turned=false
	dragging=false
	tilt=0
	focus=-1
	feedback=""
	g.screen="lamp_marks"

func release_grip()->void:
	pair.reset()
	if turned:tilt=1.
	crescent.reset()
	if dragging:
		dragging=false
		tilt=0

func close(g)->void:
	crescent.reset()
	dragging=false
	g.choices("lamp_detail")

func flip(g,keyboard:bool)->void:
	turned=true
	dragging=false
	tilt=0. if keyboard else 1.
	focus=0 if keyboard else -1
	feedback=""
	g.play_foley(g.landing.METAL)

# Confirm the turn on the input frame. The image can catch up or skip
# straight to the underside if a second deliberate input follows.
func rolling()->bool:return turned and tilt<1.

func tick(g,dt:float)->void:
	if pair.open:
		if pair.age>=0.:
			pair.tick(g,self,dt)
			g.renderer.queue_redraw()
		return
	if rolling():
		tilt=minf(1.,tilt+minf(dt,.086)/ROLL_SECONDS)
	elif crescent.keyboard:
		crescent.tick(g,self,dt)
	elif crescent.glint>=0.:
		crescent.shine(dt)
	else:return
	g.renderer.queue_redraw()

func spot_at(at:Vector2)->int:
	if Geometry2D.get_closest_point_to_segment(at,Vector2(673,311),Vector2(763,174)).distance_to(at)<17:return 2
	for i in SPOTS.size():
		if at.distance_squared_to(SPOTS[i])<=RADII[i]*RADII[i]:return i
	return -1

func examine(g,index:int)->void:
	crescent.glint=-1.
	focus=index
	match index:
		0:feedback="圆钉压得平整，是用来收边的。"
		2:feedback="几道划痕笔直又浅，是灯底蹭过石头留下的。"
		1:
			g.world.identified=true
			g.fact("owner")
			g.last_action="dent"
			var thought:="月牙往左歪了一点。那天锤子滑了，爹还说，歪了才认得出是咱家的。"
			if pair.found:thought="我和娘的指尖碰到了一起。就是这儿。那天锤子滑了，爹偏说歪点才好认。"
			g.say("阿澄",thought,"是爹的灯。可他人呢？")
			g.persist()

func pointer(g,event:InputEventMouse,at:Vector2)->bool:
	if pair.open:return pair.pointer(g,self,event,at)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and pair.ready(g,self) and pair.INVITE.has_point(at):
		pair.invite(self)
		return true
	if rolling():
		if not event is InputEventMouseButton or not event.pressed:return false
		tilt=1.
		g.renderer.queue_redraw()
	if crescent.active():
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
			crescent.reset()
		elif not crescent.keyboard:
			if event is InputEventMouseMotion: crescent.move(at)
			elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
				crescent.move(at)
				crescent.finish(g,self)
		return true
	if event is InputEventMouseMotion:
		if dragging:
			tilt=clampf((at.y-start_y)/TURN_DISTANCE,0,1)
		elif turned:
			var hover:=spot_at(at)
			if focus==hover:return false
			focus=hover
		else:return false
		return true
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:return false
	if event.pressed:
		if turned and g.world.get("lamp_pattern",false) and MATCH_PAPER.has_point(at):g.repair_drawer.compare(g,"lamp_marks")
		elif CLOSE.has_point(at):close(g)
		elif turned and Portrait.FLIP.has_point(at):key(g,KEY_E)
		elif turned:
			var i:=spot_at(at)
			if crescent.COPPER.has_point(at):
				crescent.start(self,at)
				return true
			if i<0:return false
			examine(g,i)
		elif Portrait.FLIP.has_point(at) or Portrait.DOWN.has_point(at):flip(g,true)
		elif BODY_BOX.grow(10).has_point(at):
			start_y=at.y
			dragging=true
			feedback=""
		else:return false
	elif dragging:
		tilt=clampf((at.y-start_y)/TURN_DISTANCE,0,1)
		dragging=false
		if tilt>=.8:flip(g,false)
		else:
			tilt=0
			feedback="灯身落回了掌心。托住它，再往自己跟前翻些。"
	else:return false
	return true

func trace_key(g, down: bool)->void:
	if pair.open:pair.keyboard(g,self,down);return
	if not turned: return
	if down and not crescent.active():
		tilt=1.
		crescent.start(self,crescent.Paper.PATCH+crescent.Paper.DENT[0],true)
	elif not down and crescent.keyboard:
		crescent.finish(g,self)

func key(g,k:Key)->void:
	if pair.open:pair.key(k);return
	if k==KEY_U and pair.ready(g,self):pair.invite(self);return
	if k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if crescent.active(): return
	if rolling() and k in [KEY_A,KEY_D,KEY_RIGHT,KEY_LEFT,KEY_R,KEY_E,KEY_ENTER,KEY_SPACE]:tilt=1.
	if turned and k==KEY_R and g.world.get("lamp_pattern",false):g.repair_drawer.compare(g,"lamp_marks");return
	if not turned:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_DOWN]:flip(g,true)
		return
	match k:
		KEY_A,KEY_LEFT:focus=posmod(focus-1,SPOTS.size()) if focus>=0 else SPOTS.size()-1
		KEY_D,KEY_RIGHT:focus=posmod(focus+1,SPOTS.size())
		KEY_E,KEY_ENTER,KEY_SPACE:
			if focus>=0:examine(g,focus)
			else:focus=0

func draw(view,g)->void:
	Portrait.draw(view,g,self)
