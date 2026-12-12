extends RefCounted

static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/heel_paper_hand.webp")
const PLACES := [Vector2(416,551),Vector2(485,581),Vector2(483,659),Vector2(443,504),Vector2(553,516)]
const ANGLES := [2.46,2.72,2.99,1.28,1.62]
const WEST_COUNT := 3
const STONE := Vector2(632,229)
const SIZE := Vector2(148,236)
const HAND_RECT := Rect2(45,67,284,424)
const HAND_MARK := Vector2(206,231)
const TAB := Rect2(20,137,128,37)
const CLOSE := Rect2(812,18,125,38)
const SAME := Rect2(585,484,154,41)
const OTHER := Rect2(757,484,177,41)
var site := -1
var clean := PackedByteArray()
var rubbing := false
var finger := Vector2.ZERO
var words := ""
var key_x := -68.
var wet_stone:Image
var wet_mask:ImageTexture
const POOL := Vector2i(116,74)

func available(g)->bool:
	return g.room=="street" and g.screen=="walk" and g.hero.x<650 and g.hero.y<772 and g.notes.has("heel_tracing") and not g.minimap.expanded and not g.punt.aboard(g) and not g.hold

func unfolded(g)->bool:return not g.world.get("heel_paper_folded",false)

func nearest(p:Vector2, radius:float)->int:
	var best := -1
	for i in PLACES.size():
		var d := p.distance_to(PLACES[i])
		if d<radius:
			best=i
			radius=d
	return best

func fold(g)->void:
	g.world["heel_paper_folded"]=unfolded(g)
	g.play_foley(g.heel_trail.RUSTLE)
	g.persist()

func tab(g)->Rect2:
	return Rect2(TAB.position+Vector2(0,144 if g.Sketch.pocket_kind(g)>=0 else 0),TAB.size)

func walk_click(g,at:Vector2)->bool:
	if not available(g):return false
	if tab(g).has_point(at):fold(g);return true
	if not unfolded(g):return false
	var p:Vector2=g.cam+at/g.zoom_factor
	var i:=nearest(p,17.)
	if i<0:return false
	if g.hero.distance_to(PLACES[i])>46.:
		g.scene_walk.route_to(g,PLACES[i])
	else:open(g,i)
	return true

func walk_key(g)->void:
	if not available(g):return
	if not unfolded(g):fold(g);return
	var i:=nearest(g.hero,46.)
	if i>=0:open(g,i)
	else:g.alert("门槛那行泥印到了岔路。走到石板上的鞋跟旁再蹲下。",2.8)

func saved(g)->int:return int(g.world.get("heel_walk_marks",0))
func noted(g,i:int)->bool:return (saved(g) & (1<<i))!=0

func open(g,i:int)->void:
	if i<0 or not available(g) or not unfolded(g) or g.hero.distance_to(PLACES[i])>46.:return
	g.scene_walk.stop()
	g.moving=false
	g.screen="heel_walk"
	site=i
	rubbing=false
	clean.resize(9)
	clean.fill(1 if noted(g,i) else 0)
	water_surface(g)
	key_x=-68.
	words="我记得这处鞋跟。" if noted(g,i) else "雨水糊住了后跟。轻轻把水抹到两边。"

func heel()->Vector2:
	return STONE+Vector2(0,71).rotated(tilt())

func tilt()->float:
	return [-.30,.20,-.15,.34,-.27][site]

func water_spot(i:int)->Vector2:
	return heel()+Vector2(((i%3)-1)*22,((i/3)-1)*13).rotated(tilt())

func can_read()->bool:
	return clean.count(1)>=7

