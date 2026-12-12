extends RefCounted

static var WALL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/eaves_wall.webp")
const BAMBOO:=preload("res://assets/eaves_bamboo.webp")
const FLOWER:=preload("res://assets/eaves_balsam.webp")
const DROP:=preload("res://assets/water_dip.wav")
const FOOT:=Vector2(370,434)
const PROP:=Rect2(377,381,36,49)
const SOURCE:=Vector2(258,84)
const ROOT:=Vector2(745,419)
const POT:=Rect2(682,319,124,162)
const CENTERS:=[342.0,690.0]
const DEFAULT_SLOPES:=[-.17,.17]
const HEIGHTS:=[175.0,284.0]
const HALF:=[135.0,143.0]
const MIN_X:=[235.0,474.0]
const MAX_X:=[469.0,705.0]
const BOTTOM:=486.0
const NEED:=7
const CLOSE:=Rect2(822,16,113,32)
const TURN:=Rect2(26,482,160,36)
var xs:Array=[]
var slopes:Array=[]
var drops:Array[Dictionary]=[]
var splashes:Array[Dictionary]=[]
var elapsed:=0.0
var beat:=0.0
var selected:=0
var held:=-1
var turning:=false
var grab:=0.0
var side:=1.0
var moving:=0
var highest:=0
var miss_at:=Vector2.INF

func soil(g)->int:return clampi(int(g.world.get("balsam_water",0)),0,NEED)

func restore(g)->void:
	xs.clear();slopes.clear();drops.clear();splashes.clear()
	held=-1;moving=0;beat=0;elapsed=0;highest=0;miss_at=Vector2.INF
	if g.world.get("tried_eaves",false):
		xs=g.world.get("bamboo_centers",CENTERS).duplicate()
		slopes=g.world.get("bamboo_slopes",DEFAULT_SLOPES).duplicate()

func open(g)->void:
	xs=g.world.get("bamboo_centers",CENTERS).duplicate()
	slopes=g.world.get("bamboo_slopes",DEFAULT_SLOPES).duplicate()
	g.world["tried_eaves"]=true
	selected=0;held=-1;moving=0;highest=0;miss_at=Vector2.INF
	g.persist()
	g.scene_walk.stop();g.screen="eaves_garden"

func remember(g)->void:
	g.world["bamboo_centers"]=xs.duplicate();g.world["bamboo_slopes"]=slopes.duplicate()
	g.persist()

func rest(g)->void:
	held=-1;moving=0;remember(g)

func line_y(i:int,x:float)->float:
	return HEIGHTS[i]+(x-float(xs[i]))*float(slopes[i])

func shift(i:int,x:float)->void:
	xs[i]=clampf(x,MIN_X[i],MAX_X[i])

func reverse(i:int)->void:
	var old:=float(slopes[i])
	slopes[i]=-.19 if old>0 else .19

func trough_at(at:Vector2)->int:
	for i in 2:
		if absf(at.x-xs[i])<=HALF[i]+12 and absf(at.y-line_y(i,at.x))<26:return i
	return -1

func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if held<0:return
		if turning:slopes[held]=clampf((at.y-HEIGHTS[held])/(side*HALF[held]),-.27,.27)
		else:shift(held,at.x+grab)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if held>=0:rest(g)
		return
	if CLOSE.has_point(at):rest(g);g.screen="walk";return
	if g.seeds.PEEK.has_point(at) or POT.has_point(at):g.seeds.open(g);return
	if TURN.has_point(at):reverse(selected);remember(g);return
	var i:=trough_at(at)
	if i<0:return
	selected=i;held=i;moving=0;grab=xs[i]-at.x
	turning=absf(grab)>HALF[i]*.67;side=signf(at.x-xs[i])

func key(g,k:Key,down:bool)->void:
	if not down:
		if (moving<0 and k in [KEY_A,KEY_LEFT]) or (moving>0 and k in [KEY_D,KEY_RIGHT]):rest(g)
		return
	match k:
		KEY_ESCAPE:rest(g);g.screen="walk"
		KEY_F:g.seeds.open(g)
		KEY_UP,KEY_W:selected=0;moving=0
		KEY_DOWN,KEY_S:selected=1;moving=0
		KEY_R,KEY_E,KEY_ENTER:reverse(selected);remember(g)
		KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
			moving=-1 if k in [KEY_A,KEY_LEFT] else 1
			shift(selected,xs[selected]+moving*9)

