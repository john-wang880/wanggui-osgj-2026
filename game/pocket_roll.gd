extends RefCounted

static var CLOTH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/travelling_roll.webp")
const WASH := preload("res://assets/action_wash.tres")
const Gift:=preload("res://seed_keepsake.gd")
const PROPS:={
	Gift.GIFTS[0]:Gift.CLOTH,Gift.GIFTS[1]:Gift.LID,
	"窗前的双面画笺":preload("res://assets/route_paper.webp"),
	"荷叶包的八两豆腐":preload("res://assets/tofu_leaf_parcel.webp"),
	"缠蓝线的竹茶则":preload("res://assets/lost_tea_scoop.webp"),
	"自己抄的鱼纹纸":preload("res://assets/piling_paper.webp"),
	"荷叶粢饭团":preload("res://assets/rice_roll_packet.webp"),
	"桥头的纸燕":preload("res://assets/swallow_kite.webp"),
	"爹留下的渡条":preload("res://assets/ferry_ticket_home.webp"),
	"裹凤仙籽的手帕":preload("res://assets/balsam_cloth.webp"),
	"桂花油纸伞":preload("res://assets/umbrella_folded.webp"),"给茶伯的字条":preload("res://assets/route_paper.webp"),
	"纸包桂花":preload("res://assets/osmanthus_packet.webp"),
	"空手":preload("res://assets/roll_palm.webp"),"长钩":preload("res://assets/roll_hook.webp"),
	"木托旧灯":preload("res://assets/lamp_body.webp"),"红布木浮":preload("res://assets/roll_float.webp"),
	"小铜铃":preload("res://assets/roll_bell.webp"),"爹削的竹哨":preload("res://assets/family_whistle.webp"),
	"朱线网梭":preload("res://assets/netting_needle.webp"),"盛银鲫的鱼篓":preload("res://assets/ferry_seat_basket.webp"),
	"蓝花包袱":preload("res://assets/bundle_knot.webp"),"小满的染样":preload("res://assets/mail_packet.webp"),
	"娘的指路笺":preload("res://assets/route_paper.webp"),"扣盖的茶碗":preload("res://assets/celadon_bowl.webp")}
const LID:=preload("res://assets/celadon_lid.webp")
const FOLD:=preload("res://assets/paper_rustle.wav")
const NOTES:={
	Gift.GIFTS[0]:Gift.NOTES[0],Gift.GIFTS[1]:Gift.NOTES[1],
	"修灯时的旧纸样":"阿澄留下的补片轮廓。拿着灯时，可以把纸样铺在灯底比对。",
	"窗前的双面画笺":"从自家的后窗望出去，照着水色描的。翻过来还能画一面，带到西渡给沈娘看看。",
	"荷叶包的八两豆腐":"一杆八两刚好平，捆紧了带回家。",
	"缠蓝线的竹茶则":"蓝线绕过三圈。浅浅的竹口边缺了一角。",
	"沈娘的两段缆绳":"一段细，一段粗。拿在手里，到西渡空桩上试试。",
	"自己抄的鱼纹纸":"从旧纸坊的蓝毡上揭下来的。豆子能拿来折船，沈娘能裁成渡条。",
	"荷叶粢饭团":"自己铺米、折叶包好的粢饭。带给家人，或递给豆子尝尝。",
	"桥头的纸燕":"娘糊的沙燕，翅下两根细竹弯得恰好。在柳桥上迎着东风跑，等线紧了再松开。",
	"桂花油纸伞":"伞面画着一枝桂花。出门能挡从屋檐上斜落的水。",
	"给茶伯的字条":"娘刚写下的几行字。展开看看纸上的墨。","纸包桂花":"茶伯留的桂花，带到娘手里再拆。",
	"空手":"把手里的东西放回布囊。","长钩":"竹竿轻，钩头沉。能探到水上的木托，也能托起门闩。",
	"木托旧灯":"提梁留下了掌心的光，灯底有一道补片。","红布木浮":"一放手，它就顺水走。收回来，布尾还能再用。",
	"小铜铃":"蓝线软了。轻轻摇一声，橘子会循声抬头。","爹削的竹哨":"两根短竹，一低一高。爹认得我吹的那两声。",
	"朱线网梭":"两股朱线绕着梭舌，梭尾的小圈能套住木钉。","盛银鲫的鱼篓":"篓口扎紧了，篮底还有些水。",
	"蓝花包袱":"蓝花布包着给爹捎的东西。","小满的染样":"布包口露出一点靛蓝，小满在南市等。",
	"娘的指路笺":"娘画了沿街瞧得见的几处地方。","扣盖的茶碗":"碗沿还热。等递到人手里再揭盖。"}
