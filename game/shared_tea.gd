extends RefCounted

static var WINDOW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tea_with_mother.webp")
const POTS:=[Vector2(480,401),Vector2(273,436),Vector2(670,355)]
const SIZES:=[Vector2(148,91),Vector2(98,61),Vector2(86,53)]
const HAND:=Rect2(693,272,141,65)
const NEAR_EDGE:=Rect2(160,492,245,48)
const LEAVE:=Rect2(845,15,96,31)
const POUR_RATE:=.25
const SHARE:="tea_for_two"
var brew:Dictionary={}
var amounts:=[0.0,0.0,0.0]
var sipped:=[false,false,false]
var held:=-1
var over:=-1
var selected:=2
var palm:=Vector2.ZERO
var running:=false
var words:=""

func beside(g)->bool:
	return g.room=="tea" and g.mother_walk.location=="tea" and g.mother_walk.mode in ["hand","waiting"] and g.local_spots.has("mother")

func menu(g,id:String)->void:
	if id=="mother" and beside(g):
		if g.world.has(SHARE):g.options.push_front(["回窗边，接着分茶","teatable:sit"])
		elif g.tea_counter.own(g):g.options.push_front(["和娘坐到窗边，分这碗茶","teatable:sit"])
	if id=="teaman" and g.room=="tea" and g.world.has(SHARE) and not g.tea_counter.own(g):
		g.options.append(["收回窗边剩下的茶","teatable:pack"])

func open(g)->void:
	if not beside(g):return
	var draft:Dictionary=g.world.get(SHARE,{})
	if draft.is_empty():
		if not g.tea_counter.own(g):return
		brew=g.tea_counter.cup(g).duplicate()
		amounts=[float(brew.water),0.0,0.0];sipped=[false,false,false]
		g.world.erase("lidded_tea")
	else:
		brew=draft.brew.duplicate();amounts=draft.amounts.duplicate();sipped=draft.sipped.duplicate()
	g.scene_walk.stop();g.moving=false;g.source="mother";g.screen="shared_tea"
	selected=2;rest(g);words="娘把小盏放好。「提碗到盏上头。分一点给我，你也留一口。」"

func rest(g)->void:
	held=-1;over=-1;running=false
	g.world[SHARE]={"brew":brew.duplicate(),"amounts":amounts.duplicate(),"sipped":sipped.duplicate()}
	g.persist()

func pack(g)->void:
	var draft:Dictionary=g.world.get(SHARE,{})
	if draft.is_empty() or g.tea_counter.own(g):return
	var remainder:Dictionary=draft.brew.duplicate()
	remainder.water=draft.amounts.reduce(func(a,b):return a+b,0.0)
	g.world.erase(SHARE)
	if remainder.water>.001:g.world["lidded_tea"]=remainder
	g.say("茶伯","两只小盏我来洗，剩下这些给你扣上盖。");g.persist()

func at_cup(at:Vector2)->int:
	for i in 3:
		if Rect2(POTS[i]-SIZES[i]*.5,SIZES[i]).grow(6).has_point(at):return i
	return -1

func aim(g,source:int,target:int)->void:
	held=source;over=target
	palm=POTS[source] if target<0 else POTS[target]+Vector2(-42,-71)
	if amounts[source]<=.001:words="这只已经空了。可以提起有茶的那只，匀一点回来。"
	else:words=""

func tick(g,dt:float)->void:
	if held<0 or over<0 or over==held or amounts[held]<=.0001:
		running=false;return
	# A small cup holds half the original bowl. It is always possible to pour back.
	var capacity:=float(brew.water)*(1.0 if over==0 else .66)
	var share:=minf(minf(amounts[held],maxf(0,capacity-amounts[over])),minf(dt,.15)*POUR_RATE)
	if share<=.00001:
		if running:words="盏沿满了。还有一只小盏。"
		running=false;return
	if not running:g.play_foley(g.tea_counter.WATER_SOUND)
	running=true;amounts[held]-=share;amounts[over]+=share

func sip(g,i:int)->void:
	if sipped[i]:words="这只已经尝过了，轮到另一只。";return
	var other:=3-i
	var minimum:=float(brew.water)*.09
	if amounts[i]<minimum:words="盏底还没润透，再分一点。";return
	if not sipped[other] and amounts[other]<minimum:words="娘把盏放回来。两个人都分到了，再一起尝。";return
	sipped[i]=true
	var first:bool=not sipped[other]
	var large:bool=amounts[i]>amounts[other]*1.35
	amounts[i]-=minf(amounts[i],float(brew.water)*.1)
	g.play_foley(g.tea_counter.WATER_SOUND)
	if first:
		if i==2:words="娘抿了一口。「桂花开了似的。你也尝尝。」" if brew.flowers else "娘抿了一口。「茶香出来了。你也尝尝。」"
		else:words="我捧起自己的盏。娘把手伸过来，等我递她那一盏。"
		rest(g);return
	var line:="窗外过了三条船，咱们才把茶喝完。"
	if brew.flowers:line="真有桂花香。小时候你爹也这样，先把花香匀到我盏里。"
	elif g.tea_counter.strength(brew)>.72:line="这茶有劲。下回路过，咱们给沈娘也带一碗。"
	elif large and i==2:line="你把多的留给了娘。靠这儿坐一会儿，再走。"
	held=-1;over=-1;running=false;g.world.erase(SHARE);g.fact("tea_together")
	g.source="mother";g.say("阿芸",line,"我和娘坐在窗边，慢慢喝完了余下的茶。");g.persist()

