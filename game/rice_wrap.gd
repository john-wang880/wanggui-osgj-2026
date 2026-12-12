extends RefCounted

static var TABLE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/rice_wrap_table.webp")
static var LEAF:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/rice_wrap_leaf.webp")
const BITS:=[preload("res://assets/rice_wrap_rice.webp"),preload("res://assets/rice_wrap_pickle.webp"),preload("res://assets/rice_wrap_sesame.webp")]
const PACKET:=preload("res://assets/rice_roll_packet.webp")
const ITEM:="荷叶粢饭团"
const ID:="rice_steamer"
const FOOT:=Vector2(607,477)
const PROP:=Rect2(548,410,33,22)
const MAT:=Rect2(262,59,435,397)
const BED:=Rect2(340,209,276,92)
const BACK:=Rect2(825,16,112,34)
const DISHES:=[Vector2(81,208),Vector2(845,162),Vector2(849,342)]
const NAMES:=["糯米饭","咸菜","芝麻糖"]
const TASTES:=["白糯米","咸菜","芝麻糖","咸菜芝麻糖"]
const EDGES:=[Rect2(265,178,72,166),Rect2(620,178,72,166)]
var tool:=-1
var pressed:=false
var folding:=-1
var finger:=Vector2.ZERO
var start:=Vector2.ZERO
var cursor:=0
var keyboard:=false
var words:=""

func parcel(g)->bool:return g.world.has("wrapped_rice")
func taste(g)->String:return TASTES[clampi(int(g.world.get("wrapped_rice",0)),0,3)]

func menu(g,id:String)->void:
	if id=="mother" and g.room=="home" and not parcel(g):
		g.options.append(["接着包灶上的粢饭" if g.world.has("rice_work") else "跟娘包一团路上吃的粢饭","ricewrap:make"])
	if id in ["mother","father","douzi"] and parcel(g):
		if not g.rice_split.half_left(g):
			g.options.append(["递上我自己包的粢饭团","ricewrap:give"])
			g.options.append(["分一份粢饭给"+str(g.rice_split.NAMES[id]),"ricewrap:split"])
		else:g.options.append(["递上留下的那份粢饭","ricewrap:give"])

func open(g)->void:
	if parcel(g):inspect(g);return
	if not g.world.has("rice_work"):g.world["rice_work"]={"rice":0,"left":false,"right":false}
	cancel();tool=-1;words="";cursor=0;keyboard=false
	g.scene_walk.stop();g.screen="rice_wrap"

func inspect(g)->void:
	if g.rice_split.half_left(g):
		g.say("阿澄","荷叶里还留着一份"+taste(g)+"粢饭，折好就能带走。")
	elif g.rice_split.divided(g):g.say("阿澄","饭团从我掰的地方分开了，两份都还裹在叶子里。")
	else:g.say("阿澄","荷叶里是我包的"+taste(g)+"粢饭。一手捧着还有些暖，正好给人留着。")

func give(g,id:String)->void:
	if not parcel(g) or id not in g.rice_split.NAMES:return
	if g.rice_split.divided(g):
		g.rice_split.open(g,id);return
	var fillings:=clampi(int(g.world.wrapped_rice),0,3)
	var split:Dictionary=g.world.get(g.rice_split.FIELD,{})
	var first:String=split.get("first","")
	if first!="" and first!=id and not g.notes.has("rice_two_people"):
		g.world["rice_shared_pair"]=[first,id];g.fact("rice_two_people")
	g.world.erase(g.rice_split.FIELD);g.world.erase("wrapped_rice")
	var slot:int=g.pocket.ties(g).find(ITEM)
	if slot>=0:g.pocket.bind(g,"",slot)
	serve(g,id,fillings,first!="")

