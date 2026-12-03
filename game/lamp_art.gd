extends "res://sketch_art.gd"

const EDDY_FLOAT=Vector2(665,284)
const NET_MOUTH=Vector2(355,318)
const DRY_STEP=Vector2(167,320)

func twig_root(free_amount:float)->Vector2:
	return Vector2(470,278).lerp(Vector2(241,284),smoothstep(0,1,free_amount))

func water_twig(amount:float)->void:
	draw_set_transform(twig_root(amount),lerpf(-.09,-.63,amount))
	var spine:=PackedVector2Array([Vector2(-53,1),Vector2(-27,-3),Vector2(6,0),Vector2(47,-6),Vector2(91,-3)])
	draw_polyline(spine,Color("#473a2c"),7,true)
	draw_polyline(spine,Color("#937657"),3,true)
	for fork:PackedVector2Array in [
		PackedVector2Array([Vector2(-29,-3),Vector2(-47,-22),Vector2(-69,-27)]),
		PackedVector2Array([Vector2(8,0),Vector2(25,12),Vector2(46,14)]),
		PackedVector2Array([Vector2(49,-5),Vector2(64,-23),Vector2(87,-28)])]:
		draw_polyline(fork,Color("#69523a"),3,true)
	draw_line(Vector2(78,-28),Vector2(76,-37),Color("#75614a"),2,true)
	draw_set_transform(Vector2.ZERO)

func hoop_at(t:float,center_:Vector2)->Vector2:
	return center_+Vector2(cos(t)*153,sin(t)*33)

func landing_net(center_:Vector2,front:bool)->void:
	if not front:
		for n in 15:
			var angle:=PI+n*PI/14
			var at:=hoop_at(angle,center_)
			var b:=hoop_at(angle+PI*.78,center_)
			var c:=(at+b)*.5+Vector2(-7,39)
			draw_polyline(PackedVector2Array([at,at.lerp(c,.55)+Vector2(0,5),c,c.lerp(b,.5)+Vector2(0,4),b]),Color("#a4a288b0"),1.4,true)
		draw_polyline(PackedVector2Array([hoop_at(PI,center_),hoop_at(PI,center_).lerp(Vector2(96,244),.5)+Vector2(0,10),Vector2(96,244)]),Color("#65553e"),3.5,true)
	var rim:=PackedVector2Array()
	for n in 31:rim.append(hoop_at((0.0 if front else PI)+n*PI/30,center_))
	draw_polyline(rim,Color("#6d5132"),5,true);draw_polyline(rim,Color("#c39e64"),2,true)

func tool_tip(at:Vector2,hooked:bool)->void:
	var heel:=Vector2(87,406)
	var end:=at-Vector2(17,-4) if hooked else at
	timber(heel,end,6)
	for fraction in [.24,.51,.76]:
		var joint:=heel.lerp(end,fraction)
		draw_line(joint-Vector2(0,2),joint+Vector2(1,2),Color("#806344"),2,true)
	if hooked:
		var iron:=PackedVector2Array([end-Vector2(9,-3),end+Vector2(4,-2),at+Vector2(0,3),at+Vector2(4,-5)])
		draw_polyline(iron,Color("#343b37"),5,true);draw_polyline(iron,Color("#c5b597"),2,true)

func lamp_part(index:int,free:float,base:Vector2)->Vector2:
	match index:
		0:return twig_root(free)+Vector2(19,-4)
		1:return base-Vector2(15,88)
	return base+Vector2(102,-23) if g.landing.method=="scoop" else base+Vector2(132,-39)