var edge := preload("res://pocket_edge.gd").new()
const Ink:=preload("res://pocket_ink.gd")
const LAMP:="木托旧灯"
const PAIR:=Rect2(404,381,222,43)
const TAKE:=Rect2(435,485,122,50)
const KEEPERS:=[Vector2(727,200),Vector2(727,350)]
const PLACES:=Rect2(63,112,554,255)
const EXIT:=Rect2(828,17,112,35)
const EXAMINE:=Rect2(567,485,121,50)
const BAG_BUTTON:=Rect2(829,492,70,30)
const HELP:=Rect2(903,492,39,30)
var held:=""
var start:=Vector2.ZERO
var finger:=Vector2.ZERO
var from_loop:=-1
var moved:=false
var words:=""
var layout:Array[Rect2]=[]
var column_x:=-1.

func open(g)->void:
	edge.close()
	column_x=-1.
	cancel();words=""
	layout.clear()
	g.release_plank();g.scene_walk.stop();g.moving=false
	g.screen="bag";g.focus=maxi(0,g.menu_items().find(g.Story.ITEMS.get(g.active,"空手")))
	g.play_foley(FOLD)

func cancel()->void:
	held="";from_loop=-1;moved=false

func ties(g)->Array:
	var saved=g.world.get("pocket_ties",[])
	if not saved is Array or saved.size()!=2:return ["",""]
	return saved.duplicate()

func readable(tie,items:Array)->String:
	return str(tie) if tie is String and items.has(tie) else ""

func bind(g,item:String,slot:int)->void:
	var saved:=ties(g)
	if item=="空手" or item=="":saved[slot]="";words="把这根布耳松开了。"
	else:
		if not g.carried_items().has(item):return
		if saved[1-slot]==item:saved[1-slot]=""
		saved[slot]=item;words="把"+item+"系在"+("上" if slot==0 else "下")+"边。"
	if saved==["",""]:g.world.erase("pocket_ties")
	else:g.world["pocket_ties"]=saved
	g.play_foley(FOLD);g.persist()

func pull(g,slot:int)->void:
	var item:=readable(ties(g)[slot],g.carried_items())
	if item=="":g.alert("这根布耳空着。打开行囊，可以系上随手用的东西。");return
	g.scene_walk.stop();g.release_plank();g.use_carried(item)

func grid(count:int)->Vector2i:
	var columns:=mini(4 if count<=12 else (5 if count<=20 else 6),count)
	if count==4:columns=2
	if count in [5,6]:columns=3
	return Vector2i(columns,ceili(float(count)/columns))

func cell(index:int,count:int)->Rect2:
	if layout.size()!=count:
		layout.clear()
		column_x=-1.
		for i in count:layout.append(measure(i,count))
	return layout[index]

func measure(index:int,count:int)->Rect2:
	var design:=grid(count)
	var size_:=Vector2(minf(175,PLACES.size.x/design.x),minf(218,PLACES.size.y/design.y))
	var row:=floori(float(index)/design.x)
	var seats:=mini(design.x,count-row*design.x)
	var center:=PLACES.get_center()+Vector2((index%design.x-(seats-1)*.5)*size_.x,(row-(design.y-1)*.5)*size_.y)
	return Rect2(center-size_*.5,size_)

func row_at(at:Vector2,n:int)->int:
	for i in n:
		if cell(i,n).has_point(at):return i
	return -1

func keeper_at(at:Vector2)->int:
	for j in 2:
		if Rect2(KEEPERS[j]-Vector2(84,61),Vector2(286,115)).has_point(at):return j
	return -1

func has_detail(item:String)->bool:
	return item in ["木托旧灯","朱线网梭","小铜铃"]

func partner(g,item:String,items:Array)->String:
	if not items.has(LAMP):return ""
	if item==g.repair_drawer.ITEM:return LAMP
	if item==g.stub.ITEM and g.world.lit:return LAMP
	if item==LAMP:
		if items.has(g.repair_drawer.ITEM):return g.repair_drawer.ITEM
		if items.has(g.stub.ITEM) and g.world.lit:return g.stub.ITEM
	return ""

func pair(g,item:String,other:String)->void:
	if other=="" or item==other:return
	var paper:String=other if item==LAMP else item
	if paper==g.repair_drawer.ITEM:g.repair_drawer.compare(g,"bag")
	elif paper==g.stub.ITEM and g.world.lit:g.ticket_light.open(g,true)

func loose_ticket(g,count:int)->bool:
	return count==1 and g.room=="home" and g.local_spots.has(g.stub.ID)

