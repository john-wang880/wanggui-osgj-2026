extends RefCounted

const ITEM := "沈娘的两段缆绳"
const ENTRY := Rect2(240,18,150,36)
const CLOSE := Rect2(817,18,118,36)
const LEFT := 272.
const RIGHT := 675.
const COILS := [Vector2(113,401),Vector2(301,401)]
const RUSTLE := preload("res://assets/paper_rustle.wav")
static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_outstretched_hand.webp")

var sample := 0
var row := 0
var x := LEFT
var seated := false
var grip := false
var move_dir := 0
var hand := Vector2.ZERO
var back := "walk"
var words := ""

func menu(g,id:String)->void:
	if id!="boatwoman" or g.room!="street":return
	if not g.world.get("piling_lines_lent",false):
		g.options.append(["再借一下那两段缆绳" if g.notes.has("piling_lines_owner") else "借两段缆绳，去空桩试一试","lines:lend"])
	elif g.notes.has("piling_lines_fit"):
		g.options.append(["问沈娘哪条船用下头的粗缆","lines:owner"])
		if g.notes.has("piling_lines_owner"):g.options.append(["把两段缆绳还给沈娘","lines:return"])

func lend(g)->void:
	if not g.world.get("piling_lines_lent",false):
		g.world["piling_lines_lent"]=true
		g.say("沈娘","一粗一细，你拿着。就在下头石阶的空桩上比。短头先搁到槽里，贴着木头抿过去，再拉拉看。")
	g.persist()

func give_back(g)->void:
	g.world.erase("piling_lines_lent")
	if g.active=="piling_lines":g.active="hands"
	g.say("沈娘","都试过啦？搁这儿吧，我盘起来。下回用得着，再来拿。")
	g.persist()

func identify(g)->void:
	g.fact("piling_lines_owner")
	var reply:="你再看看旁边水里，有没有他船上的东西。" if not g.world.lamp else "看这槽吃进去多深。系了这么多年，木头也记住它了。"
	g.say("沈娘","你试的细绳，是我划子上换下来的。你爹那只船吃水深，得用底下那道粗缆。",reply)
	g.persist()

func known(g)->int:return clampi(int(g.world.get("piling_lines_fit",0)),0,3)

func open(g,origin:String)->void:
	if not g.world.get("piling_lines_lent",false):return
	back=origin;grip=false;move_dir=0;g.scene_walk.stop()
	var state=g.world.get("piling_lines_draft",{})
	if not state is Dictionary:state={}
	var mask:=known(g)
	sample=clampi(int(state.get("sample",1 if mask==1 else 0)),0,1)
	row=clampi(int(state.get("row",0)),0,1)
	x=clampf(float(state.get("x",LEFT)),LEFT,RIGHT)
	if not is_finite(x):x=LEFT
	seated=bool(state.get("seated",false)) and mask&(1<<sample)==0
	hand=tip(g)
	words="沈娘给的绳一粗一细。拿一根，贴着木桩试试。"
	if seated:words="绳头还压在槽里。顺着它接着抿。"
	if mask==3:words="细绳贴合上槽，粗缆稳稳吃住下槽。问问沈娘，这桩上停过什么船。"
	g.screen="piling_lines"

func remember(g)->void:
	if known(g)==3:g.world.erase("piling_lines_draft")
	else:g.world["piling_lines_draft"]={"sample":sample,"row":row,"x":x,"seated":seated}
	g.persist()

func rest(g)->void:
	grip=false;move_dir=0;remember(g)

func tip(g)->Vector2:return Vector2(x,g.piling.groove(row,x))

func choose(g,i:int)->void:
	if known(g)&(1<<i):
		words="这段已经拉稳了。";return
	if sample!=i:
		sample=i;seated=false;x=LEFT
	words="把绳头搭在桩的左边，沿着木槽往右抿。"

func start(g,i:int)->void:
	if known(g)&(1<<sample):return
	row=i;x=LEFT;seated=true;g.fact("bare_piling")
	words="绳头贴住了。顺着这道凹痕，把绳抿到另一侧。"
	g.play_foley(RUSTLE)

func pull(g)->void:
	if not seated or x<RIGHT-1:return
	grip=false;move_dir=0;seated=false;x=LEFT
	if sample!=row:
		words="细绳在宽槽里来回晃，一拉就错开了。" if sample==0 else "粗缆架在浅槽外面，稍一拉便滚下来。"
		remember(g);return
	g.play_foley(RUSTLE)
	var mask:=known(g)|(1<<sample)
	g.world["piling_lines_fit"]=mask
	if mask==3:
		g.fact("piling_lines_fit")
		words="两段都拉稳了。上头只容细绳，粗缆正合底下这一道。"
	else:
		words="它恰好贴进木槽。换另一段绳再试。"
		sample=1-sample;row=sample
	remember(g)