# A single patch reflects the same rain-wet bank beneath the player.
# Removing a stroke reveals the sole through that part of the reflection.
func water_surface(g)->void:
	if can_read() and clean.count(0)==0:return
	if wet_stone==null:
		var bank:Image=g.heel_trail.PLATE.get_image()
		if bank.is_compressed():bank.decompress()
		var size:=bank.get_size()
		wet_stone=bank.get_region(Rect2i(size.x*.83,size.y*.53,size.x*.12,size.y*.13))
		wet_stone.resize(POOL.x,POOL.y,Image.INTERPOLATE_BILINEAR)
	var mask:=Image.create_empty(POOL.x,POOL.y,false,Image.FORMAT_RGBA8)
	for y in POOL.y:
		for x in POOL.x:
			var pt:=Vector2(x,y)-Vector2(POOL)*.5
			var uneven:=Vector2(pt.x/52.,(pt.y+2.*sin(pt.x*.082))/25.)
			var edge:=uneven.length()+.052*sin(pt.x*.13+pt.y*.035)+.034*sin(pt.y*.27)
			if edge>=1.:continue
			var alpha:=(1.-smoothstep(.88,1.,edge))*.92
			for i in clean.size():
				if clean[i]==0:continue
				var wiped:=Vector2((i%3-1)*22,(i/3-1)*13)
				alpha*=smoothstep(15.,29.,pt.distance_to(wiped))
			var c:=wet_stone.get_pixel(x,y).lerp(Color("#777463"),.29)
			var rim:=(1.-smoothstep(.012,.066,absf(edge-.91)))*(.54 if pt.y>0. else .24)
			c=c.lerp(Color("#eee4c5"),rim)
			c.a=alpha
			mask.set_pixel(x,y,c)
	if wet_mask==null:wet_mask=ImageTexture.create_from_image(mask)
	else:wet_mask.update(mask)

func wipe(g,from:Vector2,to:Vector2)->void:
	if from.distance_to(to)<1.:return
	var cleared:=clean.count(1)
	var previous:=can_read()
	for i in clean.size():
		if Geometry2D.get_closest_point_to_segment(water_spot(i),from,to).distance_to(water_spot(i))<27.:clean[i]=1
	if clean.count(1)!=cleared:water_surface(g)
	if not previous and can_read():
		words="鞋跟露出来了。看纸上缺掉的角，再看石板上的纹。"
		g.play_foley(g.heel_trail.RUSTLE)

func answer(g,same:bool)->void:
	if not can_read():
		words="鞋尖的纹路很像，得把后跟擦清楚。"
		return
	var mended:=site<WEST_COUNT
	if mended!=same:
		words="纸上右跟缺了一角，跟前还压着两道横绳。再看看石板上这两处。"
		return
	var marks:=saved(g)|(1<<site)
	g.world["heel_walk_marks"]=marks
	var msg:="同一个缺角。下一枚泥印往低阶去了。" if mended else "鞋跟齐全，斜纹一路朝桥。"
	if (marks & 7)==7:
		if not g.notes.has("heel_walk_west"):msg="一路都是双横绳，最后一枚停在空桩旁。去问沈娘。"
		g.fact("heel_walk_west")
	if (marks & 24)==24:
		if not g.notes.has("heel_walk_bridge"):msg="桥头这一路都是齐整的鞋跟。家门那行在岔路转了弯。"
		g.fact("heel_walk_bridge")
	leave(g)
	g.alert(msg,3.8);g.persist()

func leave(g)->void:
	rubbing=false;g.screen="walk"

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if rubbing:wipe(g,finger,at);finger=at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if rubbing:wipe(g,finger,at)
		rubbing=false
	elif CLOSE.has_point(at):leave(g)
	elif SAME.has_point(at):answer(g,true)
	elif OTHER.has_point(at):answer(g,false)
	elif Rect2(STONE-Vector2(145,151),Vector2(290,300)).has_point(at):
		rubbing=true;finger=at

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE:leave(g)
		KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
			var dir:=-1 if k in [KEY_A,KEY_LEFT] else 1
			var next:=clampf(key_x+dir*32,-68,68)
			wipe(g,heel()+Vector2(key_x,0),heel()+Vector2(next,0))
			key_x=next
		KEY_E,KEY_ENTER:answer(g,true)
		KEY_R:answer(g,false)