func try_together(g,items:Array)->void:
	if loose_ticket(g,items.size()):
		cancel()
		g.screen="walk"
		g.scene_walk.inspect_ticket(g)
		return
	var item:String=items[g.focus]
	pair(g,item,partner(g,item,items))

func step(index:int,count:int,dir:int)->int:
	var cols:=grid(count).x
	if cols==count:return posmod(index+dir,count)
	var row:=floori(float(index)/cols)
	var target:=posmod(row+dir,grid(count).y)
	var first:=target*cols
	var nearest:=first
	if column_x<0.:column_x=cell(index,count).get_center().x
	var x:=column_x
	for i in range(first+1,mini(count,first+cols)):
		if absf(cell(i,count).get_center().x-x)<absf(cell(nearest,count).get_center().x-x):nearest=i
	return nearest

func take(g,items:Array)->void:
	if loose_ticket(g,items.size()):try_together(g,items)
	elif items.size()==1:g.screen="walk"
	else:g.use_carried(items[g.focus])

func key(g,k:Key)->void:
	if held!="":
		if k in [KEY_ESCAPE,KEY_Q]:cancel()
		return
	var items:Array=g.carried_items()
	if k not in [KEY_UP,KEY_DOWN]:column_x=-1.
	words=""
	match k:
		KEY_1,KEY_2:bind(g,items[g.focus],0 if k==KEY_1 else 1)
		KEY_R:g.inspect_carried(items[g.focus])
		KEY_F:try_together(g,items)
		KEY_E,KEY_ENTER,KEY_SPACE:take(g,items)
		KEY_ESCAPE,KEY_Q:g.screen="walk";g.focus=0
		KEY_UP,KEY_DOWN:g.focus=step(g.focus,items.size(),1 if k==KEY_DOWN else -1)
		KEY_A,KEY_LEFT,KEY_W:g.focus=posmod(g.focus-1,items.size())
		KEY_D,KEY_RIGHT,KEY_S:g.focus=posmod(g.focus+1,items.size())

func pointer(g,event:InputEventMouse,at:Vector2)->void:
	if event is InputEventMouseMotion:
		if held!="":
			finger=at
			if finger.distance_to(start)>7:moved=true
		else:
			if not PLACES.has_point(at):return
			if not layout.is_empty() and g.focus<layout.size() and layout[g.focus].has_point(at):return
			var row:=row_at(at,g.carried_items().size())
			if row>=0 and g.focus!=row:g.focus=row;words="";column_x=-1.
		return
	if not event is InputEventMouseButton:return
	column_x=-1.
	var items:Array=g.carried_items()
	if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		cancel();words="";g.focus=posmod(g.focus+(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1),items.size());return
	if event.button_index!=MOUSE_BUTTON_LEFT:return
	var loop:=keeper_at(at)
	var row:=row_at(at,items.size())
	if event.pressed:
		if EXIT.has_point(at):cancel();g.screen="walk";return
		if PAIR.has_point(at) and not partner(g,items[g.focus],items).is_empty():try_together(g,items);return
		if TAKE.has_point(at):take(g,items);return
		if EXAMINE.has_point(at) and has_detail(items[g.focus]):g.inspect_carried(items[g.focus]);return
		cancel();words="";start=at;finger=at
		if row>=0:
			if items.size()==1:take(g,items);return
			g.focus=row;held=items[row]
		elif loop>=0:
			from_loop=loop;held=readable(ties(g)[loop],items)
			if held=="":bind(g,items[g.focus],loop)
		return
	if held=="":return
	var item:=held;var old_loop:=from_loop
	var dragged:=moved or start.distance_to(at)>7
	cancel()
	if dragged:
		if loop>=0:bind(g,item,loop)
		elif old_loop>=0 and PLACES.has_point(at):bind(g,"",old_loop)
		elif row>=0 and item!=items[row]:
			if partner(g,item,items)==items[row] or partner(g,items[row],items)==item:pair(g,item,items[row])
			elif item!="空手":words="这两件放在一起，瞧不出什么来。"
	elif old_loop>=0 and old_loop==loop:g.use_carried(item)
	elif row>=0 and items[row]==item:take(g,items)

func quick_rect(slot:int)->Rect2:return Rect2(736+44*slot,490,42,34)

func walk_slot(g,at:Vector2)->int:
	if at.y < 490 or at.y >= 524 or at.x < 736 or at.x >= 822: return -1
	if not g.world.has("pocket_ties"):return -1
	var items:Array=g.carried_items();var saved:=ties(g)
	for i in 2:
		if quick_rect(i).has_point(at) and readable(saved[i],items)!="":return i
	return -1

