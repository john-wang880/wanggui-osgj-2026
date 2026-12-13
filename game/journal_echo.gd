extends RefCounted

# These are remembered sounds, never a live strike at the foot of the bridge.
const HEAR:=Rect2(337,286,151,41)
const SEPIA:=Color("#654833")
const RUBY:=Color("#a43b20")
const LINE:=Rect2(488,286,340,41)
# Peak levels from 16 equal windows of knock.wav, normalized to the attack.
const STRIKE:=[1.,.512,.308,.216,.13,.079,.049,.032,.02,.014,.008,.005,.003,.002,.001,.001]
const GAP:=.40
const END:=1.56
var age:=-1.
var note:=""
var beats:=0
var holding:=false
var mouse_down:=false
const AGAIN:=Rect2(89,243,348,60)
const PRESS:=Rect2(508,243,344,60)

func comparison(g)->bool:
	if g.screen!="journal" or g.journal_page!=0 or g.pair_index<0:return false
	var pairs:Array=g.Notebook.related(g.notes,g.current_note())
	if g.pair_index>=pairs.size():return false
	return pairs[g.pair_index][1]=="plank" and pairs[g.pair_index][0] in ["bridge","two_knocks"]

func press(g,down:bool,mouse:bool)->void:
	if down:
		if holding:return
		stop(g)
		holding=true
		mouse_down=mouse
		g.play_foley(g.bridge_listen.TRICKLE)
		g.renderer.queue_redraw()
	elif holding and mouse==mouse_down:
		stop(g)
		play(g)

func control(g,e:InputEvent)->bool:
	if g.pair_index<0:return false
	if e is InputEventKey and KEY_SPACE in [e.keycode,e.physical_keycode]:
		if not comparison(g):return false
		if not e.echo:press(g,e.pressed,false)
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not comparison(g):return false
		if not e.pressed and holding and mouse_down:
			press(g,false,true)
			return true
		var p:Vector2=g.renderer.make_input_local(e).position
		if e.pressed and PRESS.has_point(p):
			press(g,true,true)
			return true
		if e.pressed and AGAIN.has_point(p):
			play(g)
			return true
	return false

func entry(g)->bool:
	return g.screen=="journal" and g.journal_page==0 and g.pair_index<0 and not g.reading_hint \
		and g.current_note() in ["bridge","two_knocks","rail_pair","plank"]

func stop(g)->void:
	if age<0. and not holding:return
	if holding:g.sound.stop()
	holding=false;mouse_down=false
	age=-1.
	note=""
	g.knocking.stop()
	g.renderer.queue_redraw()

func play(g)->void:
	if holding or not (entry(g) or comparison(g)):return
	note=g.current_note()
	age=0.;beats=1
	g.knocking.sound(-.06,-10.)
	g.renderer.queue_redraw()

func tick(g,dt:float)->void:
	if not (entry(g) or comparison(g)) or g.current_note()!=note:
		stop(g)
		return
	age+=dt
	if age>=END:
		stop(g)
		return
	if age>=GAP and beats==1:
		beats=2
		g.knocking.sound(.06,-9.)
	g.renderer.queue_redraw()

func spread(v,g)->void:
	v.journal_label(Vector2(100,279),"L   再听两声",16,SEPIA,true)
	v.journal_label(Vector2(515,279),"松开，再听" if holding else "按住空格压木片",16,RUBY if holding else SEPIA,true)
	draw(v,Vector2(232,273),177.)
	var at:=Vector2(748,279 if holding else 267)
	v.draw_set_transform(at,0. if holding else -.08)
	v.draw_texture_rect(g.bridge_trial.WOOD,Rect2(-71,-7,142,20),false,Color("#664e3573"))
	v.draw_texture_rect(g.bridge_trial.WOOD,Rect2(-72,-12,144,20),false,Color("#9a663e" if holding else "#f2dcad"))
	v.draw_set_transform(Vector2.ZERO)
	if holding:
		for i in 3:
			var left:=Vector2(684+i*19,262-i*5)
			v.draw_line(left,left+Vector2(97-i*16,0),Color("#52736f9c"),1.,true)

func draw(v,base:=Vector2(511,307),span:=282.)->void:
	v.draw_line(base-Vector2(15,0),base+Vector2(span+15,0),Color(SEPIA,.34),1.,true)
	var scale_x:=span/END
	for i in 2:
		var t:=age-i*GAP
		var tint:=Color(SEPIA,.18) if holding else (RUBY if t>=0. else SEPIA)
		var center:=base+Vector2(i*GAP*scale_x,0)
		for j in STRIKE.size():
			var h:=16.*pow(STRIKE[j],.38)
			var p:=center+Vector2(j*.22*scale_x/STRIKE.size(),0)
			v.draw_line(p-Vector2(0,h),p+Vector2(0,h*.87),Color(tint,.86),1.6,true)
		if t>=0. and t<.6:
			v.draw_arc(center,6.+25.*t,0.,TAU,36,Color(RUBY,1.-t/.6),1.4,true)
	if age>=0.:
		var tip:=base+Vector2(age*scale_x,0)
		v.draw_line(base,tip,Color(RUBY,.72),1.45,true)
		v.draw_circle(tip,3.,RUBY,true,-1,true)