func splash(at:Vector2)->void:
	splashes.append({"at":at,"life":.36})

func land(g,d:Dictionary)->void:
	splash(Vector2(d.at.x,ROOT.y))
	var water:=soil(g)
	if water>=NEED:return
	g.world["balsam_water"]=water+1
	if water==0:g.play_foley(DROP)
	if water+1==NEED:
		g.fact("balsam_eaves");g.play_foley(DROP)
		if g.screen=="walk":g.alert("门边的凤仙喝到檐水了。")
	remember(g)

func fall(g,d:Dictionary,dt:float)->bool:
	var prev:Vector2=d.at
	d.vel.y+=dt*385
	d.at+=d.vel*dt
	for i in 2:
		if i<=int(d.last) or absf(d.at.x-xs[i])>HALF[i]:continue
		var y:=line_y(i,d.at.x)
		if prev.y<=y and d.at.y>=y:
			d.trough=i;d.last=i;d.at.y=y;d.vel=Vector2.ZERO
			return true
	if prev.y<=ROOT.y and d.at.y>=ROOT.y and absf(d.at.x-ROOT.x)<38:
		land(g,d);return false
	if d.at.y>=BOTTOM:
		highest=int(d.last)+1;miss_at=d.at;splash(Vector2(d.at.x,BOTTOM));return false
	return true

func roll(d:Dictionary,dt:float)->void:
	var i:int=d.trough
	d.vel.x=move_toward(d.vel.x,slopes[i]*810.0,dt*280)
	d.at.x+=d.vel.x*dt
	if absf(d.at.x-xs[i])>HALF[i]:
		d.trough=-1;d.vel=Vector2(d.vel.x*.19,16)
	else:d.at.y=line_y(i,d.at.x)

func step(g,dt:float)->void:
	elapsed+=dt;beat+=dt
	if beat>=.34:
		beat-=.34
		if drops.size()<36:
			drops.append({"at":SOURCE+Vector2(sin(elapsed*7)*2,0),"vel":Vector2(0,10),"trough":-1,"last":-1})
	for j in range(drops.size()-1,-1,-1):
		var d:=drops[j]
		if d.trough<0:
			if not fall(g,d,dt):drops.remove_at(j)
		else:roll(d,dt)
	for j in range(splashes.size()-1,-1,-1):
		splashes[j].life-=dt
		if splashes[j].life<=0:splashes.remove_at(j)

func tick(g,dt:float)->void:
	var here:bool=g.screen in ["eaves_garden","balsam_pod"]
	if not here and (g.screen!="walk" or g.room!="street" or xs.is_empty() or soil(g)>=NEED):return
	if here and moving!=0:shift(selected,xs[selected]+moving*dt*150)
	var left:=minf(dt,.2)
	while left>.00001:
		var part:=minf(left,1./60.)
		step(g,part);left-=part

func plant(v,box:Rect2,wet:float)->void:
	var base:=FLOWER.get_size()
	var seam:=base.y*.64
	var canopy:=box.size.y*.64*(.86+.14*wet)
	var soil_y:=box.position.y+box.size.y*.64
	var ink:=Color(.89+.11*wet,.82+.18*wet,.71+.29*wet)
	v.draw_texture_rect_region(FLOWER,Rect2(box.position.x,soil_y-canopy,box.size.x,canopy),Rect2(0,0,base.x,seam),ink)
	v.draw_texture_rect_region(FLOWER,Rect2(box.position.x,soil_y,box.size.x,box.size.y*.36),Rect2(0,seam,base.x,base.y-seam))

func street(v,g)->void:plant(v,PROP,soil(g)/float(NEED))

func support(v,i:int)->void:
	var y:float=HEIGHTS[i]+12
	var a:=Vector2(MIN_X[i]-10,y)
	var b:=Vector2(MAX_X[i]+10,y)
	v.draw_line(a+Vector2(2,3),b+Vector2(2,3),Color("#6654446d"),8,true)
	v.draw_line(a,b,Color("#886d4f"),7,true)
	v.draw_line(a-Vector2(0,3),b-Vector2(0,3),Color("#b89770"),1.5,true)
	for p in [a,b]:v.draw_circle(p,2.4,Color("#554734"),true,-1,true)

