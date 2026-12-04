extends "res://quay_art.gd"
const WOOD=Color("#755138")
const EDGE=Color("#c69762")
const WATER=Color("#74bdb0")
const IRON=Color("#454d48")
func timber(a:Vector2,b:Vector2,w:float)->void:
	draw_line(a+Vector2(1,2),b+Vector2(1,2),Color("#302d28"),w+2,true)
	draw_line(a,b,WOOD,w,true);draw_line(a-Vector2(0,w*.26),b-Vector2(0,w*.26),EDGE,maxf(1,w*.16),true)
func mooring_post()->void:
	var base:=Vector2(1306,699)
	draw_rect(Rect2(base-Vector2(9,6),Vector2(19,9)),Color("#9b957e"))
	timber(base,base-Vector2(1,92),7)
	timber(base-Vector2(2,77),base+Vector2(20,-83),4)
	pencil_rope(base+Vector2(5,-77),base+Vector2(44,-1))
	for i in 3:draw_arc(base+Vector2(13,-1-i),8,.1,TAU,16,Color("#aa8d63"),1.6,true)

func pencil_rope(a:Vector2,b:Vector2)->void:
	draw_polyline(PackedVector2Array([a,a.lerp(b,.52)+Vector2(0,8),b]),Color("#ad936d"),2.1,true)

func plank_at(q:Vector2,hit:float)->Vector2:
	timber(q,q-Vector2(1,25),8)
	var tip:=q+Vector2(-8+hit*7,-6-hit*5)
	timber(tip-Vector2(24,-5),tip,5)
	if hit>.1:ripple(q+Vector2(-5,-3),6+(1-hit)*12,hit)
	return tip

func shavings(p:Vector2,span:=30.0)->void:
	for i in 6:
		var t:=fposmod(g.age*.27+i*.19,1)
		var q:=p+Vector2(-t*span,sin(t*5+i)*3+t*8);draw_line(q,q+Vector2(4+i%3,-1),Color("#e0bd7d"),1.6,true)
func ripple(p:Vector2,rad:float,alpha:float)->void:
	for i in 2:
		var q:=p+Vector2(0,i*3);draw_arc(q,rad+i*3,.15,1.45,12,Color(.65,.84,.76,alpha),1.4,true)
func float_piece(p:Vector2,red:bool)->void:
	timber(p-Vector2(9,0),p+Vector2(9,-2),4)
	if red:
		draw_colored_polygon(PackedVector2Array([p+Vector2(-2,-3),p+Vector2(4,-4),p+Vector2(9,4),p+Vector2(3,3)]),Color("#db5946"))
const CHANNEL_WOOD=preload("res://assets/channel_wood.png")
# Draw in the caller's coordinate system, including the static world and the close-up.
func channel_piece(at:Vector2,width:float,knot:int,flipped:=false)->void:
	var span:=Vector2(width,width*.21)
	var area:=Rect2(at-span*.5,span)
	draw_texture_rect(CHANNEL_WOOD,area,false,Color("#caba99") if flipped else Color.WHITE)
	if knot<0:return
	var unit:=width/100.0
	var anchor:=at+Vector2(-17,0)*unit
	var sign_:float=-1.0 if flipped else 1.0
	var dark:=Color("#772e2c");var red:=Color("#d95644");var light:=Color("#f89c67")
	var end1:=anchor+Vector2(23 if knot==0 else 14,22*sign_)*unit
	var end2:=anchor+Vector2(-13,17*sign_)*unit
	for end in ([end1] if knot==0 else [end1,end2]):
		var v:=Vector2(end)-anchor
		var edge:=v.orthogonal().normalized()*unit*3.2
		var fold:=anchor+v*.58+Vector2(2,-4)*unit
		draw_colored_polygon(PackedVector2Array([anchor-edge,fold-edge,end-edge*1.3,Vector2(end)-v*.12,end+edge,fold+edge,anchor+edge]),red)
		draw_line(fold-edge,end-edge,light,maxf(.9,unit*.62),true)
	draw_line(anchor+Vector2(-2,-8)*unit,anchor+Vector2(4,9)*unit,dark,maxf(2.3,unit*7),true)
	draw_line(anchor+Vector2(-2,-8)*unit,anchor+Vector2(3,7)*unit,red,maxf(1.5,unit*4.3),true)

