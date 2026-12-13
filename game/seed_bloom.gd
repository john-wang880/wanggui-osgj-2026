extends RefCounted

# A trip to the other bank is our passage of time. No real clock,
# unattended timer or per-frame save is involved.
const PATHS:=["bloom:west","bloom:east"]
const Light:=preload("res://room_light.gd")
const Wing:=preload("res://seed_butterfly.gd")
const CANOPY:=Rect2(0,0,322,243)

static func across(g)->void:
	if not g.world.has("balsam_sown"):return
	var i:=0 if g.hero.x>=999. else (1 if g.hero.x<=511. else -1)
	if i<0 or g.world.get(PATHS[i],false) or not g.notes.has(g.seed_rain.PAGES[i]):return
	if not g.world.balsam_sown.has(i):return
	g.world[PATHS[i]]=true
	g.scene_view.effects.queue_redraw()
	g.persist()

static func open(g,i:int)->bool:
	return g.world.get(PATHS[i],false)

static func root(p:Vector2,i:int)->Vector2:
	return p+Vector2(13 if i==0 else 1,-2)

static func touches(g,p:Vector2,i:int,point:Vector2)->bool:
	if not open(g,i):return false
	var at:=root(p,i)
	if Rect2(at-Vector2(23,42),Vector2(46,45)).has_point(point):return true
	var wing:=Wing.at(at+Vector2(7,-27),g.age*.63,i)
	return wing.distance_squared_to(point)<16*16

static func sprout(v,at:Vector2,wind:float)->void:
	v.draw_line(at,at+Vector2(wind,-10),Color("#374023"),2.4,true)
	v.draw_line(at,at+Vector2(wind,-10),Color("#b6be66"),1.1,true)
	for face in [-1.,1.]:
		var base:=at+Vector2(wind,-7)
		var end:=base+Vector2(face*10,-5+face*2)
		var mid:=base.lerp(end,.5)
		var size:=Vector2(0,3)
		v.draw_colored_polygon(PackedVector2Array([base,mid-size,end,mid+size]),Color("#54723a"))
		v.draw_line(mid-size,end,Color("#e3d177"),1.,true)
		v.draw_line(base,end,Color("#aac85a"),1.2,true)

static func draw(v,g,i:int,p:Vector2)->void:
	if not g.notes.has(g.seed_rain.PAGES[i]):return
	var at:=root(p,i)
	var wind:=sin(g.age*2.2+i)
	Light.wash(v,at,Vector2(21,5),0,Color("#371d12b7"))
	if not open(g,i):
		sprout(v,at,wind)
		return
	Light.wash(v,at-Vector2(0,16),Vector2(40,33),0,Color("#fff88b61"))
	v.draw_set_transform(at,.036*wind,Vector2(1. if i==0 else -1.,1.))
	v.draw_texture_rect_region(g.garden.FLOWER,Rect2(-24,-40,48,42),CANOPY)
	v.draw_set_transform(Vector2.ZERO)
	# The butterfly returns to the flower, well above the marker at its foot.
	Wing.draw(v,at+Vector2(7,-27),g.age*.63,i)

static func read(g,i:int)->void:
	if open(g,i):
		g.say("阿澄","我才去了一趟桥东，第一朵就偷偷开了。" if i==0 else "桥东这株朝着西边开。隔着条河，也认得家门。")
	else:
		g.say("阿澄","两片小叶子。等我去桥东转转，回来再看你。" if i==0 else "嫩芽顶起了一小块土。我回桥西走走，回头再来看。")
