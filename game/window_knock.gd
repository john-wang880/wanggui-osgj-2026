extends RefCounted

static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tea_knock_window.webp")
const TAP:=preload("res://assets/tea_wood_tap.wav")
const LID:=preload("res://assets/tea_lid_answer.wav")
const PHRASE:="我听见两下响"
const WOOD:=Rect2(194,292,356,107)
const TEACUP:=Rect2(831,234,100,91)
const PILE:=Rect2(746,60,119,189)
const REPLAY:=Rect2(660,499,121,31)
const CHANGE:=Rect2(794,499,139,31)
const EXIT:=Rect2(819,15,116,37)
const MAX_GAP:=1.85
var taps:Array[float]=[]
var echoes:Array[float]=[]
var clock:=0.
var spot:=Vector2.ZERO
var glow:=0.
var sounding:=-1
var ring:=0.
var reply_at:=-1.
var record_new:=true
var paused:=false
var words:=""

func state(g)->Dictionary:return g.world.get("tea_knock",{})
func agreed(g)->bool:return state(g).has("gaps")

func original(g)->bool:
	return g.screen=="talk" and g.room=="tea" and g.source=="teaman" and g.speaker=="茶伯" and not g.lines.is_empty() and str(g.lines[0]).contains(PHRASE)

func boxes(v,g)->Array[Rect2]:
	if not original(g):return []
	return g.Conversation.phrase_boxes(v,v.speech_rect(),g.lines[0],PHRASE)

func ink(v,g)->void:
	for r in boxes(v,g):v.draw_line(Vector2(r.position.x,r.end.y-2),r.end-Vector2(1,3),Color("#ac6449"),1.6,true)

func point(v,g,at:Vector2)->bool:
	for r in boxes(v,g):
		if r.has_point(at):open(g);return true
	return false

func menu(g,id:String)->void:
	if id!="teaman" or g.room!="tea" or not g.notes.has("tea"):return
	g.options.append(["再到窗边听听先约的三下" if agreed(g) else "和茶伯约个敲声，去桥脚试试","windowknock:desk"])
	if agreed(g):g.options.append(["问茶伯刚才从桥脚听见什么","windowknock:report"])

func quiet()->void:
	taps.clear();echoes.clear();reply_at=-1;glow=0;ring=0

func open(g)->void:
	g.scene_walk.stop();g.screen="window_knock";quiet();clock=0;record_new=not agreed(g)
	words="你敲三下，快慢由你。我记着。到桥脚照样敲，我就用盏盖答你。" if record_new else "敲木梆可以重听原先的间隔。要另约三下，先换个敲法。"

func bridge(g)->void:
	quiet();clock=0
	if agreed(g):words="从桩身敲给茶伯听。三下快慢，照你们先前约的来。"

func replay(g)->void:
	if not agreed(g):return
	taps.clear();echoes.clear()
	var gaps:Array=state(g).gaps
	var first:=clock+.12
	echoes.assign([first,first+float(gaps[0]),first+float(gaps[0])+float(gaps[1])])
	words="听原先约好的间隔。"

func change()->void:
	quiet();record_new=true;words="在木梆上另敲三下，敲完才换约。"

func pattern(gaps:Array)->String:
	if gaps[1]>gaps[0]*1.4:return "前两下挨得近，第三下等了一会儿"
	if gaps[0]>gaps[1]*1.4:return "先隔一会儿，后两下挨得紧"
	return "三下之间，隔得差不多"

func same(a:Array,b:Array)->bool:
	var total_a:=float(a[0])+float(a[1]);var total_b:=float(b[0])+float(b[1])
	var speed:=total_b/total_a
	return speed>=.55 and speed<=1.75 and absf(float(a[0])/total_a-float(b[0])/total_b)<.115

func hit(g,at:Vector2)->void:
	if paused:return
	var at_desk:bool=g.screen=="window_knock"
	if at_desk and not record_new:replay(g);return
	if not at_desk and not agreed(g):return
	if not echoes.is_empty() or reply_at>=0:return
	if not taps.is_empty() and clock-taps[-1]<.125:return
	if not taps.is_empty() and clock-taps[-1]>MAX_GAP:taps.clear()
	sounding=taps.size();taps.append(clock);spot=at;glow=.3
	g.play_foley(TAP if at_desk else preload("res://assets/knock.wav"))
	if taps.size()<3:
		words="笃。" if taps.size()==1 else "再一声。"
		return
	var intervals:=[taps[1]-taps[0],taps[2]-taps[1]];taps.clear()
	if at_desk:
		g.world["tea_knock"]={"gaps":intervals};record_new=false
		g.fact("window_pact");replay(g)
		words="茶伯在木梆上照样敲了一遍。到桥脚，点木桩把这三下送回来。"
	else:
		var w:=state(g);w["last"]=intervals;w["count"]=3
		w["heard"]=same(w.gaps,intervals)
		if w.heard:
			reply_at=clock+.56;words="我放下手，等茶铺那一边。"
		else:words="窗那头没应。再想想三下之间隔了多久。"
	g.persist()

