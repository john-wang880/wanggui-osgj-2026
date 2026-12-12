extends RefCounted

const BODY:=preload("res://assets/lamp_body.tres")
static var BACK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/lamp_underneath.webp")
const BACK_CROP:=Rect2(84,95,1504,846)
const BODY_BOX:=Rect2(375,38,210,345)
const CLOSE:=Rect2(822,19,116,36)
const MATCH_PAPER:=Rect2(664,17,145,36)
const TURN_DISTANCE:=115.0
const SPOTS:=[Vector2(190,110),Vector2(306,271),Vector2(721,239)]
const RADII:=[23.0,46.0,42.0]
const MARKS:=["压边的铆钉","补片上的凹痕","斜过灯底的擦痕"]

var crescent := preload("res://lamp_crescent.gd").new()
var turned:=false
var dragging:=false
var start_y:=0.0
var tilt:=0.0
var focus:=-1
var feedback:=""

func open(g)->void:
	crescent.reset()
	turned=false
	dragging=false
	tilt=0
	focus=-1
	feedback=""
	g.screen="lamp_marks"

func release_grip()->void:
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
	tilt=1
	focus=0 if keyboard else -1
	feedback=""
	g.play_foley(g.landing.METAL)

func spot_at(at:Vector2)->int:
	if Geometry2D.get_closest_point_to_segment(at,Vector2(673,311),Vector2(763,174)).distance_to(at)<17:return 2
	for i in SPOTS.size():
		if at.distance_squared_to(SPOTS[i])<=RADII[i]*RADII[i]:return i
	return -1

func examine(g,index:int)->void:
	focus=index
	match index:
		0:feedback="圆钉压得平整，是用来收边的。"
		2:feedback="几道划痕笔直又浅，是灯底蹭过石头留下的。"
		1:
			g.world.identified=true
			g.fact("owner")
			g.last_action="dent"
			g.say("阿澄","月牙往左歪了一点。那天锤子滑了，爹还说，歪了才认得出是咱家的。","是爹的灯。可他人呢？")
			g.persist()

func pointer(g,event:InputEventMouse,at:Vector2)->bool:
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
		elif turned:
			var i:=spot_at(at)
			if crescent.COPPER.has_point(at):
				crescent.start(self,at)
				return true
			if i<0:return false
			examine(g,i)
		elif BODY_BOX.grow(8).has_point(at):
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
	if not turned: return
	if down and not crescent.active():
		crescent.start(self,crescent.Paper.PATCH+crescent.Paper.DENT[0],true)
	elif not down and crescent.keyboard:
		crescent.finish(g,self)

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if crescent.active(): return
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
	var page:=Rect2(0,0,960,540)
	if turned:
		view.draw_texture_rect_region(BACK,page,BACK_CROP)
	else:
		view.draw_texture_rect(g.landing.WATER,page,false)
		view.draw_rect(page,Color("#172722ad"))
		var body:=BODY_BOX
		body.position.y+=tilt*117
		body.size.y*=1.0-.55*tilt
		body=body.grow_individual(tilt*39,0,tilt*39,0)
		view.draw_texture_rect(BODY,body,false)
		if g.world.get("lit",false):view.draw_circle(body.position+body.size*Vector2(.552,.657),3,Color("#edaf61"),true,-1,true)
		if tilt>.45:view.draw_texture_rect_region(BACK,page,BACK_CROP,Color(1,1,1,smoothstep(.45,1,tilt)))
	view.Hud.Ink.wash(view,Vector2(79,15),Vector2(232,78),.92)
	view.label_text(Vector2(30,48),"灯底的印子",27,view.CREAM,true)
	view.Hud.tag(view,CLOSE)
	view.center(CLOSE.get_center()+Vector2(0,6),"收起　Esc",15,view.CREAM)
	if turned and g.world.get("lamp_pattern",false):g.testimony.button(view,MATCH_PAPER,"R　拿纸样比对")
	if turned and focus==1: crescent.draw(view)
	if turned and focus>=0 and not crescent.active():
		var at:Vector2=SPOTS[focus]
		var radius:float=RADII[focus]
		for angle:float in [-2.7,.44]:
			view.draw_arc(at,radius,angle,angle+.74,12,Color("#26322be6"),4,true)
			view.draw_arc(at,radius,angle,angle+.74,12,Color("#f1d29c"),1.6,true)
		var pos:=at+Vector2(radius+8,-24)
		var width:float=view.SANS.get_string_size(MARKS[focus],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+20
		view.Hud.tag(view,Rect2(pos,Vector2(width,28)),true)
		view.label_text(pos+Vector2(10,19),MARKS[focus],16,view.CREAM)
	view.Hud.Ink.wash(view,Vector2(348,535),Vector2(805,135),.98)
	var words:=feedback
	if crescent.active(): words="沿着铜片上的月牙，从一头摸到另一头。"
	elif words=="":words="那一锤滑了，打出弯弯的一道。我还记得。" if turned else "我替爹补过一盏这样的灯。翻过来看看。"
	view.label_text(Vector2(34,470),words,23,view.CREAM,true)
	view.Hud.underline(view,Vector2(41,485),226)
	var help:="沿着凹痕拖动，或按住 Z 描下　　·　　← → 换一处　 E 细看" if turned else "按住灯身往下翻　　·　　E 翻面"
	view.label_text(Vector2(35,513),help,16,view.MINT)
