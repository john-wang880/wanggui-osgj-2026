extends RefCounted

const MEAL=preload("res://assets/meal.png")
const CROP:=Rect2(706,470,744,230)
const PHOTO:=Rect2(74,105,812,251)
const BACK:=Rect2(697,460,190,40)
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
	held=-1;focus=0;words=""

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
	match k:
		KEY_ESCAPE:g.screen="ending";g.focus=0
		KEY_R:
			if held>=0:focus=held;held=-1;words=""
		KEY_A,KEY_LEFT,KEY_W,KEY_UP:focus=posmod(focus-1,3)
		KEY_D,KEY_RIGHT,KEY_S,KEY_DOWN:focus=posmod(focus+1,3)
		KEY_E,KEY_ENTER,KEY_SPACE:confirm(g)

static func screen_point(p:Vector2)->Vector2:
	return PHOTO.position+(p-CROP.position)/CROP.size*PHOTO.size

func click(g,at:Vector2)->void:
	if BACK.has_point(at):
		key(g,KEY_ESCAPE);return
	if not PHOTO.has_point(at) or next_seat(g.world)<0:return
	var src:=CROP.position+(at-PHOTO.position)/PHOTO.size*CROP.size
	var points:Array=DISH_AT if held<0 else BOWL_AT
	var reach:Array=DISH_REACH if held<0 else BOWL_REACH
	for i in points.size():
		var delta:Vector2=(src-points[i])/reach[i]
		if delta.length_squared()<=1:
			focus=i;confirm(g);return

func draw(v,g)->void:
	var done:=next_seat(g.world)<0
	v.draw_rect(Rect2(34,30,892,484),Color("#273a32fc"))
	v.label_text(Vector2(72,80),"桌上的第一筷",29,v.CREAM,true)
	var prompt:String="夹一筷  ·  "+dish_name(g.world,focus) if held<0 else "把"+dish_name(g.world,held)+"夹给"+FAMILY[focus]
	v.label_text(Vector2(535,78),"一家人都动了筷子" if done else prompt,21,v.GOLD,true)
	v.draw_texture_rect_region(MEAL,PHOTO,CROP)
	for seat in FAMILY.size():
		var dish:=portion(g.world,seat)
		if g.notes.has("osmanthus_home"):
			var center:=screen_point(BOWL_AT[seat])
			for petal in [Vector2(-4,-2),Vector2(3,1),Vector2(0,-4)]:v.draw_circle(center+petal,1.7,Color("#e9b749"),true,-1,true)
		if dish<0:continue
		var bowl:=screen_point(BOWL_AT[seat])
		var width:=66 if dish_name(g.world,dish,seat)=="西渡蒸鲫" else 52
		v.draw_rect(Rect2(bowl+Vector2(-width*.5,20),Vector2(width,22)),Color("#273a32eb"))
		v.center(bowl+Vector2(0,37),dish_name(g.world,dish,seat),14,v.CREAM)
	if not done:
		var at:=screen_point(DISH_AT[focus] if held<0 else BOWL_AT[focus])
		for dx in [0,7]:
			v.draw_line(at+Vector2(5+dx,-3),at+Vector2(43+dx,-37),Color("#42392d"),4,true)
			v.draw_line(at+Vector2(5+dx,-3),at+Vector2(43+dx,-37),v.GOLD,2,true)
	var line:=words
	if line=="":line="三只碗里都有了菜，饭还热着。" if done else ("娘把菜盘往桌心送了送。" if held<0 else "筷子已经夹稳了。递到哪只碗里？")
	v.wrapped_text(Vector2(75,395),line,811,20,v.CREAM,28)
	var keys:="E 回到桌边" if done else ("方向键选碗　 E 放下　 R 换菜" if held>=0 else "方向键选菜　 E 夹起")
	v.label_text(Vector2(75,486),keys,16,v.MINT)
	v.chart_button(BACK,"Esc　回到桌边")