func serve(g,id:String,fillings:int,portion:=false)->void:
	var line:String
	var who:String
	match id:
		"father":
			who=g.local_spots[id].label;line=["白糯米最香。以前抱你过桥，你总要从我手里掰一口。","你还记得给我搁咸菜。我出船带的就是这个味。","是甜的。上回吃芝麻糖，还是你娘送到船边来的。","芝麻糖里还有咸菜？我咬第二口才尝出是你包的。"][fillings]
		"douzi":
			who="豆子";line=["给我的吗？那我慢慢嚼，娘说白米饭越嚼越甜。","咸菜咔嚓一下！我留一半给娘听。","有芝麻糖！我用叶子接着，掉一粒都舍不得。","先吃到甜的，又碰着咸菜。你教我也包一个吧！"][fillings]
		"mother":
			who="阿芸";line=["一粒馅也没放呀。好，那娘就尝尝米本来的甜。","咸菜脆，米又软。你爹出船就爱带这样的。","你小时候光挑芝麻糖吃。如今倒知道把甜的裹在里头了。","这头咸，那头甜。好，我从你折得最齐的那头咬。"][fillings]
		_:return
	if portion:
		var bites:Dictionary={
			"mother":["我这份是白饭。嚼两下，米里就有甜味了。","咸菜在我这边，脆生生的。米粒还黏在荷叶上呢。","这一口咬着了芝麻糖。回头我也给你包一团甜的。","这份两样馅都尝得出。慢点吃，别掉到衣襟上。"],
			"father":["白糯米暖胃。我正惦记家里这一口。","我这份咬到了咸菜。出船带它，正对胃口。","芝麻是甜的。你娘从前也给我船上捎过。","甜里带咸。你把家里两只碟子的味道都带来了。"],
			"douzi":["我这份净是软米！等我慢慢嚼。","我咬到一块脆的咸菜，你听见没有？","这边有芝麻糖！我用荷叶兜着吃。","先甜一口，再嚼出咸菜。你是怎么把馅放成这样的？"]}
		line=bites[id][fillings]
	g.fact("rice_shared");g.say(who,line);g.persist()

func cancel()->void:
	pressed=false;folding=-1

func close(g)->void:
	cancel();g.persist();g.screen="walk"

func at_cell(at:Vector2)->int:
	if not BED.has_point(at):return -1
	var p:Vector2=(at-BED.position)/46.
	return floori(p.x)+6*floori(p.y)

func center_cell(i:int)->Vector2:
	return BED.position+Vector2((i%6+.5)*46,(floori(i/6.)+.5)*46)

func spread(w:Dictionary)->bool:
	var mask:=int(w.rice)
	var count:=0
	for i in 12:count+=(mask>>i)&1
	return count>=8 and ((mask|(mask>>6))&63)==63

func paint(g,a:Vector2,b:Vector2)->void:
	var n:=maxi(1,ceili(a.distance_to(b)/14.))
	var w:Dictionary=g.world.rice_work
	for j in range(n+1):
		var c:=at_cell(a.lerp(b,float(j)/n))
		if c>=0:w.rice=int(w.rice)|(1<<c)
	words=""

func folded(w:Dictionary)->bool:return w.left or w.right

func put(g,at:Vector2)->void:
	var w:Dictionary=g.world.rice_work
	if folded(w) or tool not in [1,2]:return
	var c:=at_cell(at)
	if c<0 or (int(w.rice)&(1<<c))==0:
		words="馅要落在米饭上，荷叶里才裹得住。";return
	w[NAMES[tool]]=at;words="";g.persist()

func finish(g)->void:
	var work:Dictionary=g.world.rice_work
	g.world["wrapped_rice"]=(1 if work.has(NAMES[1]) else 0)+(2 if work.has(NAMES[2]) else 0)
	g.rice_split.record(g,work)
	g.world.erase("rice_work");cancel()
	var slots:Array=g.pocket.ties(g)
	if not slots.has(ITEM) and slots.has(""):g.pocket.bind(g,ITEM,slots.find(""))
	g.fact("rice_packed");g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.screen="rice_parcel";g.persist()

