extends RefCounted

const LOOKOUTS={
	"fish_high":["street",Vector2(810,513),"柳桥东端的桥面"],
	"fish_low":["street",Vector2(504,753),"低阶边的系船石"],
	"pole_deck":["mill",Vector2(1260,726),"接船台上的缆圈"],
	"pole_aisle":["mill",Vector2(1140,409),"晒纸架间的缝"]
}
const BOARDS={
	"board_west":["street",Vector2(249,534),"西渡展架"],
	"board_tea":["tea",Vector2(536,449),"茶铺侧墙"]
}
const FACTS={
	"sketch_fish":"豆子画了一条扁扁的鱼，肚子底下留着水。纸边的小箭头贴着水面，指向柳桥。",
	"sketch_pole":"细高的树干只在顶上伸出一杈。纸边的箭头穿过两片白纸，中间画着豆子的眼睛。",
	"fish_seen":"我蹲在低阶上，石梁下的暗影贴着水。豆子给它添个尾巴，就成了鱼。往上几级，就是大家走的桥面。",
	"pole_seen":"从晒纸架的缝里只见一根枝杈。绕到木架边，缆绳、石座都接回来了。那是纸坊系船的杆。",
	"sketch_west":"三幅图挂在西渡。豆子拿手指在木板上开船，程素扶着最后一张纸。",
	"sketch_tea":"三幅图挂在桥东茶铺。豆子拿手指在墙上开船，程素把卷起的纸角抚平。"
}
const POCKET_CARD:=Rect2(19,102,177,158)

static func pocket_kind(g)->int:
	var kind=g.world.get("pocket_sketch",-1)
	if not kind is int or kind not in [0,1]:return -1
	return kind if g.notes.has("sketch_fish" if kind==1 else "sketch_pole") else -1

static func carry(g,kind:int)->void:
	if kind<0:g.world.erase("pocket_sketch")
	elif g.notes.has("sketch_fish" if kind==1 else "sketch_pole"):g.world["pocket_sketch"]=kind
	else:return
	g.persist()

static func turn_pocket(g)->void:
	var kind:=pocket_kind(g)
	if kind==1 and g.notes.has("sketch_pole"):carry(g,0)
	elif kind>=0:carry(g,-1)
	elif g.notes.has("sketch_fish"):carry(g,1)
	elif g.notes.has("sketch_pole"):carry(g,0)

const ORDERS=["012","021","102","120","201","210"]
const NAMES=["纸坊渡台","柳桥","西渡石阶"]
const CHILD_NAMES=["独杈树","扁扁鱼","上岸啦"]
const BACKS=["我和娘等船的地方","开船以后，桥从头顶过去","爹的鞋底落在干石板上"]
const LEGENDS=["娘牵着我在独杈树旁上船。","扁扁鱼一张嘴，船从肚皮底下钻过去！","一阶、两阶、三阶！到家啦。"]
const HELP={
	"draft":["瞧瞧纸边的箭头。","桥是坐船时看的。木杆呢？豆子提到了两张晒着的纸。","去西渡低阶系船石和纸坊晒纸架间，用 R 对草图。"],
	"look":["画里的线挨着哪一层？","桥要蹲低才看得见肚子。看杆时想想哪样东西遮住了下面。","在西渡低阶或纸坊晒纸架间按 R 对轮廓，再按 E 起身。"],
	"arrange":["豆子哪儿上船，哪儿下船？","翻到纸背看看，他记得出发、过桥和上岸。","顺序是纸坊、柳桥、西渡。E 拿起纸，A / D 移到别处，E 放下，Enter 确认。"],
	"style":["可以先看看两种画法。","让豆子的画大些，或让真实街景大些，都能带路。","A / D 切换，两种都可以。按 E 收好画。"],
	"hang":["夹牢以后，豆子会来指路。","西渡展架和茶铺侧墙只选其一。","想在这里留下就按 E，想再走走就按 Esc。"]
}
const VIEW_CAPTIONS={
	"fish_low":"水从桥脚漏过去。对着纸上的箭头，石梁的影子恰好落在鱼肚上。",
	"fish_high":"脚下是平平的石板。站这么高，哪儿看得到画里的鱼肚子？",
	"pole_aisle":"两幅纸一直垂到我肩头。隔着这道缝，只露出木杆的一杈。",
	"pole_deck":"摸得到缆绳和沉重的石座。豆子画的时候，怎么连这圈绳也没瞧见？"
}

static func spots(room:String,w:Dictionary)->Array:
	var found:Array=[]
	if not w.get("sketch_started",false):return found
	for id in LOOKOUTS:
		var b:Array=LOOKOUTS[id]
		if room==b[0]:found.append([id,b[1].x,b[1].y,b[2]])
	if w.get("sketch_ready",false):
		var site:String=w.get("sketch_site","")
		for id in BOARDS:
			var b:Array=BOARDS[id]
			if room==b[0] and (site.is_empty() or site==id):found.append([id,b[1].x,b[1].y,b[2]])
	return found

static func options(g,id:String,ordinary:Array)->Array:
	if not g.world.get("rescued",false):return ordinary
	if id=="douzi":
		var label_="看看膝上的小图"
		if g.world.get("sketch_started",false):label_="再摊开归路图"
		var result:Array=[[label_,"sketch:child"]]
		result.append_array(ordinary)
		return result
	if id in ["chengsu","father"] and g.world.get("sketch_started",false):
		var result:=ordinary.duplicate()
		result.append(["聊聊坐船回来的路","sketch:witness"])
		return result
	return ordinary

