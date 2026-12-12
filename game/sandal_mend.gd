extends RefCounted

static var SOLE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/sandal_sole.webp")
static var INSIDE:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/sandal_inner.webp")
static var BENCH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/sandal_benches.webp")
const SHOE := Rect2(401,21,171,415)
# Four old needle holes, numbered clockwise from the first knotted end.
const HOLES := [Vector2(.28,.82),Vector2(.73,.82),Vector2(.76,.68),Vector2(.23,.68)]
const LOOSE := Vector2(698,370)
const FLIP := Rect2(27,486,145,40)
const UNDO := Rect2(189,486,148,40)
const EXIT := Rect2(819,16,120,37)
const RUSTLE := preload("res://assets/paper_rustle.wav")
var parent := false
var face := 0
var stitches:Array[int] = [0]
var cursor := 1
var grip := ""
var pointer_at := LOOSE
var tension := 0.
var hold := false
var finished := false
var words := ""

func menu(g,id:String)->void:
	if id=="mother" and g.room=="home":
		g.options.append(["跟娘学补草鞋的两道横绳","sandal:home"])
	elif id=="father" and g.room in ["mill","home","street"] and g.world.get("met_father",false):
		g.options.append(["看看给爹收好的鞋跟" if g.notes.has("sandal_father") else "替爹收紧左脚草鞋的跟绳","sandal:father"])

func slot()->String:return "sandal_father_work" if parent else "sandal_home_work"

func remember(g)->void:
	g.world[slot()]={"face":face,"lace":stitches.duplicate(),"tight":tension}
	g.persist()

func open(g,for_father:bool)->void:
	parent=for_father
	var old:Dictionary=g.world.get(slot(),{})
	stitches=[0]
	for hole in old.get("lace",[]):
		if typeof(hole)==TYPE_INT and hole>0 and hole<4 and not stitches.has(hole):stitches.append(hole)
	face=clampi(int(old.get("face",0)),0,1)
	tension=clampf(float(old.get("tight",0.)),0.,1.) if stitches.size()==4 else 0.
	finished=g.notes.has("sandal_father" if parent else "sandal_lesson")
	if finished:stitches=[0,1,2,3];tension=1.
	cursor=1;rest()
	words="娘按住旧鞋：「底下留两道横的，线头才磨不着脚。」"
	if parent:
		words="爹把松了跟绳的左鞋递来。鞋底的两道旧横印还在。"
		if g.notes.has("sandal_lesson"):words="爹松开鞋。两道旧针眼，和娘在家让我练的那只一样。"
	if finished:words="两道跟绳已经收住了，翻过来能摸到贴平的线结。"
	g.scene_walk.stop();g.screen="sandal_mend"

func rest()->void:
	grip="";hold=false;pointer_at=LOOSE

func leave(g)->void:
	rest();remember(g);g.screen="walk"

func end_face()->int:return (stitches.size()-1)%2

func hole_at(i:int,side:int=-1)->Vector2:
	var uv:Vector2=HOLES[i]
	if (face if side<0 else side)==1:uv.x=1.-uv.x
	return SHOE.position+uv*SHOE.size

func loose_end()->Vector2:
	return LOOSE + Vector2(tension*149. if stitches.size()==4 else 0.,0)

func near_hole(p:Vector2)->int:
	for i in HOLES.size():
		if hole_at(i).distance_to(p)<24:return i
	return -1

func flip(g)->void:
	rest();face=1-face;g.play_foley(RUSTLE)
	words="草鞋翻到脚心这一面。" if face==1 else "翻回草鞋的底面。"

func undo(g)->void:
	if finished:return
	rest();tension=0.
	if stitches.size()>1:
		stitches.pop_back();face=end_face()
		words="把最后穿的一针抽回来，线头还在手边。"
	else:words="头一道的绳结先留在这里。"
	remember(g)

func stitch(g,to:int)->void:
	if finished or stitches.size()>=4:return
	if face!=end_face():words="线头在鞋的另一面。先把鞋翻过来。";return
	if stitches.has(to):words="这个针眼里已经有绳子了。";return
	stitches.append(to);cursor=(to+1)%4;g.play_foley(RUSTLE)
	words="线尖从另一面出来了，翻过来能接着穿。"
	remember(g)

func transverse()->bool:
	return stitches.size()==4 and stitches[1]==1 and stitches[2]==2 and stitches[3]==3

func pull(g,amount:float)->void:
	if finished or stitches.size()!=4:return
	if face!=end_face():words="留头在里侧。翻到脚心这一面，两头才都捏得住。";return
	if not transverse():
		words="里侧的斜绳横过脚心，两个线头也分开了。退针让绳子贴着鞋边走。" if stitches==[0,1,3,2] else "鞋底有一截绳斜着走，收不平。退针看看两道横绳。";return
	tension=clampf(amount,0.,1.)
	if tension<.97:
		words="绳圈慢慢贴住鞋底，还能再收一截。"
		return
	finished=true;tension=1.;rest()
	g.fact("sandal_father" if parent else "sandal_lesson")
	words="爹踩了踩。松动的鞋跟跟着抬了起来。「这两道，是你给我补的。」" if parent else "娘拽拽鞋跟：「牢了。你爹总把左跟磨松，见到他替我看看。」"
	g.play_foley(RUSTLE);remember(g)

func advance(g,dt:float)->void:
	if g.screen=="sandal_mend" and hold:
		pull(g,tension+dt*.95)
		g.renderer.queue_redraw()

