extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Frame:=preload("res://river_casement.gd")
const STITCH:=Rect2(434,486,190,43)
# Centres and dips of the flower vine, measured on the laid-out print.
const TWIG:=[Vector2(62,152),Vector2(90,172),Vector2(129,163),Vector2(160,149),Vector2(197,147),Vector2(222,154),Vector2(253,166),Vector2(268,149),Vector2(288,155),Vector2(311,147),Vector2(339,148),Vector2(373,161),Vector2(400,169),Vector2(433,174),Vector2(465,158)]
const PETALS:=[0,3,7,11,14]
const PAIR:=Rect2(631,486,165,43)
var paired:=false
var first:=-1
var count:=0
var held:=false
var finger:=Vector2.ZERO

func made(g)->bool:return g.world.get("swallow_thread",false)==true

func available(g)->bool:
	return g.swatch_face and (not g.swatch.layer(g) or g.swatch_lift)

func beside(g)->bool:
	return available(g) and g.room=="market" and g.mother_walk.hand.joined(g) and not g.notes.has("paired_thread")

func invite(g)->void:
	if not beside(g) or (active() and not paired):return
	var begin:=not paired
	clear()
	paired=begin
	g.renderer.queue_redraw()

func limit()->int:return 3 if paired else PETALS.size()

func active()->bool:return count>0 and count<limit()

func clear()->void:
	first=-1;count=0;held=false;paired=false

func point(g,i:int)->Vector2:
	return g.swatch.sample(g).position+TWIG[PETALS[i]]

func near(g,p:Vector2)->int:
	for i in [0,4]:
		if point(g,i).distance_to(p)<=24.:return i
	return -1

func next()->int:
	return first+count if first==0 else first-count

func sew(g)->void:
	if not available(g) or (made(g) and not paired):return
	if first<0:first=0
	count+=1
	if count==limit():
		held=false
		if paired:
			g.fact("paired_thread")
			g.world["thread_right"]=first==4
			paired=false
			count=PETALS.size()
		g.world["swallow_thread"]=true
		g.persist()
	g.renderer.queue_redraw()

func home(g)->void:
	if not made(g) or paired:return
	g.chart_index=g.Guide.choices(g).find("home")
	g.pin_selection()
	g.alert("布燕认得家。按 O 跟着它走一段。",3.4)
	g.renderer.queue_redraw()

func through(g,p:Vector2)->void:
	# Samples can span several leaves in one event. Test each stitch
	# against the segment in order, without bridging a detour off the vine.
	while held and active():
		var at:=point(g,next())
		if Geometry2D.get_closest_point_to_segment(at,finger,p).distance_to(at)>27.:break
		sew(g)
	finger=p
	g.renderer.queue_redraw()

func input(g,e:InputEventMouse,p:Vector2)->bool:
	if not available(g) or (made(g) and not paired):return false
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and active():
			clear();g.renderer.queue_redraw();return true
		if e.button_index!=MOUSE_BUTTON_LEFT:return false
		if e.pressed:
			if STITCH.has_point(p):sew(g);return true
			if not active():
				first=near(g,p)
				if first<0:return false
				sew(g)
			elif point(g,next()).distance_to(p)<28.:sew(g)
			elif point(g,next()+(-1 if first==0 else 1)).distance_to(p)>28.:return g.swatch.sample(g).has_point(p)
			held=active();finger=p
			return true
		if held:through(g,p);held=false;g.renderer.queue_redraw();return true
	elif held and e is InputEventMouseMotion:
		through(g,p);return true
	return false

func caption(g,normal:String)->String:
	if paired:
		if count==2:return "娘把针停在白花旁。再缝一针，两根线就碰着了。"
		return "「你挑一头，娘从另一头来。咱俩在中间那朵花会合。」"
	if g.notes.has("paired_thread"):return "娘用指甲轻轻一掐。两根线的结，藏进了花心里。"
	if made(g):return "一只白燕认家。另一只呢，替我记住了从哪里来。"
	if not available(g):return normal
	if active():return "顺着白花枝，把线牵到下一针。"
	return "两头各一朵白花。从哪一头起针，都能缝一枚回家的布签。"

func eye(v,at:Vector2)->void:
	v.draw_arc(at,10.,0.,TAU,32,Color("#42281b"),3.,true)
	v.draw_arc(at,10.,0.,TAU,32,Frame.GOLD,1.7,true)
	Ink.drop(v,at,Ink.SHADOW,7.)
	Ink.drop(v,at,Frame.GOLD,4.5)

