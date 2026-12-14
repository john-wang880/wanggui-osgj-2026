extends RefCounted

# Keep a short phrase on this title visit only. Its rhythm belongs to the
# hand that played it, never to the notebook or a chapter on the stone path.
const Ink:=preload("res://glance_ink.gd")
const Stones:=preload("res://slab_steps.gd")
const PLAY:=Rect2(26,330,158,40)
const PATH:=Rect2(26,376,163,40)
const PAVING:=[Vector2(210,389),Vector2(249,364),Vector2(258,343),Vector2(292,326),Vector2(307,308)]
const SEED:="tea_prints"
const LIMIT:=5
var phrase:Array[Vector2]=[]
var lit:=0
var next:=-1
var due:=0.

func clear()->void:
	next=-1
	lit=0
	phrase.clear()

func add(g,i:int)->void:
	var before:=lit
	next=-1
	lit|=1<<i
	if phrase.size()>=LIMIT:phrase.pop_front()
	phrase.append(Vector2(i,g.dusk_lamp.age))
	if lit!=before:g.renderer.queue_redraw()

func ready_path()->bool:
	return Stones.count(lit)>=3

func follow(g,n)->void:
	if not ready_path():return
	n.close(g)
	g.Samples.browse(g)
	g.focus=g.Samples.SEEDS.find(SEED)
	g.Samples.change_start(g)
	g.play_foley(preload("res://assets/water_dip.wav"))

func play(g,n)->void:
	if phrase.is_empty():return
	n.stroke=false
	next=0
	due=0.
	advance(g,n,0.)

func advance(g,n,dt:float)->void:
	if next<0:return
	due-=dt
	if due>0.:return
	var beat:=phrase[next]
	n.ring(g,int(beat.x))
	next+=1
	if next==phrase.size():
		next=-1
	else:
		# Separate notes caught in one frame and shorten long silences.
		due+=clampf(phrase[next].y-beat.y,.14,1.6)

func press(g,n,p:Vector2)->bool:
	if not phrase.is_empty() and PLAY.has_point(p):
		play(g,n)
		return true
	if ready_path():
		if PATH.has_point(p):
			follow(g,n)
			return true
		for i in PAVING.size():
			if lit&(1<<i) and p.distance_to(PAVING[i])<19.:
				follow(g,n)
				return true
	return false

func shore(v)->void:
	if phrase.is_empty():return
	Ink.action(v,PLAY,"R","再听一遍",false,Ink.GREEN)
	if ready_path():Ink.action(v,PATH,"T","去石板路",false,Ink.HONEY)

func draw(lamp,n)->void:
	for i in PAVING.size():
		if not lit&(1<<i):continue
		var at:Vector2=PAVING[i]
		var t:float=lamp.age-n.struck[i]
		var phase:=maxf(0.,1.-t/1.3)
		if phase>0.:
			var start:Vector2=n.PADS[i]
			var u:=clampf(t/.57,0.,1.)
			if u<1.:
				for j in 4:
					var f:=maxf(0.,u-.039*j)
					var p:=start.lerp(at,f)-Vector2(0.,sin(f*PI)*62.)
					lamp.halo(lamp,p,Vector2(20,20),.85-.17*j)
					lamp.draw_circle(p,2.-j*.45,Ink.HONEY,true,-1,true)
			else:lamp.ring(at,10.+(t-.57)*32.,phase,Ink.HONEY)
		var size_:float=lerpf(.94,.64,i/4.)
		lamp.halo(lamp,at,Vector2(52,40)*size_,.22+.5*phase)
		Stones.bloom(lamp,at,size_*(1.+phase*.33))