func bamboo(v,i:int)->void:
	var pivot:=Vector2(xs[i],HEIGHTS[i])
	var angle:=atan(float(slopes[i]))
	var span:float=2*HALF[i]/cos(angle)
	v.draw_set_transform(pivot+Vector2(2,6),angle)
	v.draw_texture_rect(BAMBOO,Rect2(-span*.5,-7,span,22),false,Color("#483c2f65"))
	v.draw_set_transform(pivot,angle)
	v.draw_texture_rect(BAMBOO,Rect2(-span*.5,-8,span,22),false)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_circle(pivot+Vector2(0,9),4.0,Color("#65503c"),true,-1,true)
	v.draw_circle(pivot+Vector2(-1,8),1.5,Color("#cfaf79"),true,-1,true)
	if i==selected:
		var at:=pivot+Vector2(0,18)
		v.draw_line(at,at+Vector2(2,10),Color("#934832"),2.5,true)

func water(v)->void:
	var previous:=[Vector2.INF,Vector2.INF]
	for d in drops:
		var at:Vector2=d.at
		if d.trough>=0:
			var i:int=d.trough
			if previous[i].is_finite() and at.distance_to(previous[i])<65:
				v.draw_line(previous[i],at,Color("#729c9299"),2.8,true)
			previous[i]=at
			var trail:=clampf(absf(d.vel.x)*.10,2,14)*signf(d.vel.x)
			var end:=at-Vector2(trail,trail*slopes[i])
			v.draw_line(end,at,Color("#679b9b"),3.2,true)
			v.draw_line(end-Vector2(0,1),at-Vector2(1,1.2),Color("#ebf3db"),1.2,true)
		else:
			var trail:=clampf(d.vel.y*.038,3,10)
			v.draw_line(at-Vector2(0,trail),at,Color("#60969a"),3.8,true)
			v.draw_circle(at,2.4,Color("#467e84"),true,-1,true)
			v.draw_line(at-Vector2(.7,trail),at-Vector2(.7,1),Color("#f1ffff"),1.4,true)
	for s in splashes:
		var t:float=(.36-s.life)/.36
		var c:=Color(.55,.84,.86,(1-t)*.92)
		for n in [-1,1]:
			var a:Vector2=s.at+Vector2(n*(3+t*12),-sin(t*PI)*8)
			v.draw_line(a,a+Vector2(n*2.6,-2),c,2,true)

func draw(v,g)->void:
	v.draw_texture_rect(WALL,Rect2(0,0,960,540),false)
	v.draw_texture_rect(g.piling.PAPER,Rect2(18,22,181,60),false)
	v.label_text(Vector2(38,61),"檐下的凤仙",25,Color("#354a3b"),true)
	g.testimony.button(v,CLOSE,"Esc  起身")
	for i in 2:support(v,i);bamboo(v,i)
	v.draw_set_transform(Vector2(ROOT.x,478),0,Vector2(1,.18))
	v.draw_circle(Vector2.ZERO,45,Color("#4c433d69"),true,-1,true);v.draw_set_transform(Vector2.ZERO)
	plant(v,POT,soil(g)/float(NEED));water(v)
	g.testimony.button(v,g.seeds.PEEK,"F  看果荚")
	v.draw_rect(Rect2(0,479,960,61),Color("#263e36ed"))
	g.testimony.button(v,TURN,"R  调转"+("上槽" if selected==0 else "下槽"))
	var help:="把檐水从两截竹槽引进瓦盆。"
	if soil(g)>=NEED:help="水顺着竹槽落进盆里，凤仙的叶子舒展开了。"
	elif soil(g)>0:help="水落进根边了。再留一会儿，让土喝透。"
	elif miss_at.is_finite():
		if highest<2:help="水滴落在石板上。让上一截的低端对着下一截。"
		else:help="水已经过了第二截。看看低端对着哪里。"
	v.label_text(Vector2(210,503),help,16,Color("#fff3d8"))
	v.label_text(Vector2(210,527),"拖槽身平移，拖竹梢调斜度　·　W / S 选，A / D 挪",13,Color("#c5d2bb"))