func offset_edge(g,at:Vector2)->void:
	if not seated:
		if absf(at.x-LEFT)<37:
			var nearest:=0 if absf(at.y-g.piling.groove(0,LEFT))<absf(at.y-g.piling.groove(1,LEFT)) else 1
			if absf(at.y-g.piling.groove(nearest,LEFT))<25:start(g,nearest)
		return
	if x>=RIGHT-1 and at.x>RIGHT-45 and at.y>g.piling.groove(row,RIGHT)+23:
		pull(g);return
	var px:=clampf(at.x,LEFT,RIGHT)
	if absf(at.y-g.piling.groove(row,px))>37:
		seated=false;x=LEFT;words="绳从槽口滑开了。重新把左头压住。"
		return
	x=px
	if x>=RIGHT-1:words="已绕到桩右边，向下拉一拉，看能不能吃住。"

func drag(g,at:Vector2)->void:
	var from:=hand
	hand=at
	var steps:=maxi(1,ceili(from.distance_to(at)/8.))
	for i in range(1,steps+1):
		if not grip:break
		offset_edge(g,from.lerp(at,float(i)/steps))

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip:drag(g,at)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip:drag(g,at);rest(g)
		return
	if CLOSE.has_point(at):rest(g);g.screen=back;return
	for i in 2:
		if at.distance_to(COILS[i])<61 and not (known(g)&(1<<i)):
			choose(g,i);grip=true;hand=at;return
	if known(g)==3:return
	if seated and at.distance_to(tip(g))>45:return
	grip=true;hand=at;offset_edge(g,at)

func slide(g,dist:float)->void:
	if not seated:return
	x=clampf(x+dist,LEFT,RIGHT)
	hand=tip(g)
	if x>=RIGHT:words="到桩的右边了。向下拉一下。"

func key(g,k:Key,down:bool)->void:
	if not down:
		if (move_dir<0 and k in [KEY_LEFT,KEY_A]) or (move_dir>0 and k in [KEY_RIGHT,KEY_D]):
			move_dir=0;remember(g)
		return
	if k in [KEY_ESCAPE,KEY_Q]:rest(g);g.screen=back;return
	if known(g)==3:return
	if k in [KEY_1,KEY_2]:choose(g,k-KEY_1);return
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		if seated and x>=RIGHT-1 and k in [KEY_DOWN,KEY_S]:pull(g);return
		row=0 if k in [KEY_UP,KEY_W] else 1
		x=LEFT;seated=false;hand=tip(g);return
	if k in [KEY_SPACE,KEY_E,KEY_ENTER]:
		if not seated:start(g,row)
		elif x>=RIGHT-1:pull(g)
		return
	if seated and k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		move_dir=-1 if k in [KEY_LEFT,KEY_A] else 1
		slide(g,move_dir*15.)

func tick(g,dt:float)->void:
	if move_dir!=0:slide(g,move_dir*228.*minf(dt,.12));g.renderer.queue_redraw()

# Sample fibres at regular distances along the curve so the twist keeps its pitch around bends.
static func braid(v,path:PackedVector2Array,width:float,dark:bool)->void:
	if path.size()<2:return
	var edge:=Color("#483831") if dark else Color("#69523c")
	var skin:=Color("#9a7955") if dark else Color("#c3a578")
	var shadow:=PackedVector2Array()
	for p in path:shadow.append(p+Vector2(1,width*.24+1))
	v.draw_polyline(shadow,Color("#34261e66"),width+1.,true)
	v.draw_polyline(path,edge,width,true)
	v.draw_polyline(path,skin,width*.75,true)
	var cuts:=PackedVector2Array()
	var glints:=PackedVector2Array()
	var next:=0.
	for i in range(1,path.size()):
		var span:=path[i]-path[i-1]
		var length:=span.length()
		if length<.01:continue
		var tangent:=span/length
		var normal:=Vector2(-tangent.y,tangent.x)
		while next<length:
			var p:=path[i-1]+tangent*next
			cuts.append(p-normal*width*.35-tangent*width*.23)
			cuts.append(p+normal*width*.35+tangent*width*.23)
			glints.append(p-normal*width*.31+tangent*width*.06)
			glints.append(p+normal*width*.18+tangent*width*.36)
			next+=maxf(2.,width*.68)
		next-=length
	if not cuts.is_empty():
		v.draw_multiline(cuts,edge.lightened(.08),maxf(.8,width*.13),true)
		v.draw_multiline(glints,skin.lightened(.32),maxf(.7,width*.11),true)

