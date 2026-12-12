extends RefCounted

static var MEAL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/meal.png")
const CROP:=Rect2(286,83,1250,600)
const PHOTO:=Rect2(0,0,960,461)
const BACK:=Rect2(813,15,124,37)
const OFFERS:=[Rect2(651,494,138,34),Rect2(798,494,138,34)]
const DISHES:=["笋片","青菜","河鱼"]
const FAMILY:=["爹","娘","阿澄"]
# Points and hit areas are in the original illustration's pixel coordinates.
const DISH_AT:=[Vector2(918,644),Vector2(1038,534),Vector2(1059,623)]
const BOWL_AT:=[Vector2(823,564),Vector2(945,577),Vector2(1367,590)]
const DISH_REACH:=[Vector2(49,20),Vector2(65,20),Vector2(77,22)]
const BOWL_REACH:=[Vector2(51,25),Vector2(33,24),Vector2(43,27)]
const ANSWERS:=[
	["爹慢慢嚼着笋片：「脆的。河上可听不见这么轻的响。」","爹把菜叶卷进饭里：「嗯，还是家里的菜嫩。」","爹挑出鱼刺，搁在碗沿：「这条河里的鱼，我认得。」"],
	["娘接住筷子尖上的笋：「灶上尝过一片。坐下来吃，又是一个味儿。」","娘低头笑了：「我忙着端这盘菜，倒把自己的碗忘了。」","娘就着鱼肉扒了一口饭：「你们也吃，趁热。」"],
	["阿澄咬了一口。脆生生的笋，嚼了两下才舍得咽。","阿澄夹住一片青菜。河风吹了一路，碗边的热气熏上了脸。","阿澄把鱼肉拨进饭里，低头挑刺。爹也正和她做一样的事。"]
]

var held:=-1
var focus:=0
var words:=""
var touching:=false
var carried:=false
var start:=Vector2.ZERO
var tip:=Vector2.ZERO

static func portion(world:Dictionary,seat:int)->int:
	var tray=world.get("first_bites",{})
	if not tray is Dictionary or seat<0 or seat>=FAMILY.size():return -1
	var dish=tray.get(FAMILY[seat],-1)
	return dish if dish is int and dish>=0 and dish<DISHES.size() else -1

static func next_seat(world:Dictionary)->int:
	for seat in FAMILY.size():
		if portion(world,seat)<0:return seat
	return -1

static func dish_name(world:Dictionary,dish:int,seat:int=-1)->String:
	if dish!=2:return DISHES[dish]
	if seat<0:return "西渡蒸鲫" if world.get("carp_on_table",false) else DISHES[dish]
	return "西渡蒸鲫" if seat in world.get("quay_fish_seats",[]) else DISHES[dish]

static func journal(world:Dictionary)->String:
	var lines:=PackedStringArray()
	for seat in FAMILY.size():
		var dish:=portion(world,seat)
		if dish>=0:lines.append(FAMILY[seat]+"碗里的第一筷是"+dish_name(world,dish,seat)+"。")
	return "".join(lines)

func open(g)->void:
	if not g.world.get("supper",false):return
	g.screen="supper_serving"
	held=-1;focus=0;words="";stop_drag()

func confirm(g)->void:
	var seat:=next_seat(g.world)
	if seat<0:
		g.screen="ending";g.focus=0
	elif held<0:
		held=focus;focus=seat;words=""
	elif portion(g.world,focus)>=0:
		words=FAMILY[focus]+"已经接过一筷了。剩下的先给旁边的人。"
	else:
		var old=g.world.get("first_bites",{})
		var tray:Dictionary=old.duplicate() if old is Dictionary else {}
		tray[FAMILY[focus]]=held
		g.world["first_bites"]=tray
		words=ANSWERS[focus][held]
		if held==2 and g.world.get("carp_on_table",false):
			var served:Array=g.world.get("quay_fish_seats",[]).duplicate()
			served.append(focus);g.world["quay_fish_seats"]=served
			words=["爹尝了一口：「西渡石阶下的吧？你小的时候，就在我身边等着漂沉。」","娘笑着把鱼肉拨散：「你钓的，你看着火蒸的。这回我就坐着吃了。」","鱼肉和姜丝一起进了嘴。阿澄想起漂尖沉下去时，手心那一下轻轻的劲。"][focus]
		if focus==1 and g.notes.has("osmanthus_home"):words+=" 娘捧起碗：「你从茶铺捎的桂花，暖起来更香。」"
		if focus==0 and g.notes.has("rice_saved"):words="爹把早上留好的青碗往前送了送。"+words
		g.fact("first_bites")
		g.persist()
		held=-1;focus=0