func run_piece(course:String,left:float,knot:int)->void:
	var t:float=g.Channel.duration(course)-left
	var pos:Vector2=g.Channel.position_at(course,t)
	if not pos.is_finite():return
	var older:Vector2=g.Channel.position_at(course,maxf(0,t-.16))
	if older.is_finite() and pos.distance_to(older)>1:
		var trail:Vector2=(older-pos).normalized()
		var side:=trail.orthogonal()*4
		draw_polyline(PackedVector2Array([pos+trail*17+side*1.6,pos+trail*4,pos+trail*17-side*1.6]),Color("#c4d3b6ba"),1.2,true)
	channel_piece(pos,29 if knot>=0 else 21,knot)

func net_shed()->void:
	var w:Dictionary=g.world
	var tucked:bool=w.get("cat_home",false)
	var bar_y:=427 if tucked else 446
	var left:=44 if tucked else 66
	var right:=74 if tucked else 164
	for x in [left,right]:
		timber(Vector2(x,bar_y-32),Vector2(x+5,bar_y+25),5)
	timber(Vector2(left-5,bar_y-14),Vector2(right+5,bar_y-14),5)
	for j in 4:
		var mesh:=PackedVector2Array()
		for i in 10:mesh.append(Vector2(lerpf(left,right,i/9.0),bar_y-12+j*4+sin(PI*i/9)*8))
		draw_polyline(mesh,Color("#6e6546"),1.25,true)
	var basket:Vector2=g.local_spots.basket.p
	draw_texture_rect_region(STREET,Rect2(basket-Vector2(16,27),Vector2(32,29)),Rect2(179,374,48,48))
	var seat:Vector2=g.local_spots.stool.p
	if w.get("stool_at","")!="":
		timber(seat+Vector2(-10,-12),seat+Vector2(-10,2),4);timber(seat+Vector2(10,-12),seat+Vector2(10,2),4)
		timber(seat+Vector2(-15,-14),seat+Vector2(15,-14),6)
	else:
		timber(seat-Vector2(11,0),seat+Vector2(11,0),6)
		for side in [-1,1]:timber(seat+Vector2(10*side,0),seat+Vector2(12*side,-14),3)
	if w.get("basket_aside",false):
		for offset in [Vector2(-10,3),Vector2(10,2),Vector2(-10,-5),Vector2(10,-6)]:
			draw_circle(g.Wharf.STOOL+offset,2.1,Color("#c4b693"),true,-1,true)
	if tucked and not w.get("bell",false):
		draw_circle(Vector2(90,451),4,Color("#dfb570"),true,-1,true)
		draw_arc(Vector2(90,447),2.5,PI,TAU,10,GOLD,1,true)

func wharf_cat()->void:
	if g.bell_cat.room!="":return
	if g.cam.x>270:return
	var p:Vector2=g.Wharf.PERCH
	var perched:=true
	if g.world.get("cat_home",false):
		p=g.Wharf.MAT;perched=false
		if g.cat_jump>0:
			var t:=clampf(1-g.cat_jump/1.45,0,1)
			var first:=t<.48
			var u:=t/.48 if first else (t-.48)/.52
			var seat:Vector2=g.Wharf.STOOL-Vector2(0,12)
			p=g.Wharf.PERCH.lerp(seat,u) if first else seat.lerp(g.Wharf.MAT,u)
			p.y-=sin(PI*u)*(21 if first else 16)
	g.bell_cat.cat_at(self,g.bell_cat.STEPS[0] if g.cat_jump>0 else g.bell_cat.SIT,p,39.0 if perched else 40.0,not perched)