static func order(g)->String:
	var num:=clampi(int(g.world.get("sketch_order",4)),0,ORDERS.size()-1)
	return ORDERS[num]

static func knows_both(g)->bool:
	return g.notes.has("fish_seen") and g.notes.has("pole_seen")

static func open(g,mode:String)->void:
	g.screen="sketch";g.sketch_reveal=0;g.sketch_hint_level=0;g.sketch_mode=mode;g.sketch_pick=0;g.sketch_lift=-1;g.sketch_back=false;g.sketch_line="";g.moving=false
	g.renderer.queue_redraw()

static func child(g)->void:
	if not g.world.get("sketch_started",false):
		g.say("豆子","这明明是我看见的桥，他们怎么都说像条鱼？","阿澄把纸转向他：「你当时从哪一边看？」","sketch_first")
	elif not g.world.get("sketch_site","").is_empty():open(g,"read")
	elif g.world.get("sketch_ready",false):
		g.say("豆子","要是夹在我够得到的地方，我就能指给娘看。","西渡有个矮展架。茶铺靠门的侧墙，也留着一块空地方。")
	elif g.world.get("sketch_sorted",false):open(g,"style");g.sketch_pick=int(g.world.get("sketch_style",0))
	elif knows_both(g):open(g,"arrange")
	else:open(g,"draft")

static func start(g)->void:
	g.world["sketch_started"]=true;g.fact("sketch_fish");g.fact("sketch_pole")
	g.refresh_sketch_spots();open(g,"draft");g.persist()

static func witness(g)->void:
	if g.source=="chengsu":g.say("程素","我那时牵他站在晒纸架后。纸一晃，他就踮一下脚。","上岸才看全那根杆。我也差点叫它树呢。")
	else:g.say("陈和","从船舷往上瞧，先见桥底。我们天天从桥面上过，可不是两副模样。")

static func see(g,id:String)->void:
	g.sketch_subject=id
	open(g,"look" if LOOKOUTS.has(id) else ("read" if g.world.get("sketch_site","")==id else "hang"))

static func on_key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		g.screen="walk";return
	if k==KEY_H and HELP.has(g.sketch_mode):
		g.sketch_hint_level=(g.sketch_hint_level+1)%4;return
	if k!=KEY_H:g.sketch_hint_level=0
	var direction:=-1 if k in [KEY_A,KEY_LEFT] else (1 if k in [KEY_D,KEY_RIGHT] else 0)
	var confirm:=k in [KEY_E,KEY_ENTER,KEY_SPACE]
	match g.sketch_mode:
		"draft":
			if k==KEY_V:
				carry(g,1-g.sketch_pick)
				g.screen="walk"
			elif direction!=0:g.sketch_pick=1-g.sketch_pick
			elif confirm or k==KEY_R:g.screen="walk"
		"look":
			if not confirm and k!=KEY_R:return
			var id:String=g.sketch_subject
			var fact_id:String={"fish_low":"fish_seen","pole_aisle":"pole_seen"}.get(id,"")
			if fact_id.is_empty():g.sketch_line="阿澄收起纸角。换个落脚处，东西看起来兴许就不一样了。";return
			if not g.sketch_line.is_empty():g.screen="walk";return
			g.fact(fact_id);g.sketch_line="我给鱼旁边添了三级石阶。" if id=="fish_low" else "我给树杈下面补了石座和缆绳。"
			g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()
		"arrange":
			if direction!=0:g.sketch_pick=posmod(g.sketch_pick+direction,3);g.sketch_line=""
			elif k==KEY_R:
				g.sketch_back=not g.sketch_back;g.play_foley(preload("res://assets/paper_rustle.wav"))
			elif k in [KEY_E,KEY_SPACE]:
				if g.sketch_lift<0:g.sketch_lift=g.sketch_pick
				else:
					var seq:=order(g).split("")
					var lifted:String=seq[g.sketch_lift];seq.remove_at(g.sketch_lift);seq.insert(g.sketch_pick,lifted)
					g.world["sketch_order"]=ORDERS.find("".join(seq));g.sketch_lift=-1;g.persist()
					g.play_foley(preload("res://assets/paper_rustle.wav"))
			elif k==KEY_ENTER:
				if g.sketch_lift>=0:g.sketch_line="手上还拿着一张。先把它放回板上。"
				elif order(g)!="012":g.sketch_line="豆子：「我还没上船，就先过桥啦？」" if order(g)[0]!="0" else "豆子：「都上了石阶，又要走进河里呀？」"
				else:g.world["sketch_sorted"]=true;open(g,"style");g.persist()
		"style":
			if direction!=0:g.sketch_pick=1-g.sketch_pick
			elif confirm:
				g.world["sketch_style"]=g.sketch_pick;g.world["sketch_ready"]=true
				g.refresh_sketch_spots();g.say("豆子","你帮我拿一头！西渡的展架，或者茶铺门里的侧墙，哪儿夹得牢就放哪儿。");g.persist()
		"hang":
			if confirm and g.world.get("sketch_ready",false) and g.world.get("sketch_site","")=="" and BOARDS.has(g.sketch_subject):
				g.world["sketch_site"]=g.sketch_subject
				g.fact("sketch_tea" if g.sketch_subject=="board_tea" else "sketch_west")
				g.refresh_sketch_spots();open(g,"read");g.sketch_line="程素抚平纸角。豆子的指头从树杈出发，一直划到干石阶。";g.persist()
		"read":
			if direction!=0:g.sketch_pick=posmod(g.sketch_pick+direction,3);g.sketch_line=""
			elif confirm or k==KEY_R:g.screen="walk"
