extends "res://sketch_art.gd"

const EDDY_FLOAT=Vector2(665,284)
const NET_MOUTH=Vector2(355,318)
const DRY_STEP=Vector2(167,320)

# The end of the branch stays in the water on the near side of the post.
# The hook and its pull span both follow this path.
func twig_root(free_amount:float)->Vector2:
	return Vector2(470,278).lerp(Vector2(306,310),smoothstep(0,1,free_amount))

func water_twig(amount:float)->void:
	var fork:=twig_root(amount)+Vector2(14,-2)
	preload("res://low_water.gd").branch(self,fork,amount,g.age,true)

func hoop_at(t:float,center_:Vector2)->Vector2:
	return center_+Vector2(cos(t)*153,sin(t)*33)

# Only the exposed front semicircle is a handle. Leave the middle
# of the net and the hidden rim behind the tray alone.
func on_bamboo_rim(p:Vector2)->bool:
	if not Rect2(NET_MOUTH-Vector2(171,18),Vector2(342,69)).has_point(p):return false
	var last:=hoop_at(0,NET_MOUTH)
	for i in range(1,31):
		var next:=hoop_at(PI*i/30.,NET_MOUTH)
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,last,next))<=17.*17.:return true
		last=next
	return false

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
	if front and g.landing.method=="scoop" and g.world.get("landing_in_net",false) and g.landing.movement.is_empty():
		var near:=on_bamboo_rim(g.landing.hover)
		draw_polyline(rim,Color("#fff2ab") if near else Color("#ffe19cbe"),3. if near else 1.5,true)
		for i in [5,14,23]:
			var normal:Vector2=(rim[i+1]-rim[i-1]).normalized().orthogonal()
			for offset in [-3.,0.,3.]:
				var p:Vector2=rim[i]+normal.orthogonal()*offset
				draw_line(p-normal*4,p+normal*4,Color("#70291b"),3.,true)
				draw_line(p-normal*4,p+normal*2,Color("#ffa45a"),1.6,true)

func tool_tip(at:Vector2,hooked:bool)->void:
	var heel:=Vector2(1024,404) if not hooked and g.landing.pick==2 else Vector2(87,406)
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
		if action.method=="scoop":base=base.lerp(NET_MOUTH,pull)
		else:base=base.lerp(DRY_STEP,smoothstep(0,1,pull))-Vector2(0,sin(pull*PI)*24)
	if action.movement=="drift":base=EDDY_FLOAT.lerp(NET_MOUTH,action.progress)
	if action.movement=="shore":
		var start:=NET_MOUTH if action.from_net else EDDY_FLOAT
		base=start.lerp(DRY_STEP,smoothstep(0,1,action.progress))-Vector2(0,sin(action.progress*PI)*24)
	if action.movement=="snag":base.x-=sin(action.progress*PI)*7.0
	var bob:=Vector2(sin(g.age*1.2)*1.5,cos(g.age*1.6)*1.6)
	var at:=base+bob
	var hoop:=NET_MOUTH
	if action.movement=="shore" and action.method=="scoop":hoop=base
	# The loose willow comes to rest behind the hoop. The lifted tray
	# passes between us and the branch, never through the lantern glass.
	var ashore:=free_amount>=1.
	if ashore:water_twig(free_amount)
	if scoop:landing_net(hoop,false)
	draw_set_transform(at+Vector2(-2,-4),0,Vector2(1,.18))
	draw_circle(Vector2.ZERO,130,Color("#182c244a"),true,-1,true)
	draw_arc(Vector2.ZERO,151,.1,2.6,34,Color("#d5cfaa9a"),2.9,true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(action.FLOAT,Rect2(at-Vector2(158,147),Vector2(316,151)),false)
	if not ashore:water_twig(free_amount)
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
	preload("res://eddy_controls.gd").draw(self,g,action,free_amount,at,hoop)

func note_scene(id:String,card:Rect2)->void:
	if id not in ["dock_hook","dock_scoop"]:
		super.note_scene(id,card);return
	draw_texture_rect_region(g.landing.WATER,card,photo_crop(Rect2(124,259,1151,563),card))
	var size_:=Vector2(card.size.x*.74,card.size.x*.35)
	draw_texture_rect(g.landing.FLOAT,Rect2(card.get_center()-size_*.5,size_),false)