func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion and held>=0:
		var target:=at_cup(at)
		if target==held:target=-1
		over=target
		palm=at if over<0 else POTS[over]+Vector2(-42,-71)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if LEAVE.has_point(at):rest(g);g.screen="walk";return
		var picked:=at_cup(at)
		if picked>=0:aim(g,picked,-1)
	elif held>=0:
		var was:=held;rest(g)
		if (was==2 and HAND.has_point(at)) or (was==1 and NEAR_EDGE.has_point(at)):sip(g,was)

func key(g,k:Key,down:bool)->void:
	if k==KEY_W:
		if down:aim(g,0,selected)
		elif held>=0:rest(g)
		return
	if not down:return
	match k:
		KEY_A,KEY_D:
			selected=1 if k==KEY_A else 2
			if held==0:aim(g,0,selected)
		KEY_R:
			amounts[0]+=amounts[1]+amounts[2];amounts[1]=0.0;amounts[2]=0.0;rest(g);words="两盏余茶都匀回大碗了。"
		KEY_E:rest(g);sip(g,selected)
		KEY_ESCAPE:rest(g);g.screen="walk"

func bowl(v,g,i:int,p:Vector2,tilted:bool)->void:
	var size_:Vector2=SIZES[i];var tea=g.tea_counter
	var level:=clampf(float(amounts[i])/(float(brew.water)*(1.0 if i==0 else .66)),0,1)
	var lean:=.24 if tilted else 0.0
	v.draw_set_transform(p,lean,Vector2.ONE)
	v.draw_texture_rect(tea.BOWL,Rect2(-size_*.5,size_),false)
	v.draw_set_transform(Vector2.ZERO)
	if level<=.002:return
	var centre:=p+Vector2(0,size_.y*(-.17-.08*level)).rotated(lean)
	var edge:=Vector2(size_.x*(.29+.16*level),size_.y*(.112+.075*level))
	var color:=Color("#dac99a").lerp(Color("#a77532") if brew.flowers else Color("#8e873a"),tea.strength(brew))
	v.draw_set_transform(centre,lean,edge);v.draw_circle(Vector2.ZERO,1,color,true,-1,true);v.draw_set_transform(Vector2.ZERO)
	if brew.flowers and size_.x>80:
		for j in 3:tea.leaf(v,centre+Vector2((j-1)*edge.x*.35,cos(float(j)*3)*edge.y*.37),true,0)
	tea.draught(v,centre-Vector2(0,3),g.age+i,.48)

func draw(v,g)->void:
	var tea=g.tea_counter
	v.draw_texture_rect(WINDOW,Rect2(0,0,960,540),false)
	for i in [2,0,1]:
		var p:Vector2=POTS[i]
		tea.oval(v,p+Vector2(2,SIZES[i].y*.41),Vector2(SIZES[i].x*.39,4),Color("#503a2d55"))
		if held!=i:bowl(v,g,i,p,false)
	if running:
		var start:=palm+Vector2(SIZES[held].x*.43,-SIZES[held].y*.12)
		var end:Vector2=POTS[over]+Vector2(0,-SIZES[over].y*.22)
		var line:=PackedVector2Array([start,Vector2(lerpf(start.x,end.x,.69),lerpf(start.y,end.y,.23)),end])
		v.draw_polyline(line,Color("#bd9e64"),4.5,true);v.draw_polyline(line,Color("#eadbb0"),2,true)
	if held>=0:bowl(v,g,held,palm,running)
	tea.tag(v,POTS[2]+Vector2(0,46),"D  娘的盏" if not sipped[2] else "娘尝过了")
	tea.tag(v,POTS[1]+Vector2(0,49),"A  我的盏" if not sipped[1] else "我尝过了")
	if held<0:
		tea.tag(v,POTS[0]+Vector2(0,62),"W  分到"+("娘的盏" if selected==2 else "我的盏"))
	elif held==2:tea.tag(v,HAND.get_center(),"递到娘手边")
	elif held==1:tea.tag(v,NEAR_EDGE.get_center()-Vector2(0,20),"端到自己跟前")
	v.draw_rect(LEAVE,Color("#34483ee8"));v.center(LEAVE.get_center()+Vector2(0,5),"Esc  起身",15,v.CREAM)
	v.draw_rect(Rect2(0,505,960,35),Color("#283c33f2"))
	v.label_text(Vector2(15,528),words if words!="" else "把大碗提到小盏上方。要匀回去，也能提起小盏倒。",15,v.CREAM)
	v.label_text(Vector2(710,528),"E  尝所选的盏     R  匀回碗里",14,Color("#e8d8af"))
