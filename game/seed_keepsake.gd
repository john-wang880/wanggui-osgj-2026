extends RefCounted

const GIFTS:=["娘的红布条","茶伯的旧盏盖"]
const PAGES:=["knot_by_home","lid_by_tea"]
const ASK:=["rain:knot","rain:lid"]
const CLOTH:=preload("res://assets/river_token_knot.webp")
const LID:=preload("res://assets/celadon_lid.webp")
const NOTES:=["系在家门前那片碎瓦上。爹提着鱼篓，低头也能瞧见。","搁在茶铺门前的石缝旁。茶伯扫落花时就知道往边上让。"]

static func carried(g,i:int)->bool:
	return g.world.get(ASK[i],false) and not g.notes.has(PAGES[i])

static func ask(g,i:int)->void:
	if not g.notes.has(g.seed_rain.PAGES[i]) or g.notes.has(PAGES[i]):return
	g.world[ASK[i]]=true
	if i==0:
		g.say("阿芸","你爹走路，眼睛净往河上看。上回一脚就踩平了一窝葱。","拿这截红布去，系在门前的碎瓦上。他瞧见红色，总要停下来看看。")
	else:
		g.say("茶伯","我说怎么门前少了片瓦，原来给你拿去当碑啦。","这个盖子配不上盏了，搁在瓦边吧。我这把老扫帚认得它。")
	g.play_foley(g.repair_drawer.RUSTLE);g.persist()

static func ready(g,id:String)->bool:
	var i:int=g.seeds.PLACES.find(id)
	return g.room=="street" and i>=0 and carried(g,i) and g.world.get("balsam_sown",[]).has(i)

static func place(g,id:String)->void:
	if not ready(g,id):return
	var i:int=g.seeds.PLACES.find(id)
	g.fact(PAGES[i]);g.world.erase(ASK[i])
	g.play_foley(g.repair_drawer.RUSTLE if i==0 else preload("res://assets/tea_wood_tap.wav"))
	g.alert("红布条朝着河，爹一回头就能瞧见。" if i==0 else "盏盖的小耳朵，刚好能挂住一朵落花。")
	g.scene_view.effects.queue_redraw()
	g.persist()

static func street(v,g,i:int,p:Vector2)->void:
	if not g.notes.has(PAGES[i]):return
	if i==0:
		v.draw_line(p+Vector2(2,-3),p+Vector2(-1,-26),Color("#6c3a20"),2.9,true)
		v.draw_line(p+Vector2(1,-5),p+Vector2(-2,-26),Color("#dfba80"),1.,true)
		v.draw_set_transform(p+Vector2(-1,-23),-.26+.12*sin(g.age*3.))
		v.draw_texture_rect(CLOTH,Rect2(-10,-6,28,22),false)
		v.draw_set_transform(Vector2.ZERO)
	else:
		v.draw_texture_rect(LID,Rect2(p+Vector2(5,-10),Vector2(28,16)),false,Color("#30291fcc"))
		v.draw_texture_rect(LID,Rect2(p+Vector2(5,-12),Vector2(28,16)),false)