func key(g,k:Key)->void:
	stop_drag()
	if k in [KEY_1,KEY_2]:
		g.returned_bite.open(g,k-KEY_1);return
	match k:
		KEY_ESCAPE:g.screen="ending";g.focus=0
		KEY_R:
			if held>=0:focus=held;held=-1;words=""
		KEY_A,KEY_LEFT,KEY_W,KEY_UP:focus=posmod(focus-1,3)
		KEY_D,KEY_RIGHT,KEY_S,KEY_DOWN:focus=posmod(focus+1,3)
		KEY_E,KEY_ENTER,KEY_SPACE:confirm(g)

static func screen_point(p:Vector2)->Vector2:
	return PHOTO.position+(p-CROP.position)/CROP.size*PHOTO.size

func hit(at:Vector2,seats:bool)->int:
	if not PHOTO.has_point(at):return -1
	var src:=CROP.position+(at-PHOTO.position)/PHOTO.size*CROP.size
	var points:Array=BOWL_AT if seats else DISH_AT
	var reach:Array=BOWL_REACH if seats else DISH_REACH
	for i in points.size():
		var delta:Vector2=(src-points[i])/reach[i]
		if delta.length_squared()<=1:return i
	return -1

func stop_drag()->void:
	touching=false;carried=false

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if touching:
			tip=at
			if tip.distance_to(start)>6:carried=true
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if touching and (carried or at.distance_to(start)>6):
			var seat:=hit(at,true)
			if seat>=0:
				focus=seat;confirm(g)
			else:
				held=-1;words="筷子松开，这口菜放回了盘里。"
		stop_drag();return
	if BACK.has_point(at):key(g,KEY_ESCAPE);return
	if held<0:
		for seat in 2:
			if OFFERS[seat].has_point(at) and g.returned_bite.eligible(g,seat):
				g.returned_bite.open(g,seat);return
	if next_seat(g.world)<0:return
	var picking:=held<0
	var target:=hit(at,not picking)
	if target<0:return
	focus=target;confirm(g)
	if picking:touching=true;start=at;tip=at;carried=false

func draw(v,g)->void:
	v.draw_texture_rect_region(MEAL,PHOTO,CROP)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,368,67),false)
	v.label_text(Vector2(27,44),"桌上的第一筷",26,v.CREAM,true)
	g.testimony.button(v,BACK,"Esc　回桌边")
	var done:=next_seat(g.world)<0
	for seat in FAMILY.size():
		var dish:=portion(g.world,seat)
		var bowl:=screen_point(BOWL_AT[seat])
		if g.notes.has("osmanthus_home"):
			for petal in [Vector2(-4,-2),Vector2(3,1),Vector2(0,-4)]:v.draw_circle(bowl+petal,1.7,Color("#e9b749"),true,-1,true)
		if dish>=0:g.returned_bite.draw_food(v,dish,bowl+Vector2(2,-3),22.)
	if not done:
		var seat_pick:=held>=0
		var point:=tip if carried else screen_point(BOWL_AT[focus] if seat_pick else DISH_AT[focus])
		g.returned_bite.sticks(v,point+Vector2(75,-81),point,2.5)
		if seat_pick:
			g.returned_bite.draw_food(v,held,point,26.)
			var seat:=hit(tip,true) if carried else focus
			if seat>=0 and portion(g.world,seat)<0:
				var p:=screen_point(BOWL_AT[seat])
				v.draw_arc(p+Vector2(0,4),27,.12*PI,.89*PI,20,Color("#ffe6a1"),2,true)
	v.draw_rect(Rect2(0,461,960,79),Color("#303c35"))
	var line:=words
	if line=="":line="一家人都动了筷子。" if done else ("把"+dish_name(g.world,held)+"夹给"+FAMILY[focus]+"。" if held>=0 else "娘把菜盘往桌心送了送。")
	v.label_text(Vector2(27,486),line,17,v.CREAM)
	var help:="E 回桌边" if done else ("方向键选碗 · E 放下 · R 换菜" if held>=0 else "从菜盘夹到碗里　·　方向键选择，E 夹菜")
	v.label_text(Vector2(28,521),help,15,v.MINT)
	if held<0:
		for seat in 2:
			if g.returned_bite.eligible(g,seat):g.testimony.button(v,OFFERS[seat],str(seat+1)+"　接"+FAMILY[seat]+"的菜")