func fold(g,side:int)->void:
	var w:Dictionary=g.world.rice_work
	if not spread(w):
		words="两头都要有米，摊成宽宽的一条才好包。";return
	w["left" if side==0 else "right"]=true;words="";tool=-1
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	if w.left and w.right:finish(g)
	else:g.persist()

func dish(at:Vector2)->int:
	for i in 3:
		var radius:=Vector2(132,125) if i==0 else Vector2(85,78)
		if ((at-DISHES[i])/radius).length()<1:return i
	return -1

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if pressed and folding<0 and tool==0:paint(g,finger,at)
		finger=at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	keyboard=false
	if not e.pressed:
		if not pressed:return
		if folding>=0:
			var side:=folding
			if (at.x-start.x)*(1 if side==0 else -1)>66:fold(g,side)
			else:words="捏住叶边，往米饭中间折。"
		elif tool==0:paint(g,finger,at)
		elif dish(at)!=tool:put(g,at)
		cancel();g.persist();return
	if BACK.has_point(at):close(g);return
	if g.screen=="rice_parcel":
		if Rect2(315,150,330,210).has_point(at):close(g)
		return
	var w:Dictionary=g.world.rice_work
	start=at;finger=at
	for side in 2:
		if EDGES[side].has_point(at) and not w["left" if side==0 else "right"]:
			folding=side;pressed=true;words="";return
	if folded(w):return
	var i:=dish(at)
	if i>=0:tool=i;words=""
	if tool<0:return
	pressed=true
	if tool==0:paint(g,at,at)

func key(g,k:Key,echo:bool)->void:
	if k==KEY_ESCAPE:close(g);return
	if g.screen=="rice_parcel":
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:close(g)
		return
	keyboard=true
	if k in [KEY_Q,KEY_R]:
		if not echo:fold(g,0 if k==KEY_Q else 1)
		return
	if folded(g.world.rice_work):return
	if k in [KEY_1,KEY_2,KEY_3]:tool=k-KEY_1;words=""
	match k:
		KEY_LEFT,KEY_A:cursor=maxi(0,cursor-1)
		KEY_RIGHT,KEY_D:cursor=mini(11,cursor+1)
		KEY_UP,KEY_W:cursor=maxi(0,cursor-6)
		KEY_DOWN,KEY_S:cursor=mini(11,cursor+6)
		KEY_ENTER,KEY_SPACE,KEY_E:
			if tool==0:paint(g,center_cell(cursor),center_cell(cursor));g.persist()
			elif tool>0:put(g,center_cell(cursor))

func mark(v,p:Vector2,s:String)->void:
	var width:float=v.SANS.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+24
	var rect:=Rect2(p-Vector2(width*.5,15),Vector2(width,26))
	v.draw_rect(Rect2(rect.position+Vector2(1,2),rect.size),Color("#34251444"))
	v.draw_texture_rect(preload("res://assets/piling_paper.webp"),rect,false)
	v.center(p+Vector2(0,4),s,15,Color("#493c2e"),true)