func advance(g,dt:float)->void:
	if paused or g.screen not in ["window_knock","bridge_trial"]:return
	if g.screen=="bridge_trial" and not agreed(g):return
	clock+=dt;glow=maxf(0.,glow-dt);ring=maxf(0.,ring-dt)
	while not echoes.is_empty() and clock>=echoes[0]:
		sounding=3-echoes.size();echoes.pop_front();g.play_foley(TAP);glow=.28;spot=WOOD.get_center() if g.screen=="window_knock" else PILE.get_center()
	if not taps.is_empty() and clock-taps[-1]>MAX_GAP:
		if g.screen=="bridge_trial":
			state(g)["count"]=taps.size();state(g)["heard"]=false;state(g).erase("last");g.persist()
		taps.clear();words="前面那几下已经散了。下一声从头算。"
	if reply_at>=0 and clock>=reply_at:
		reply_at=-1;ring=.92;words="叮——茶铺的盏盖碰了一下。茶伯应我了。";g.play_foley(LID)
		g.fact("window_answer");g.persist()
	g.renderer.queue_redraw()

func report(g)->void:
	var w:=state(g)
	if not agreed(g):return
	if w.get("heard",false):
		g.fact("window_heard")
		g.say("茶伯","是你。"+pattern(w.gaps)+"。"+("那一声叮，是我用盏盖应的。" if g.notes.has("window_answer") else "我也在窗边碰了一下盏盖。"),"我从这儿认得敲声的快慢。昨晚我也只听见响，没看见敲的人。");g.persist()
	elif w.has("last"):
		g.say("茶伯","我听见"+pattern(w.last)+"。咱们原先约的，是"+pattern(w.gaps)+"。听着不一样，我就没应。")
	elif w.get("count",0)>0:
		g.say("茶伯","只听见了%s，后面静了。我还在这儿等你约的三下。"%("一下" if w.count==1 else "两下"))
	else:g.say("茶伯","我把盏盖留在手边呢。听见约好的三下，我就碰一下盖子。")

func pointer(g,e:InputEventMouse,at:Vector2)->bool:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed:return false
	if g.screen=="bridge_trial":
		if agreed(g) and PILE.has_point(at):hit(g,at);return true
		return false
	if EXIT.has_point(at):quiet();g.screen="walk";return true
	if g.tea_sight.DESK_GLASS.has_point(at):g.tea_sight.open(g,"window_knock");return true
	if WOOD.has_point(at):hit(g,at);return true
	if agreed(g) and (REPLAY.has_point(at) or TEACUP.has_point(at)):replay(g);return true
	if agreed(g) and CHANGE.has_point(at):change();return true
	return false

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:quiet();g.screen="walk"
	elif k in [KEY_SPACE,KEY_E,KEY_ENTER]:hit(g,WOOD.get_center())
	elif k==KEY_F:g.tea_sight.open(g,"window_knock")
	elif k==KEY_C:replay(g)
	elif k==KEY_R and agreed(g):change()

func waves(v,at:Vector2,progress:float,color:Color)->void:
	var p:=1.-progress
	v.draw_set_transform(at,-.06,Vector2(1,.43))
	for i in 2:v.draw_arc(Vector2.ZERO,7+18*p+i*6,-2.9,-.1,20,Color(color,progress),1.5,true)
	v.draw_set_transform(Vector2.ZERO)

func chalk(v,g)->void:
	if record_new and taps.is_empty():return
	var positions:Array[float]=[0.]
	if record_new:
		for i in range(1,taps.size()):positions.append((taps[i]-taps[0])/2.8)
	else:
		var gaps:Array=state(g).gaps
		positions.append(float(gaps[0])/(float(gaps[0])+float(gaps[1])));positions.append(1.)
	for i in positions.size():
		var foot:=Vector2(251.+positions[i]*216.,378.-positions[i]*3.)
		var tint:=Color("#ebdbb4") if i==sounding and glow>0 else Color("#d6c4a1ab")
		v.draw_line(foot+Vector2(-2,-7),foot+Vector2(1,2),tint,2.,true)
		v.draw_line(foot+Vector2(1,-5),foot+Vector2(2,1),Color(tint,.4),.8,true)

func draw(v,g)->void:
	v.draw_texture_rect(DESK,Rect2(0,0,960,540),false);chalk(v,g)
	v.rect(278,135,119,28,Color("#293a30da"));v.label_text(Vector2(289,155),"F　推窗看水",14,v.CREAM)
	if glow>0:waves(v,spot,glow/.3,Color("#fff0be"))
	v.draw_rect(EXIT,Color("#2a4038ed"));v.center(EXIT.get_center()+Vector2(0,5),"Esc　离桌",15,v.CREAM)
	v.rect(0,470,960,70,Color("#293b33f0"))
	v.label_text(Vector2(23,497),words,16,v.CREAM)
	v.label_text(Vector2(23,522),"点木梆或按空格敲　·　第 %d 下"%mini(taps.size()+1,3) if record_new else "点木梆或按 C 听原来的三下　·　去柳桥东头找拍水的木片",14,v.DIM)
	if agreed(g):
		for i in 2:
			var b:Rect2=[REPLAY,CHANGE][i];v.draw_rect(b,Color("#536354eb"))
			v.center(b.get_center()+Vector2(0,5),["C　重听","R　换个敲法"][i],15,v.CREAM)

func draw_bridge(v,g)->void:
	if not agreed(g):return
	v.draw_rect(Rect2(19,16,306,37),Color("#2b4035eb"))
	v.label_text(Vector2(32,41),"Z　敲桥脚木桩　　C　重听茶铺的约声",15,v.CREAM)
	if glow>0:waves(v,spot,glow/.3,Color("#fff0be"))
	if ring>0:
		waves(v,Vector2(918,137),ring/.92,Color("#f7e7bb"))
		v.center(Vector2(911,118),"叮",20,v.CREAM,true)
	if not words.is_empty():
		v.draw_rect(Rect2(0,432,960,58),Color("#25382ff5"));v.label_text(Vector2(32,470),words,19,v.CREAM,true)
