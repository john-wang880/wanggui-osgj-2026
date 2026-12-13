extends RefCounted

# A clue is offered only if both ends are in this view. It never gives an item,
# changes testimony, or labels a landmark the player cannot actually see.
const PAIRS := [
	["family_whistle","mother","爹削的哨，家里还有谁会吹？","我吹一低一高，娘就答一高一低。小时候我总故意躲起来。"],
	["ferry_ticket","home_window","纸这么薄，哪里有一束光能穿过它？","后窗的光正落在纸上。把它举到跟前，兴许能看见纸里的纹。"],
	["rice_steamer","rice_bench","装一碗热饭，还缺什么？","碗底的水还没干，笼里就冒了热气。爹吃饭，从来怕凉。"],
	["crossed_heels","witness_post","朝水边去的这行脚印，在哪儿停了？","那行脚印到了缆桩旁便乱了。有人在这里等过船。"],
	["boatwoman","ferry_board","隔着一条河，沈娘怎么让对岸的人看见？","从沈娘坐的地方望过去，白牌一竖起来，水那头就看得见。"],
	["ferry_board","witness_post","渡口挂白牌，系船的绳子又往哪里挂？","桩上陷下去两道，一道深，一道浅。原来绳也会留下脚印。"],
	["witness_post","boatwoman","桩上两道印，谁天天摸这根桩？","沈娘系过那么多回船。要是能把两道槽拓下来，带给她看看就好了。"],
	["drift_west","outlet","浮枝打转，水是从什么地方来的？","石嘴吐出的刨花，兜了个弯才撞上那些枝条。"],
	["bridge","pear_jar","从前趴在桥栏上等的白花，是从哪儿放下水的？","那时爹把水瓢递给我，自己跑过桥去。他等在那头，我守着这口瓮。"],
	["plank","bridge","水底这声轻响，站到哪儿能听清？","一声从桥下钻出来，一声贴着石栏回来。去桥边听听。"],
	["teaman","kettle","茶伯一抬眼，就能看见什么在冒热气？","壶嘴朝外。茶伯招呼客人时，抬头就知道水开了没有。"],
	["kettle","tea_paper","这股热气飘过去，会打湿哪样东西？","拓片那头的纸边已经卷起来了。想读清楚，还是得走近些。"],
	["chengsu","douzi","程素回头望着谁？","她看豆子，豆子却只顾着看水。蹲下来，或许就能看见他眼里的东西。"],
	["xiaoman","gauze_clip","风过来的时候，小满看的是哪一点？","整片布都在动，只有木夹咬着的那一小块没动。"],
	["swatch_table","dyer","样布上的颜色，隔着哪层布又浅了一分？","薄布透了光，颜色就淡了。得把两块布放到一处才好比。"],
	["gauge","reeds","石头记得水有多高，还有什么也记得？","芦根沾泥的那道线，和石上的刻痕差不多高。"],
	["reeds","blind","想看芦丛里的鸟，又不让它们发现我……","棚子的顶也拿芦叶铺。风一吹，连棚子都藏起来了。"],
	["winch","raftpin","顺着这条绳望过去，另一头扣在哪儿？","排边的绳扣一跳，桩上那一圈也就紧了。"],
	["sheet","vat_work","这么薄的一张纸，湿的时候是个什么样？","槽里的白絮让竹帘托住，摊开了，就是那一张纸。"],
	["shed_table","shed_net","要把红线结在什么东西的眼里？","案上红线绕出的小圈，像极了网眼。爹从前也教过我打这样的结。"],
	["quay_bench","quay_tag","从案头看过去，哪样东西能认出船的来处？","船头的那块木牌，一半浸了水。要是翻过来，还能认出上头的字吗？"],
	["shortboard","longboard","哪块板和它一道搭过路？","短的那块上有两道旧印。拿长板的一头比一比，能不能合上？"],
	["lightstand","prow","灯搁在这儿，从哪里看才知道够不够高？","站在船头回望，就能看见灯火有没有被石阶挡住。"],
	["board_rim","board_socket","踏板放下去，板头该落在哪里？","对岸石槽的两条边，正对着踏板的两条边。"],
	["board_rope","board_post","绳头要往哪里绕？","木桩上磨白的那一圈，正好有一根绳子宽。"],
	["board_helper","board_pin","茶伯两手腾不开，朝我脚边指的是什么？","那截短链下还缀着一根销子。茶伯拉绳，我来管它。"],
	["yard_hem",["yard_hook0","yard_hook1"],"这只布耳，能挂到哪儿去？","钩底下那一道蓝，原来是布角滴下来的。"],
	["yard_hamper",["yard_nest0","yard_nest1"],"这两只小筐，能往哪只更大的筐里放？","檐下的筐口这么宽。小的套进大的，路上就能腾出地方。"]
]
var links := {}
var origin := -1
var found := false
var missed := false
var grip := -1
var press := Vector2.ZERO
const SLOP := 10.

