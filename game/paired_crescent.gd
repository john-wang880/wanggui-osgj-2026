extends RefCounted

# Use the same crease as the repair drawer. The two paths meet on its
# fourth point, even when the child starts from the steeper end.
const Ink:=preload("res://glance_ink.gd")
const Paper:=preload("res://repair_drawer.gd")
const INVITE:=Rect2(354,478,213,39)
const CENTER:=Vector2(455,232)
const ENLARGE:=3.15
const GOLD:=Color("#ffe093")
const RED:=Color("#ff967a")
const MID:=3
const TIME:=.96
var open:=false
var found:=false
var right:=false
var words:=""
var points:=PackedVector2Array()
var last:=Vector2.ZERO
var age:=-1.

func ready(g,page)->bool:
	return g.mother_walk.hand.joined(g) and not g.world.identified and not g.world.has("lamp_tracing") \
		and page.turned and not page.rolling() and not page.crescent.active()

func reset()->void:
	age=-1.
	points.clear()
	words=""

func invite(page)->void:
	page.crescent.reset()
	reset()
	right=false
	open=true
	page.focus=1
	page.feedback=""

func pin(i:int)->Vector2:
	return CENTER+Paper.DENT[i]*ENLARGE

func child(i:int)->Vector2:
	return pin(MID*2-i if right else i)

func start(at:Vector2,keyboard:=false)->void:
	reset()
	if not keyboard:right=at.distance_squared_to(pin(0))>at.distance_squared_to(pin(6))
	if child(0).distance_to(at)>34.:
		words="从月牙尖起笔，娘就从另一头来。"
		return
	if keyboard:age=0.
	last=at
	points.append(at)

func move(at:Vector2)->void:
	var n:=clampi(ceili(at.distance_to(last)/7.),1,100)
	for i in range(1,n+1):
		var here:=last.lerp(at,float(i)/n)
		var k:=points.size()-1
		if here.distance_squared_to(child(k))<points[k].distance_squared_to(child(k)):points[k]=here
		if k<MID and here.distance_to(child(k+1))<=22.:points.append(here)
	last=at

func finish(g,page)->void:
	if points.size()!=MID+1:
		reset()
		words="娘停下来等我。沿着凹痕，摸到中间那一点。"
		return
	# Keep the player's deviations. Ma follows the other side of the dent.
	var trace=page.crescent
	trace.reset()
	for i in 7:
		var index:=6-i if right else i
		var p:=points[index] if index<=MID else pin(i)
		trace.stroke.append(Paper.PATCH+(p-CENTER)/ENLARGE)
	g.world["crescent_side"]="right" if right else "left"
	g.told["showed_lamp"]=true
	reset()
	open=false
	found=true
	trace.finish(g,page)
	found=false

func keyboard(g,page,down:bool)->void:
	if down and points.is_empty():start(child(0),true)
	elif not down and age>=0.:finish(g,page)

func tick(g,page,dt:float)->void:
	if age<0.:return
	age=minf(TIME,age+minf(.12,dt))
	var u:=age*MID/TIME
	var i:=mini(floori(u),MID-1)
	move(child(i).lerp(child(i+1),u-i))
	if age>=TIME:finish(g,page)

func close()->void:
	reset()
	open=false

func key(k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q,KEY_U]:close()
	elif points.is_empty():
		if k in [KEY_A,KEY_LEFT]:right=false
		if k in [KEY_D,KEY_RIGHT]:right=true

func pointer(g,page,event:InputEventMouse,at:Vector2)->bool:
	if event is InputEventMouseButton:
		if event.pressed and (event.button_index==MOUSE_BUTTON_RIGHT or page.CLOSE.has_point(at)):
			close()
		elif event.button_index==MOUSE_BUTTON_LEFT and age<0.:
			if event.pressed:start(at)
			elif not points.is_empty():move(at);finish(g,page)
	elif event is InputEventMouseMotion and age<0. and not points.is_empty():
		move(at)
	else:return false
	return true

func stroke(v,path:PackedVector2Array,tone:Color)->void:
	if path.size()>1:
		v.draw_polyline(path,Color("#401c15cf"),8,true)
		v.draw_polyline(path,tone,4,true)
		v.draw_polyline(path,Color("#fff7da"),1.4,true)
	var tip:=path[-1]
	Ink.Light.wash(v,tip,Vector2(44,38),0.,Color(tone,.48))
	v.draw_arc(tip,13,-.4,TAU-.9,32,Color("#442319"),4,true)
	v.draw_arc(tip,13,-.4,TAU-.9,32,tone,2,true)
	Ink.drop(v,tip,Color("#fff9de"),6)

func draw(v,g,page)->void:
	var view:=Rect2(0,0,960,540)
	var box:Rect2=page.BACK_CROP
	var scale_:Vector2=box.size/view.size
	box.position+=(Paper.PATCH-CENTER/ENLARGE)*scale_
	box.size/=ENLARGE
	v.draw_texture_rect_region(page.BACK,view,box)
	var art=page.Portrait
	art.Chart.mist(v,Rect2(0,0,960,109),Color(art.DARK,.97),Color(art.DARK,0.))
	art.Chart.mist(v,Rect2(0,343,960,166),Color(art.DARK,0.),Color(art.DARK,.99))
	v.draw_rect(Rect2(0,509,960,31),art.DARK)
	Ink.heading(v,"合描一弯月",Vector2(147,48),v.CREAM)
	v.center(page.CLOSE.get_center()+Vector2(0,5),"Esc   退回",16,v.MINT,true)
	if points.size()<=MID:
		Ink.Light.wash(v,pin(MID),Vector2(19,19),0,Color(GOLD,.42))
		Ink.drop(v,pin(MID),GOLD,4.)
	var mine_path:=points.duplicate()
	if mine_path.is_empty():mine_path.append(child(0))
	var ma:=PackedVector2Array()
	var top:=mine_path.size()-1
	for i in top+1:ma.append(child(6-i) if i<MID else mine_path[MID])
	# Show both fingertips between samples. These interpolated pieces of
	# light are never stored as evidence or counted toward the fourth mark.
	if top<MID and not points.is_empty():
		var delta:=child(top+1)-child(top)
		var t:=clampf((last-child(top)).dot(delta)/delta.length_squared(),0.,1.)
		var p:=child(top)+delta*t
		if t>.01 and p.distance_to(last)<25. and p.distance_to(mine_path[-1])>1.:
			mine_path.append(p)
			ma.append(child(6-top).lerp(child(5-top),t))
	stroke(v,ma,RED)
	stroke(v,mine_path,GOLD)
	for side in [-1,1]:
		var mine:bool=(side>0)==right
		var tip:=pin(6 if side>0 else 0)
		var at:=tip+Vector2(98*side,-32)
		var dye:=GOLD if mine else RED
		Ink.wash(v,at,Vector2(66,29))
		v.center(at+Vector2(0,6),"阿澄" if mine else "娘",18,dye,true)
		v.draw_line(at-Vector2(25*side,0),tip+Vector2(21*side,-4),dye,1.4,true)
	var line:=words
	if line=="":
		line="我往里摸，娘的指尖也沿着另一头滑过来。"
		if points.is_empty():line="娘轻轻把手覆上来。「一人一头，跟缝燕子一样。」" if g.notes.has("paired_thread") else "娘的手停在另一头。「你也摸摸，哪里磕弯了？」"
	v.label_text(Vector2(38,451),line,21,v.CREAM,true)
	v.label_text(Vector2(38,502),"从任一头描到中间　　← →　换一头",16,v.MINT)
	v.label_text(Vector2(755,502),"按住 Z   一起描",16,GOLD,true)