func lamp_page()->void:
	var action=g.landing
	draw_texture_rect(action.WATER,Rect2(0,0,960,540),false)
	var free_amount:=1.0 if g.world.get("landing_branch_free",false) else 0.0
	if action.movement=="branch":free_amount=action.progress
	elif action.pulling and action.pick==0:free_amount=action.pull_amount
	elif action.movement=="return_branch":free_amount=action.pull_amount*(1-smoothstep(0,1,action.progress))
	var in_net:bool=g.world.get("landing_in_net",false)
	var scoop:bool=action.method=="scoop" or g.world.get("landing_partner",false) or (action.movement=="shore" and action.from_net)
	var base:=NET_MOUTH if in_net else EDDY_FLOAT
	if (action.pulling and action.pick==2) or action.movement=="return_tray":
		var pull:float=action.pull_amount
		if action.movement=="return_tray":pull*=1-smoothstep(0,1,action.progress)
		base=base.lerp(DRY_STEP,smoothstep(0,1,pull))-Vector2(0,sin(pull*PI)*24)
	if action.movement=="drift":base=EDDY_FLOAT.lerp(NET_MOUTH,smoothstep(0,1,action.progress))
	if action.movement=="shore":
		var start:=NET_MOUTH if action.from_net else EDDY_FLOAT
		base=start.lerp(DRY_STEP,smoothstep(0,1,action.progress))-Vector2(0,sin(action.progress*PI)*24)
	if action.movement=="snag":base.x-=sin(action.progress*PI)*7.0
	var bob:=Vector2(sin(g.age*1.2)*1.5,cos(g.age*1.6)*1.6)
	var at:=base+bob
	var hoop:=NET_MOUTH
	if action.movement=="shore" and action.method=="scoop":hoop=base
	if scoop:landing_net(hoop,false)
	draw_set_transform(at+Vector2(-2,-4),0,Vector2(1,.18))
	draw_circle(Vector2.ZERO,130,Color("#182c244a"),true,-1,true)
	draw_arc(Vector2.ZERO,151,.1,2.6,34,Color("#d5cfaa9a"),2.9,true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(action.FLOAT,Rect2(at-Vector2(158,147),Vector2(316,151)),false)
	water_twig(free_amount)
	if scoop:landing_net(hoop,true)
	var target:=lamp_part(action.pick,free_amount,at)
	if in_net and action.method=="scoop":target=hoop_at(PI,hoop)
	if action.method!="look":
		var tip:=target+Vector2(-23,17)
		if action.pulling:tip=target
		elif action.movement=="branch":tip=twig_root(free_amount)+Vector2(19,-4)
		elif action.movement=="glass":tip=target+Vector2(-11,7)*sin(action.progress*PI)
		elif action.movement=="snag":tip=target
		elif action.movement=="drift":tip=at+Vector2(110,-16)
		elif action.movement=="shore":tip=at+Vector2(131,-39) if action.method=="hook" else hoop_at(PI,hoop)
		if not (action.method=="scoop" and (in_net or action.movement=="shore")):tool_tip(tip,action.method=="hook")
	if action.movement.is_empty() and not action.pulling:
		draw_arc(target,12,-1.3,-.25,15,GOLD,2,true);draw_arc(target,12,.8,2.0,15,GOLD,2,true)
		var tag:String=action.caption(g)
		var width:=SANS.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+20
		var origin:=target+Vector2(-width*.5,-40)
		draw_rect(Rect2(origin,Vector2(width,24)),Color("#1a302edf"))
		label_text(origin+Vector2(10,17),tag,15,CREAM)
	rect(0,404,960,136,Color("#182f2ff8"))
	label_text(Vector2(34,437),"西渡 · "+("桩上的兜网" if action.method=="scoop" else "低木阶"),18,GOLD,true)
	var words:String=action.words
	if action.hint>0:words=action.clue(g)
	if words.is_empty():words="水涌一下，灯跟着起一下。横在前面的东西还贴着木板。" if free_amount==0 else "枝梢贴着岸桩。木托随着水打转，没再磕着东西。"
	label_text(Vector2(34,473),words,19,CREAM)
	var controls:="A / D　换一处　　R　细看　　E　动手" if action.method!="look" else "A / D　换一处　　R　细看"
	if action.method=="hook":controls="按住枝叉或侧环向岸边拖　　/　　A、D 选位置，E 动手"
	if action.pulling:controls="拖到岸边松手"
	if in_net and action.method=="scoop":controls="E　一起收缆"
	if action.movement=="shore":controls="E　看上岸的灯"
	label_text(Vector2(35,515),controls,15,MINT)
	label_text(Vector2(715,515),"H　想一想　　 Esc　起身",14,MINT)

func note_scene(id:String,card:Rect2)->void:
	if id not in ["dock_hook","dock_scoop"]:
		super.note_scene(id,card);return
	draw_texture_rect_region(g.landing.WATER,card,photo_crop(Rect2(124,259,1151,563),card))
	var size_:=Vector2(card.size.x*.74,card.size.x*.35)
	draw_texture_rect(g.landing.FLOAT,Rect2(card.get_center()-size_*.5,size_),false)

func lamp_in_hand()->void:
	rect(0,0,960,540,Color("#243b38"))
	label_text(Vector2(55,92),"木托上的旧灯",34,CREAM,true)
	label_text(Vector2(58,130),"拿近些，才看得清。",17,MINT)
	draw_texture_rect(g.landing.FLOAT,Rect2(449,116,471,225),false)