# The waiting paddle turns on the peg fastened to the bridge abutment.
func ferry_board()->void:
	var foot:Vector2=g.local_spots.ferry_board.p
	var pin:=foot+Vector2(4,-40)
	draw_set_transform(foot+Vector2(4,1),0,Vector2(1,.38))
	draw_circle(Vector2.ZERO,7,Color("#362f2870"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
	timber(foot+Vector2(4,1),pin+Vector2(0,-13),6)
	timber(foot+Vector2(-3,-13),foot+Vector2(6,-24),3)
	var raised:bool=g.world.get("ferry_board_up",false)
	draw_set_transform(pin,-1.71 if raised else .10,Vector2.ONE)
	var rim:=PackedVector2Array([Vector2(-4,-8),Vector2(18,-9),Vector2(25,-6),Vector2(26,5),Vector2(21,8),Vector2(-4,7)])
	draw_colored_polygon(rim,Color("#49382d"))
	draw_colored_polygon(PackedVector2Array([Vector2(1,-6),Vector2(19,-7),Vector2(23,-5),Vector2(23,4),Vector2(20,6),Vector2(1,5)]),Color("#eddbaf") if raised else Color("#a7865c"))
	draw_line(Vector2(3,-5),Vector2(21,-6),Color("#e1bb83"),1.3,true)
	draw_line(Vector2(7,-7),Vector2(7,6),Color("#537974"),2.3,true)
	draw_line(Vector2(19,-6),Vector2(20,6),Color("#537974"),1.5,true)
	timber(Vector2(-11,0),Vector2(-1,0),3.1)
	draw_circle(Vector2.ZERO,2.4,IRON,true,-1,true)
	draw_circle(Vector2(-.5,-.5),1.1,Color("#c3b18e"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
	timber(foot+Vector2(-9,-16),foot+Vector2(17,-16),12)
	center(foot+Vector2(4,-13),"西渡",9,Color("#f2dfb0"))

func street_fixtures()->void:
	g.lost_scoop.prop(self,g)
	net_shed()
	ferry_board()
	var w:Dictionary=g.world
	# West landing. The light and the hook move independently of the backdrop.
	for i in 3:timber(Vector2(498,703+i*9),Vector2(541+i*3,699+i*9),7)
	timber(Vector2(446,626),Vector2(483,624),8)
	timber(Vector2(451,626),Vector2(452,639),4);timber(Vector2(478,625),Vector2(479,637),4)
	if not w.hook:hook_icon(Vector2(454,620),.52)
	g.duck_course.duck(self,g.duck_course.world_box(g))
	draw_rect(Rect2(467,616,10,5),Color("#d9cbb0"))
	draw_arc(Vector2(971,657),17,PI,TAU,16,Color("#766f57"),8,true)
	draw_arc(Vector2(971,657),12,PI,TAU,16,Color("#263d3e"),7,true)
	for stone in [Vector2(1050,470),Vector2(1029,511),Vector2(1007,548),Vector2(997,592),Vector2(982,628)]:
		draw_colored_polygon(PackedVector2Array([stone+Vector2(-8,1),stone+Vector2(8,-3),stone+Vector2(11,1),stone+Vector2(-6,4)]),Color("#706e5e"))
		draw_line(stone+Vector2(-8,1),stone+Vector2(8,-3),Color("#aaa68a"),1.4,true)
	timber(Vector2(530,680),Vector2(564,672),3.5)
	timber(Vector2(546,676),Vector2(558,665),2)
	timber(Vector2(548,676),Vector2(564,679),2)
	var inlet:=Vector2(1047,429)
	timber(inlet-Vector2(25,2),inlet+Vector2(22,1),10)
	draw_rect(Rect2(1064,416,13,6),Color("#b24e40"))
	# A short descent from the existing wooden dock keeps the two southern flows in view.
	draw_rect(Rect2(975,780,29,28),Color("#857e68"))
	for row in 3:draw_line(Vector2(976,782+row*9),Vector2(1004,781+row*9),Color("#aaa384"),1.6,true)
	draw_rect(Rect2(945,782,34,81),Color("#444b43"))
	for j in 7:
		var top:=783+j*11
		var stone:=PackedVector2Array([Vector2(946,top),Vector2(978,top-2),Vector2(978,top+7),Vector2(946,top+9)])
		draw_colored_polygon(stone,Color("#a29e81").darkened(.032*j))
		draw_line(stone[0],stone[1],Color("#c2b99c"),1.1,true)
		draw_line(stone[3],stone[2],Color("#676957"),1.6,true)
	timber(Vector2(978,783),Vector2(978,803),3)
	timber(Vector2(978,821),Vector2(978,840),3)
	timber(Vector2(978,782),Vector2(978,821),2)
	var gutter:=Vector2(1005,786)
	for i in 2:draw_line(gutter+Vector2(7,i*4),gutter+Vector2(-26,6+i*4),Color("#768d80"),2,true)
	gate_prop(Vector2(1453,435),w.gate_open)
func street_motion()->void:
	wharf_cat()
	var w:Dictionary=g.world
	if not w.lamp:
		var hoop:Vector2=g.landing.HOOP
		draw_set_transform(hoop,0,Vector2(1,.48))
		draw_arc(Vector2.ZERO,18,0,TAU,24,Color("#c5a270"),2.3,true)
		for i in range(-12,13,6):draw_line(Vector2(i,-10),Vector2(i+5,14),Color("#9a9d7d"),1,true)
		draw_set_transform(Vector2.ZERO)
		draw_line(hoop-Vector2(17,0),Vector2(504,760),Color("#9a8661"),2,true)
		if w.get("landing_partner",false):
			draw_polyline(PackedVector2Array([Vector2(462,574),Vector2(478,615),Vector2(487,684),Vector2(504,760)]),Color("#cfb27a"),1.6,true)
		var box:Rect2=g.landing.float_box(g)
		if g.screen=="bank_hook":box.position+=g.bank_hook.tray_shift(g)
		draw_texture_rect(g.landing.FLOAT,box,false)
	if not w.lamp or w.get("landing_branch_free",false):
		var twig:Vector2=g.bank_hook.twig(g)
		timber(twig-Vector2(9,0),twig+Vector2(15,-3),3)
		timber(twig+Vector2(3,-1),twig+Vector2(9,-8),2)
	# The source hits the post at exactly the same phase as the audible knock.
	var q:=Vector2(941,574)
	var near_hit:float=minf(absf(g.beat-.4),minf(g.beat,2.1-g.beat))
	var hit:=clampf(1-near_hit/.18,0,1) if not g.hold else 0.0
	var tip:=plank_at(q,hit)
	if g.hold:draw_line(g.hero-Vector2(0,29),tip,Color("#cab18a"),3,true)
	if g.hero.x>475 and g.hero.x<1060 and g.hero.y<663:
		if g.hold:center(q-Vector2(17,39),"〔木片停住〕",14,CREAM)
		elif near_hit<.26:center(q-Vector2(17,38),"笃",17,CREAM,true)
	shavings(Vector2(936,568),47)
	# Two distinct drains. Stone lip and arched shadow remain visible from the path.
	for i in 3:draw_line(Vector2(970+i*2,655),Vector2(948+i*3,664+sin(g.age*2+i)*2),WATER,1.5,true)
	shavings(Vector2(962,661))
	var course:String=g.Channel.course(g)
	if w.drift=="caught" and course=="":float_piece(Vector2(950,670+sin(g.age)*1.5),true)
	var inlet:=Vector2(1047,429)
	draw_line(inlet-Vector2(21,3),inlet+Vector2(14,0),WATER,3,true)
	g.rail_sieve.world_prop(self,g)
	if w.drift=="moving" and not g.rail_sieve.caught(g):
		if course!="":run_piece(course,g.float_left,w.get("float_run_knot",0))
		elif g.float_left>3:float_piece(inlet+Vector2((4.5-g.float_left)*17-16,-4),true)
	var bob:=Vector2(0,sin(g.age*1.65))
	if w.get("float_rest_north",false):channel_piece(g.Channel.WEST+bob,29,w.get("float_knot_north",0))
	if w.get("float_rest_gutter",false):channel_piece(g.Channel.SOUTH+bob,28,w.get("float_knot_gutter",0))
	if w.get("float_rest_out",false):channel_piece(g.Channel.OUT_POINTS[-1]-bob,28,w.get("float_knot_out",0))
	if float(w.get("spare_left",0))>0:run_piece(g.Channel.GUTTER,w.spare_left,-1)
	if w.get("spare_rest",false):channel_piece(g.Channel.SOUTH+Vector2(-9,-6)-bob,21,-1)
func gate_prop(p:Vector2,open:bool)->void:
	draw_rect(Rect2(p+Vector2(-62,-78),Vector2(94,81)),Color("#454238"))
	draw_rect(Rect2(p+Vector2(-27,-72),Vector2(53,72)),Color("#172a28"))
	for i in 5:timber(p+Vector2(-58+i*6,-71),p+Vector2(-58+i*6,-3),5)
	timber(p+Vector2(-68,-82),p+Vector2(35,-82),8)
	var width:=10 if open else 47
	draw_rect(Rect2(p+Vector2(-23,-64),Vector2(width,61)),Color("#634b37"))
	for i in 5:
		var x:float=-23+i*width/5.0;timber(p+Vector2(x,-62),p+Vector2(x,-31),2)
	if not open:
		draw_rect(Rect2(p+Vector2(-18,-55),Vector2(35,17)),Color("#24332e"))
		for i in 5:draw_line(p+Vector2(-16+i*8,-55),p+Vector2(-16+i*8,-38),EDGE,2,true)
		timber(p+Vector2(-18,-40),p+Vector2(21,-40),3)
	else:draw_line(p+Vector2(-20,-47),p+Vector2(-18,-22),EDGE,3,true)
func hook_icon(p:Vector2,s:float)->void:
	draw_line(p+Vector2(-28,15)*s,p+Vector2(22,-17)*s,EDGE,4*s,true)
	draw_polyline(PackedVector2Array([p+Vector2(18,-15)*s,p+Vector2(27,-19)*s,p+Vector2(29,-11)*s,p+Vector2(24,-7)*s]),Color("#b7bfb2"),maxf(1,3*s),true)

