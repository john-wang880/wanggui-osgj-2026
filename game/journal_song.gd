extends RefCounted

const Song:=preload("res://slab_steps.gd")
const HEAR:=Rect2(334,324,148,40)
const CHANNEL_PAGES:=["water","float_mouth","float_sketch_begin","float_west","sieve_mark","float_sketch_filed"]
const STRIP:=Rect2(334,326,294,40)
const BACK:=Rect2(522,375,163,38)
var source:=""
const KEYS:=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]
var age:=-1.
var pulse:=0.
var lit:=-1
var next:=0
var score:=[]

func entry(g)->bool:
	return g.screen=="journal" and g.journal_page==0 and not g.reading_hint and g.pair_index<0 and g.current_note()==Song.NOTE

func linked(g)->bool:
	return g.screen=="journal" and g.journal_page==0 and not g.reading_hint and g.pair_index<0 \
		and g.current_note() in CHANNEL_PAGES and g.notes.has(Song.NOTE) and int(g.world.get(Song.SONG,0))!=0

func can_return(g)->bool:
	return entry(g) and source in CHANNEL_PAGES and g.notes.has(source)

func follow(g)->void:
	source=g.current_note()
	g.note_scroll=g.notes.size()-1-g.notes.find(Song.NOTE)
	play(g)

func return_to_page(g)->void:
	g.note_scroll=g.notes.size()-1-g.notes.find(source)
	source=""

func draw_strip(v,g,hot:bool)->void:
	var marks:=int(g.world.get(Song.SONG,0))
	for i in 5:
		var p:=Vector2(498+27*i,352-3*i)
		var ink:=Color("#fbe6af") if hot else Color("#3b594b")
		if marks&(1<<i):
			if not hot:v.draw_texture_rect(g.piling.PAPER,Rect2(p-Vector2(11,9),Vector2(22,18)),false,ink)
			Song.bloom(v,p,.94)
		else:v.draw_arc(p,4.,0.,TAU,16,ink,1.3,true)

func box(i:int)->Rect2:
	return Rect2(493+68*i,320,64,45)

func stop(g)->void:
	if age<0 and lit<0:return
	age=-1.;lit=-1;pulse=0.
	score.clear()
	g.skipping.bells.sound.stop()
	g.renderer.queue_redraw()

func strike(g,i:int)->void:
	lit=i;pulse=.42
	g.skipping.bells.chime(Song.SCALE[i],-12.)
	g.renderer.queue_redraw()

# Older notebooks remember only which stones rang. Fill in their timing
# from the water's path, keeping the pauses where a step was missed.
func read_score(g)->Array:
	var music:=[]
	var best:=int(g.world.get(Song.SONG,0))
	var recorded:Array=g.world.get(Song.TEMPO,[])
	for i in 5:
		if not best&(1<<i):continue
		var when:=Song.Seams.time_at(i)
		if i<recorded.size() and absf(float(recorded[i])-when)<=.74:when=float(recorded[i])
		music.append([when,i])
	music.sort()
	if not music.is_empty():
		var first:float=music[0][0]
		for beat in music:beat[0]-=first
	return music

func play(g)->void:
	var playing:=age>=0.
	stop(g)
	if playing:return
	score=read_score(g)
	if score.is_empty():return
	next=0;age=0.
	tick(g,0.)

func tick(g,dt:float)->void:
	if not entry(g):
		stop(g)
		return
	if pulse>0.:
		pulse=maxf(0.,pulse-dt)
		if pulse==0.:lit=-1
		g.renderer.queue_redraw()
	if age<0.:return
	age+=dt
	if next<score.size() and age>=score[next][0]:
		strike(g,score[next][1])
		next+=1
	if next==score.size() and pulse<=0.:
		age=-1.
		score.clear()
		g.renderer.queue_redraw()

func draw(v,g,hover:Rect2)->void:
	var best:=int(g.world.get(Song.SONG,0))
	var stroke:=Color("#395850")
	for i in 5:
		var p:=box(i).get_center()
		var bright:=i==lit or box(i)==hover
		var engraved:=Color("#9d4730") if bright else stroke
		if i<4:v.draw_line(p+Vector2(20,2),p+Vector2(48,2),Color("#5a5d415e"),1.,true)
		if bright:
			var r:=21.+(1.-pulse/.42)*10. if i==lit else 23.
			v.draw_arc(p,r,.16,2.98,21,Color(engraved,.64),1.4,true)
		var fill:=Color("#984329") if bright else (stroke if best&(1<<i) else Color("#506c6044"))
		v.draw_texture_rect(g.piling.PAPER,Rect2(p-Vector2(22,14),Vector2(44,30)),false,fill)
		v.center(p+Vector2(0,6),str(i+1),17,Color("#fff3cd") if bright or best&(1<<i) else stroke,true)
		if best&(1<<i):Song.bloom(v,p+Vector2(16,-10),.95)
