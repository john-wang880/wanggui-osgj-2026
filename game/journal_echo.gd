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

func entry(g)->bool:
	return g.screen=="journal" and g.journal_page==0 and g.pair_index<0 and not g.reading_hint \
		and g.current_note() in ["two_knocks","rail_pair","plank"]

func stop(g)->void:
	if age<0.:return
	age=-1.
	note=""
	g.knocking.stop()
	g.renderer.queue_redraw()

func play(g)->void:
	if not entry(g):return
	note=g.current_note()
	age=0.;beats=1
	g.knocking.sound(-.06,-10.)
	g.renderer.queue_redraw()

func tick(g,dt:float)->void:
	if not entry(g) or g.current_note()!=note:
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

func draw(v)->void:
	var base:=Vector2(511,307)
	v.draw_line(base-Vector2(15,0),base+Vector2(304,0),Color(SEPIA,.34),1.,true)
	var scale_x:=282./END
	for i in 2:
		var t:=age-i*GAP
		var tint:=RUBY if t>=0. else SEPIA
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