func key(g,k:Key,down:bool)->void:
	if not down:
		if hold and k in [KEY_E,KEY_SPACE,KEY_ENTER]:hold=false;remember(g)
		return
	match k:
		KEY_ESCAPE:leave(g)
		KEY_F:flip(g)
		KEY_R:undo(g)
		KEY_LEFT,KEY_A,KEY_UP,KEY_W:cursor=posmod(cursor-1,4)
		KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S:cursor=posmod(cursor+1,4)
		KEY_E,KEY_SPACE,KEY_ENTER:
			if stitches.size()<4:stitch(g,cursor)
			elif not finished:
				pull(g,tension)
				hold=face==end_face() and transverse() and not finished

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip!="":
			pointer_at=at
			if grip=="pull":pull(g,clampf((at.x-LOOSE.x)/149.,0.,1.))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip=="lace":
			var to:=near_hole(at)
			if to>=0:stitch(g,to)
			else:words="线头没穿过针眼，退回手里了。"
		elif grip=="pull":pull(g,clampf((at.x-LOOSE.x)/149.,0.,1.));remember(g)
		rest();return
	if EXIT.has_point(at):leave(g);return
	if FLIP.has_point(at):flip(g);return
	if UNDO.has_point(at):undo(g);return
	if finished:return
	if loose_end().distance_to(at)<43.:
		if face!=end_face():words="把鞋翻过来，线头在另一面。";return
		grip="lace" if stitches.size()<4 else "pull"
		pointer_at=at
	elif SHOE.has_point(at) and face!=end_face():flip(g)

func cord(v,from:Vector2,to:Vector2,bend:Vector2,width:float,bright:=false)->void:
	var points:=PackedVector2Array()
	for i in 21:
		var t:=i/20.
		points.append(from.lerp(to,t)+bend*sin(PI*t))
	if from.distance_to(to)<2.:return
	v.draw_polyline(points,Color("#493622"),width+2.4,true)
	v.draw_polyline(points,Color("#ae8a54") if not bright else Color("#d1a867"),width,true)
	for i in range(1,points.size()-1):
		var normal_:=(points[i+1]-points[i-1]).normalized().orthogonal()*width*.35
		v.draw_line(points[i] + normal_,points[i+1]-normal_,Color("#e7c38d"),maxf(.8,width*.20),true)

func example(v,g)->void:
	var paper:=Rect2(67,169,158,193)
	v.draw_texture_rect(g.piling.PAPER,paper,false)
	g.heel_trail.ink(v,paper.get_center()-Vector2(0,15),-.10,true,Vector2(67,116))
	v.center(Vector2(147,341),"爹的鞋印" if g.notes.has("heel_witness") else ("门槛上的拓印" if g.notes.has("heel_tracing") else "娘留的鞋样"),15,Color("#574a34"))

func draw(v,g)->void:
	var h:=BENCH.get_height()*.5
	v.draw_texture_rect_region(BENCH,Rect2(0,0,960,477),Rect2(0,h if parent else 0,BENCH.get_width(),h))
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,317,78),false)
	v.label_text(Vector2(26,45),"爹松了的鞋跟" if parent else "灶边补草鞋",25,v.CREAM,true)
	example(v,g)
	var tex:Texture2D=SOLE if face==0 else INSIDE
	v.draw_texture_rect(tex,Rect2(SHOE.position+Vector2(6,3),SHOE.size),false,Color("#33291969"))
	v.draw_texture_rect(tex,SHOE,false)
	for i in HOLES.size():
		var p:=hole_at(i)
		v.draw_circle(p,6.8,Color("#b69a66"),true,-1,true)
		v.draw_circle(p,4.5,Color("#4b3b29"),true,-1,true)
	for i in range(1,stitches.size()):
		if (i-1)%2==face:cord(v,hole_at(stitches[i-1]),hole_at(stitches[i]),Vector2(0,lerpf(10.,2.,tension)),6.)
	if not finished and face==1:cord(v,hole_at(0),hole_at(0)+Vector2(17,19),Vector2(8,0),4.)
	if finished and face==1:
		var edge:=hole_at(stitches[-1])
		cord(v,hole_at(0),edge,Vector2(5,1),5.)
		cord(v,edge,edge+Vector2(15,-9),Vector2(6,5),5.);cord(v,edge+Vector2(4,0),edge+Vector2(23,6),Vector2(4,-6),4.)
	elif not finished and face==end_face():
		var end:=loose_end()
		if grip!="":end=pointer_at
		cord(v,hole_at(stitches[-1]),end,Vector2(1,46.*(1.-tension)),5.,true)
		v.draw_line(end-Vector2(3,0),end+Vector2(15,-6),Color("#7b623d"),3.6,true)
		v.draw_line(end+Vector2(2,-2),end+Vector2(16,-7),Color("#d3b48a"),1.5,true)
		if grip=="" and not hold:
			v.center(end+Vector2(0,-22),"捏住向右收" if stitches.size()==4 else "捏住线头",15,v.CREAM,true)
		if stitches.size()<4:
			v.draw_arc(hole_at(cursor),12.,-.9,3.95,21,Color("#fff0c4cc"),1.4,true)
	v.draw_rect(EXIT,Color("#2d4036ea"));v.center(EXIT.get_center()+Vector2(0,5),"Esc　起身",15,v.CREAM)
	v.rect(0,445,960,95,Color("#293a31fa"))
	v.label_text(Vector2(25,474),words,17,v.CREAM)
	v.draw_rect(FLIP,Color("#d9caa7"));v.center(FLIP.get_center()+Vector2(0,6),"F　翻看另一面",16,Color("#314239"))
	if not finished:
		v.draw_rect(UNDO,Color("#4a5c4b"));v.center(UNDO.get_center()+Vector2(0,6),"R　退一针",16,v.CREAM)
		var controls:="拖线头到针眼　·　方向键选孔，E 穿线"
		if stitches.size()==4:controls="捏线头往右拉，或按住 E 收紧"
		v.label_text(Vector2(542,512),controls,15,v.DIM)