static func coil(v,at:Vector2,scale_:float,i:int)->void:
	var path:=PackedVector2Array()
	for j in 117:
		var t:=float(j)/116.
		var angle:=t*TAU*2.7-.68
		var r:=17.+39.*t
		path.append(at+Vector2(cos(angle)*r,sin(angle)*r*.5-3.*sin(t*PI))*scale_)
	var end:=path[-1]
	for j in range(1,12):
		var t:=float(j)/11.
		path.append(end+Vector2(-49.*t,-15.*sin(t*PI)+12.*t)*scale_)
	braid(v,path,(6.7 if i==0 else 11.8)*scale_,i==1)

static func pocket_symbol(v,at:Vector2,space:Vector2)->void:
	var factor:=minf(space.x/149.,space.y/88.)
	coil(v,at+Vector2(-24,-8)*factor,factor*.77,0)
	coil(v,at+Vector2(21,6)*factor,factor*.92,1)

func lay(v,g,i:int,groove:int,until:float)->void:
	var curve:=PackedVector2Array()
	for j in 11:
		var t:=j/10.
		curve.append(Vector2(LEFT-2.*sin(t*PI)+7.*t*t,g.piling.groove(groove,LEFT)-9.*(1.-t)*(1.-t)))
	var total:=maxi(1,ceili((until-LEFT)/7.))
	for j in total+1:
		var px:=lerpf(minf(LEFT+7.,until),until,float(j)/total)
		curve.append(Vector2(px,g.piling.groove(groove,px)))
	if until>=RIGHT-1:
		for j in range(1,10):
			var t:=j/9.
			curve.append(Vector2(RIGHT+9.*sin(t*PI*.6),g.piling.groove(groove,RIGHT)+35.*t*t))
	braid(v,curve,7. if i==0 else 15.,i==1)

func draw(v,g)->void:
	v.draw_texture_rect(g.piling.WOOD,Rect2(0,0,960,540),false)
	var mask:=known(g)
	for i in 2:
		if mask&(1<<i):lay(v,g,i,i,RIGHT)
	if seated:lay(v,g,sample,row,x)
	var cloth:=preload("res://painting_cache.gd").props.fetch("res://assets/bundle_cloth.webp")
	if mask!=3:v.draw_texture_rect(cloth,Rect2(-200,348,765,259),false)
	for i in 2:
		if mask&(1<<i):continue
		var size_:=lerpf(1.,.62,(x-LEFT)/(RIGHT-LEFT)) if seated and i==sample else 1.
		coil(v,COILS[i],size_,i)
		var tag:=Rect2(COILS[i]+Vector2(-39,34),Vector2(78,24))
		v.draw_rect(tag,Color("#efe2c4") if i==sample else Color("#d7c8ad"))
		v.center(tag.get_center()+Vector2(0,5),"1　细绳" if i==0 else "2　粗缆",14,Color("#513e31"),i==sample)
	if grip or move_dir!=0:
		var p:Vector2=hand if grip else tip(g)
		var angle:=.97
		var width:=maxf(180.,(500.-p.y)/sin(angle)+40.)
		var size_:=HAND.get_size()*width/HAND.get_width()
		v.draw_set_transform(p,angle,Vector2.ONE)
		v.draw_texture_rect(HAND,Rect2(-size_*Vector2(.013,.37),size_),false)
		v.draw_set_transform(Vector2.ZERO)
		if grip and not seated and mask!=3:braid(v,PackedVector2Array([p+Vector2(-23,19),p+Vector2(10,8),p+Vector2(45,23)]),7. if sample==0 else 15.,sample==1)
	elif mask!=3:
		var point:=tip(g) if seated else Vector2(LEFT,g.piling.groove(row,LEFT))
		v.draw_arc(point,10.,.72*PI,1.7*PI,16,Color("#f3e3bc"),1.6,true)
	v.draw_rect(CLOSE,Color("#36473ced"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　收绳",15,v.CREAM)
	v.draw_rect(Rect2(0,470,960,70),Color("#2c3933f8"))
	v.label_text(Vector2(24,498),words,17,v.CREAM)
	var help:="按 1 或 2 选绳　·　上下选槽，E 压住左头，向右抿，向下拉"
	if mask==3:help="Esc 收起绳样　·　可以把手记的这一页折给沈娘"
	v.label_text(Vector2(25,526),help,14,v.DIM)