func draw(v,g)->void:
	var done:=made(g) and not paired
	if not done and not available(g):return
	if beside(g) and (not active() or paired):
		Ink.action(v,PAIR,"U","先不缝了" if paired else "请娘一起缝",PAIR.has_point(g.swatch.hover),Frame.CELADON)
	var hot:=STITCH.has_point(g.swatch.hover)
	if done:Ink.action(v,STITCH,"T","让布燕领回家",hot,Frame.GOLD)
	else:Ink.action(v,STITCH,"F","缝下一针" if active() else "穿线缝布燕",hot,Frame.GOLD)
	if not available(g):return
	if not done and not active():
		for i in [0,4]:eye(v,point(g,i))
		return
	var last:=4 if done else next()+(-1 if first==0 else 1)
	var a:=0 if done else first
	var silk:=PackedVector2Array()
	for i in range(PETALS[mini(a,last)],PETALS[maxi(a,last)]+1):
		silk.append(g.swatch.sample(g).position+TWIG[i])
	if silk.size()>1:
		v.draw_polyline(silk,Color("#562010"),4.8,true)
		v.draw_polyline(silk,Color("#e58c39"),2.8,true)
		v.draw_polyline(silk,Color("#ffda87"),1.,true)
	for i in range(mini(a,last),maxi(a,last)+1):
		v.draw_circle(point(g,i),5.,Color("#512218"),true,-1,true)
		v.draw_circle(point(g,i),3.,Color("#f8a248"),true,-1,true)
	if paired or g.notes.has("paired_thread"):
		var from_right:bool=(first==4) if paired else g.world.get("thread_right",false)
		var i0:=0 if from_right else 4
		var i1:=4-last if paired else 2
		var silk_red:=PackedVector2Array()
		for i in range(PETALS[mini(i0,i1)],PETALS[maxi(i0,i1)]+1):
			silk_red.append(g.swatch.sample(g).position+TWIG[i])
		if silk_red.size()>1:
			v.draw_polyline(silk_red,Color("#541627"),5.,true)
			v.draw_polyline(silk_red,Color("#de4951"),3.4,true)
			v.draw_polyline(silk_red,Color("#ffb490"),1.,true)
		for i in range(mini(i0,i1),maxi(i0,i1)+1):
			v.draw_circle(point(g,i),5.,Color("#541627"),true,-1,true)
			v.draw_circle(point(g,i),3.,Color("#ff8770"),true,-1,true)
		if done:
			var middle:=point(g,2)
			for i in 5:
				v.draw_circle(middle+Vector2.UP.rotated(i*TAU/5)*5.,3.6,Frame.PALE,true,-1,true)
			Ink.drop(v,middle,Frame.GOLD,4.)
	if active():
		if held:v.draw_line(point(g,last),finger,Frame.GOLD,2.,true)
		eye(v,point(g,next()))

# A bookmark previews the route. The existing chart decides whether
# the selected leg can be taken from this room, on foot, right now.
const RIBBON:=Rect2(258,0,183,57)

# Remember the starting neighbourhood separately from the player's
# exact pencil mark. A preview, or a doorway en route, cannot move it.
func departing(g)->void:
	if not made(g) or g.room=="home":return
	var origin:String=g.Mark.chart_node(g.room,g.hero)
	if g.Guide.choices(g).has(origin):g.world["thread_bank"]=origin
	else:g.world.erase("thread_bank")

func destination(g)->String:
	var origin=g.world.get("thread_bank","")
	if g.room=="home" and origin is String and g.Guide.PLACES.has(origin) and g.Guide.choices(g).has(origin):return origin
	return "home"

func preview(g)->void:
	if not made(g) or g.chart_thread.held:return
	g.chart_index=g.Guide.choices(g).find(destination(g))
	g.renderer.queue_redraw()

func ribbon(v,g)->void:
	var target:=destination(g)
	var selected:bool=g.Guide.choices(g).find(target)==g.chart_index
	var cloth:Texture2D=v.FLOWER_CLOTH
	var size:=cloth.get_size()
	var paper:=Frame.GOLD if selected else Frame.PALE
	v.draw_rect(Rect2(RIBBON.position+Vector2(1,3),RIBBON.size),Color("#0b161995"))
	v.draw_texture_rect_region(cloth,RIBBON,Rect2(size*Vector2(.35,.38),size*Vector2(.29,.10)))
	v.draw_rect(RIBBON,Color("#1229487c"))
	for side in [0,1]:
		var bird:=Vector2(.045 if side==0 else .705,.108)
		v.draw_texture_rect_region(cloth,Rect2(261+139*side,20,38,25),Rect2(bird*size,Vector2(.248,.35)*size))
		var x:=RIBBON.position.x+6. if side==0 else RIBBON.end.x-6.
		for i in 3:v.draw_line(Vector2(x,1+6*i),Vector2(x,4+6*i),Color(paper,.77),1.)
	var knot:bool=g.notes.has("paired_thread")
	var red_left:bool=knot and g.world.get("thread_right",false)
	for i in 25:
		var p:=Vector2(264.+7.*i,52.+sin(i*1.5))
		var floss:=paper
		if knot:floss=Color("#ff9273") if (i<12)==red_left else Frame.GOLD
		v.draw_line(p,p+Vector2(4,0),Color(floss,.9 if knot else .82),2. if knot else 1.3,true)
	if knot:
		for i in 5:
			v.draw_circle(Vector2(350,52)+Vector2.UP.rotated(i*TAU/5)*3.8,2.5,Frame.PALE,true,-1,true)
	v.center(RIBBON.get_center()+Vector2(0,8),"T  归家" if target=="home" else "T  回程",18,paper,true)
	Ink.drop(v,Vector2(350,52),paper,4.)