func landing(lens)->bool:
	return found and lens.points[origin].id in ["rack","lamp","scoop_post"]

func net(lens)->bool:
	return landing(lens) and "scoop_post" in [lens.points[origin].id,lens.points[lens.inspected].id]

const HAUL:="把木托送进竹圈，我在低阶提缆，沈娘在上头帮我拉。一个人可拉不动。"

func start(lens, at:Vector2)->bool:
	var i:int=lens.inspected if found else lens.nearest()
	if (origin>=0 and not found) or not links.has(i) or landing(lens):return false
	grip=i
	press=at
	return true

# A small tap still walks up to the object. Crossing the slop starts
# the same question as Space, even on devices which coalesce motion.
func pull(lens,g,at:Vector2,release:bool)->void:
	var i:=grip
	if origin<0 or found:
		if press.distance_squared_to(at)<SLOP*SLOP:
			if release:
				grip=-1
				lens.walk_over(g,i)
			return
		lens.aim(lens.points[i].at)
		toggle(lens,true)
		grip=i
	lens.aim(at)
	if release:
		grip=-1
		try_point(lens,g)

func reset() -> void:
	grip = -1
	origin = -1
	found = false
	missed = false

func prepare(lens, g) -> void:
	reset()
	links.clear()
	if not g.float_sketchbook.carried(g).is_empty(): return
	var visible := {}
	for i in lens.points.size(): visible[lens.points[i].id] = i
	if g.room == "home" and g.Map.Supper.where(g.world) == "bench" and not g.world.get("father_home",false):
		add(visible, ["mother","chair","娘把桌边的什么东西摆好，又理了一遍？","筷尖都朝里。给爹留的那一双，旁边偏偏空了一块。"])
		add(visible, ["chair","rice_bench","筷子旁边，还少了什么？","凳上的青碗还在滴水。把它端过来，桌边就有三副碗筷了。"])
	if g.room=="street" and not g.world.lamp and not g.world.get("landing_in_net",false):
		var rack:="竹竿够长，钩尖又是朝里弯的。先到台边拿上它，再去低阶试试。"
		var options:=["scoop_post"]
		if not g.world.hook:
			options.append("rack")
			add(visible,["rack","lamp","长钩能伸到水里。哪样东西在水上打转？",rack])
		add(visible,["lamp",options,"那盏灯离岸太远了。有什么办法把它带回来？",rack])
		add(visible,["scoop_post","lamp","这网口比盆还大，正好能兜住什么？",HAUL])
	for pair in PAIRS:
		if pair[0] == "quay_bench" and (not g.Map.Quay.moored(g.world) or g.world.get("quay_tag_reverse",false)): continue
		if pair[0] == "rice_steamer" and g.Map.Supper.where(g.world) != "bench": continue
		if pair[0] == "witness_post" and g.notes.has("ferry_guest_pair"): continue
		add(visible,pair)

func add(visible: Dictionary, pair: Array) -> void:
	if not visible.has(pair[0]): return
	var ends := []
	var ids: Array = pair[1] if pair[1] is Array else [pair[1]]
	for id in ids:
		if visible.has(id): ends.append(visible[id])
	if not ends.is_empty():
		links[visible[pair[0]]] = {"hint":pair[2],"line":pair[3],"ends":ends}

func toggle(lens, follow := false) -> void:
	if follow and found and links.has(lens.inspected) and not landing(lens): reset()
	if origin >= 0:
		var back: int = lens.inspected if found else origin
		reset()
		lens.aim(lens.points[back].at)
		lens.card_box = lens.place_card()
	elif links.has(lens.inspected):
		origin = lens.inspected
		lens.aim(lens.points[origin].at)
		lens.card_box = lens.place_card()

func try_point(lens, g) -> void:
	var i: int = lens.nearest()
	if i == origin: return
	missed = i not in links[origin].ends
	if missed: return
	found = true
	g.play_foley(preload("res://assets/skip_plip.wav"))
	lens.aim(lens.points[i].at)
	lens.card_box = lens.place_card()