# The same physical object can be in a large close-up or a 30px loop.
# Use filtered samples for the small silhouettes without softening the scene.
static var icons: Dictionary[Texture2D, CanvasTexture] = {}

static func icon(sprite: Texture2D) -> CanvasTexture:
	if not icons.has(sprite):
		var ink := CanvasTexture.new()
		ink.diffuse_texture = sprite
		ink.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		icons[sprite] = ink
	return icons[sprite]

func symbol(v,item:String,center:Vector2,space:Vector2,opacity:=1.0)->void:
	if item==v.g.repair_drawer.ITEM:
		v.g.repair_drawer.paper(v,center,-.08,minf(space.x/224.,space.y/194.));return
	if item==v.g.piling_lines.ITEM:
		v.g.piling_lines.pocket_symbol(v,center,space);return
	var sprite := icon(PROPS[item]);var dim:=sprite.get_size()
	if item == v.g.stub.ITEM and not v.g.notes.has("ferry_guest_pair"):
		# Both halves share a transparent canvas so their torn edges line up.
		# Outside the puzzle use just the inked half of that canvas.
		var region := Rect2(0, 0, 340, dim.y)
		var scale_ := minf(space.x / region.size.x, space.y / region.size.y)
		var paper := Rect2(center - region.size * scale_ * .5, region.size * scale_)
		v.draw_texture_rect_region(sprite, paper, region, Color(1, 1, 1, opacity))
		return
	var fit:=minf(space.x/dim.x,space.y/dim.y)
	var box:=Rect2(center-dim*fit*.5,dim*fit)
	v.draw_texture_rect(sprite,Rect2(box.position+Vector2(2,3),box.size),false,Color(.22,.19,.13,opacity*.18))
	v.draw_texture_rect(sprite,box,false,Color(1,1,1,opacity))
	if item=="爹留下的渡条" and v.g.notes.has("ferry_guest_pair"):
		v.draw_texture_rect(icon(v.g.stub.OTHERS[1]),box,false,Color(1,1,1,opacity))
	elif item=="扣盖的茶碗":
		var lid:=Rect2(Vector2(box.get_center().x-box.size.x*.36,box.position.y-1),Vector2(box.size.x*.72,box.size.y*.31))
		v.draw_texture_rect(icon(LID),lid,false,Color(1,1,1,opacity))
	elif item=="给茶伯的字条":
		for j in 3:
			var left:=box.position+box.size*Vector2(.23,.33+j*.12)
			v.draw_line(left,left+Vector2(box.size.x*(.35 if j<2 else .15),0),Color(.23,.22,.18,opacity*.8),maxf(.8,box.size.y*.026),true)
	elif item=="娘的指路笺":
		var ink:=preload("res://assets/wayside_vignettes.webp")
		v.draw_texture_rect_region(ink,Rect2(box.get_center()-box.size*.26,box.size*.52),Rect2(0,0,256,152),Color(1,1,1,opacity))

func hud(v,g)->void:
	var saved := ties(g)
	var items: Array = g.carried_items() if g.world.has("pocket_ties") else []
	var start := 827
	for i in 2:
		if not readable(saved[i], items).is_empty():
			start = int(quick_rect(i).position.x)
			break
	var quiet:bool=g.prompts.quiet(g) and g.prompts.corner!=KEY_Q and not edge.opened()
	v.Hud.bag(v,850 if quiet else start,quiet)
	var bag := BAG_BUTTON.get_center()
	if edge.opened(): v.Hud.underline(v,bag+Vector2(-3,13),32)
	v.Hud.Ink.drop(v,Vector2(904,507),v.GOLD,3)
	v.center(HELP.get_center()+Vector2(0,5),"F1",14,v.MINT)
	for i in 2:
		var item:=readable(saved[i],items)
		if item=="":continue
		var r:=quick_rect(i)
		var hot: bool = g.handoff.hover_slot == i and not g.handoff.dragging and not g.minimap.expanded
		if hot:
			v.draw_texture_rect(WASH, Rect2(616, 441, 384, 38), false)
			var tip := item + ("　·　可拖给人看" if g.handoff.ACTIONS.has(item) else "　·　点一下取用")
			v.center(Vector2(803, 465), tip, 15, v.CREAM)
			v.draw_line(r.position + Vector2(2, 0), r.position + Vector2(40, 0), v.GOLD, 2)
		if not (g.handoff.dragging and g.handoff.slot==i):symbol(v,item,r.get_center()+Vector2(5,0),Vector2(31,28))
		v.label_text(r.position+Vector2(1,13),str(i+1),12,Color("#f2dfb4"),true)

func draw(v,g)->void:
	Ink.draw(v,g,self)