func ground(v,g)->void:
	for i in PLACES.size():
		var foot:Vector2=PLACES[i]
		g.heel_trail.ink(v,foot,ANGLES[i],i<WEST_COUNT,Vector2(18,29),Color("#eaddc9f4"))
		var step:=Vector2(0,-14).rotated(ANGLES[i])+Vector2(-5,1)
		g.heel_trail.ink(v,foot+step,ANGLES[i]-.04,false,Vector2(14,21),Color("#dcc8a7ac"))

func draw_hand(v,g,r:Rect2,center:Vector2,size:Vector2)->void:
	v.draw_texture_rect(HAND,r,false)
	var offset:Vector2=g.heel_trail.offset(g)*size.y/142.
	g.heel_trail.ink(v,center+offset,g.heel_trail.ink_angle(g),true,size,Color("#6b5951e3"))

func hud(v,g)->void:
	if not available(g) or g.handoff.dragging:return
	var button:=tab(g)
	v.draw_rect(button,Color("#263b31e9"))
	v.center(button.get_center()+Vector2(0,6),"收起鞋印纸" if unfolded(g) else "展开鞋印纸",15,v.CREAM)
	if not unfolded(g):return
	draw_hand(v,g,Rect2(button.position+Vector2(-1,38),Vector2(86,124)),button.position+Vector2(49,87),Vector2(23,40))
	var i:=nearest(g.hero,46.)
	if i<0:return
	var p:Vector2=(PLACES[i]-g.cam)*g.zoom_factor
	v.draw_arc(p,21.,.22,2.83,16,Color("#ffebc6c9"),1.6,true)
	v.draw_arc(p,21.,3.45,5.93,16,Color("#ffebc6c9"),1.6,true)
	var b:=Rect2(p+Vector2(22,-35),Vector2(95,27))
	v.draw_rect(b,Color("#2d4035df"));v.center(b.get_center()+Vector2(0,5),"Z　看鞋跟",14,v.CREAM)

func draw(v,g)->void:
	var plate:Texture2D=g.heel_trail.PLATE
	var half:=plate.get_height()*.5
	var source:=Rect2(plate.get_width()*(site%3)*.065,half+site*3,plate.get_width()*.81,half*.90)
	v.draw_texture_rect_region(plate,Rect2(0,0,960,475),source)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,320,72),false)
	v.label_text(Vector2(26,43),["岔路的石板","矮墙下的泥印","西渡的末一级","桥头的石板","柳桥西端"][site],23,v.CREAM,true)
	draw_hand(v,g,HAND_RECT,HAND_MARK,Vector2(114,194))
	g.heel_trail.ink(v,STONE,tilt(),site<WEST_COUNT,SIZE,Color("#504537"))
	g.heel_trail.ink(v,STONE+Vector2(123,-119),tilt()-.14,false,SIZE*.71,Color("#7f705b87"))
	if clean.count(0)>0 and wet_mask!=null:
		v.draw_set_transform(heel(),tilt(),Vector2.ONE)
		v.draw_texture_rect(wet_mask,Rect2(-Vector2(POOL)*.5,Vector2(POOL)),false)
		v.draw_set_transform(Vector2.ZERO)
	v.draw_rect(CLOSE,Color("#263a31eb"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　起身",15,v.CREAM)
	v.rect(0,471,960,69,Color("#293b32fa"))
	v.label_text(Vector2(24,498),words,16,v.CREAM)
	v.label_text(Vector2(24,525),"在石板上拖动或用 ← → 擦水",14,v.DIM)
	if can_read():
		for yes in [true,false]:
			var box:=SAME if yes else OTHER
			v.draw_rect(box,Color("#d9c79e"));v.center(box.get_center()+Vector2(0,6),"E　是同一行" if yes else "R　另一行鞋印",16,Color("#324539"))