func side_leaf(v,side:int,amount:float)->void:
	if amount<=0:return
	var w:=MAT.size.x*.35
	var cut:=MAT.position.x+w if side==0 else MAT.end.x-w
	var src_x:=0. if side==0 else LEAF.get_width()*.65
	var src:=Rect2(src_x,0,LEAF.get_width()*.35,LEAF.get_height())
	var end_x:=lerpf(-w,w*.90,amount) if side==0 else lerpf(w,-w*.9,amount)
	if absf(end_x)<1:return
	v.draw_set_transform(Vector2(cut,MAT.position.y),0,Vector2(-1 if (side==0 and end_x>0) or (side==1 and end_x<0) else 1,1))
	var x:float=-absf(end_x) if side==0 else 0.
	v.draw_texture_rect_region(LEAF,Rect2(x,-2*amount,absf(end_x),MAT.size.y),src,Color("#b9b485"))
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	v.draw_texture_rect(TABLE,Rect2(0,0,960,540),false)
	var packed:bool=g.screen=="rice_parcel"
	g.testimony.button(v,BACK,"Esc  离桌")
	if packed:
		v.draw_texture_rect(PACKET,Rect2(329,178,303,155),false)
		mark(v,Vector2(480,364),taste(g)+"粢饭")
	else:
		var w:Dictionary=g.world.rice_work
		var moving:=[0.,0.]
		for side in 2:
			if w["left" if side==0 else "right"]:moving[side]=1.
			elif folding==side:moving[side]=clampf((finger.x-start.x)*(1 if side==0 else -1)/86.,0.,1.)
		# Redraw only the flat area; the turning edges above the filling use the same leaf veins.
		var x1:=.35 if moving[0]>0 else 0.
		var x2:=.65 if moving[1]>0 else 1.
		v.draw_texture_rect_region(LEAF,Rect2(MAT.position+Vector2(x1*MAT.size.x,0),Vector2((x2-x1)*MAT.size.x,MAT.size.y)),Rect2(x1*LEAF.get_width(),0,(x2-x1)*LEAF.get_width(),LEAF.get_height()))
		for i in 12:
			if (int(w.rice)&(1<<i))==0:continue
			var p:=center_cell(i)+Vector2(sin(i*5.)*3,cos(i*3.)*3)
			v.draw_texture_rect(BITS[0],Rect2(p-Vector2(37,30),Vector2(74,60)),false)
			if i<6 and (int(w.rice)&(1<<(i+6)))!=0:
				var seam:=p+Vector2(4,21)
				v.draw_texture_rect(BITS[0],Rect2(seam-Vector2(33,21),Vector2(66,42)),false)
			if i%6<5 and (int(w.rice)&(1<<(i+1)))!=0:
				var seam:=p+Vector2(21,3)
				v.draw_texture_rect(BITS[0],Rect2(seam-Vector2(26,21),Vector2(52,42)),false)
		for i in [1,2]:
			if w.has(NAMES[i]):
				var at:Vector2=w[NAMES[i]]
				for d in [Vector2(-17,3),Vector2(0,-2),Vector2(17,3)]:
					var c:=at_cell(at+d)
					if c>=0 and (int(w.rice)&(1<<c))!=0:v.draw_texture_rect(BITS[i],Rect2(at+d-Vector2(18,13),Vector2(36,26)),false)
		for side in 2:side_leaf(v,side,moving[side])
		if not folded(w):
			for i in 3:mark(v,DISHES[i]+Vector2(0,99 if i==0 else 68),str(i+1)+"  "+NAMES[i])
		if keyboard and tool>=0 and not folded(w):v.draw_arc(center_cell(cursor),24,0,TAU,40,Color("#fff1ba"),2,true)
		if pressed and folding<0 and tool>=0:
			v.draw_texture_rect(BITS[tool],Rect2(finger-Vector2(21,15),Vector2(42,30)),false)
	var help:=words
	if packed:help="包好了。当面给娘、爹或豆子，可以整团递过去，也可以掰一份。"
	elif help=="":
		var w:Dictionary=g.world.rice_work
		if folded(w):help="一头已经收住。捏住另一边荷叶，朝米饭折过来。"
		elif spread(w):help="可以裹白饭，也可以从碟里挟馅。捏住左右叶边往里折，就包好了。"
		else:help="从笼里取糯米，在叶子中间横着铺，摊成两指宽的一长条。"
	v.draw_rect(Rect2(0,476,960,64),Color("#2b3229ee"))
	v.label_text(Vector2(30,504),help,18,Color("#fff1d6"))
	var keys:="点饭团或按 E 收进行囊" if packed else "1 糯米　2 咸菜　3 芝麻糖　　 方向键移位 · E 放下　　 Q / R 折左、右叶边"
	v.label_text(Vector2(31,528),keys,13,Color("#d2d0b6"))
