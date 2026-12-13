extends RefCounted

const NORTH="north"
const GUTTER="gutter"
const OUT="out"
const ENTRY_TIME=1.35
const MOUTH_TIME=7.8
const BRIDGE_IN=10.95
const BRIDGE_OUT=11.85
const WEST=Vector2(554,675)
const SOUTH=Vector2(937,846)
const WEST_STEP=Vector2(516,676)
const SLABS=Vector2(1007,548)
const NORTH_TIMES=[0.0,ENTRY_TIME,MOUTH_TIME,8.65,9.55,10.95,11.85,13.15,14.30,15.6]
const NORTH_POINTS=[Vector2(1026,424),Vector2(1060,427),Vector2(965,655),Vector2(918,664),Vector2(858,626),Vector2(805,547),Vector2(636,547),Vector2(598,594),Vector2(576,652),WEST]
const GUTTER_TIMES=[0.0,1.2,2.6,4.25,5.5]
const GUTTER_POINTS=[Vector2(1008,784),Vector2(983,791),Vector2(950,797),Vector2(936,820),SOUTH]
const OUT_TIMES=[0.0,1.5,3.1,5.3,7.2]
const OUT_POINTS=[Vector2(965,655),Vector2(912,681),Vector2(891,723),Vector2(906,786),Vector2(935,862)]
const RUN=preload("res://assets/water_dip.wav")
const FACTS={
	"float_mouth":"我在茶铺墙脚亲眼看见红布先钻出石嘴，木片才翻了个身，向桥影漂去。",
	"float_west":"我在西渡拦枝上认出了北侧小渠放下的红布木浮。岸桩把它留住了。",
	"float_out":"从墙脚放的木浮沿外岸漂到南埠。它经过的这一段让我看清了下游。"
}

static func open_knot(g)->void:
	g.ribbon.prepare()
	g.knot_pick=g.world.get("float_knot",0);g.knot_flipped=false;g.screen="float_knot"
	g.renderer.queue_redraw()

static func knot_name(k:int)->String:
	return "双尾结" if k==1 else "长尾歪结"

static func knot_key(g,k:Key)->void:
	if g.ribbon.dragging and k!=KEY_ESCAPE:return
	match k:
		KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT:
			g.ribbon.dragging=false;g.ribbon.tied=true
			g.knot_pick=1-g.knot_pick
			g.ribbon.feedback="两头一样长。" if g.knot_pick==1 else "把一头多留一截。"
		KEY_R:g.knot_flipped=not g.knot_flipped
		KEY_ESCAPE:g.screen="walk"
		KEY_E,KEY_ENTER:take_knot(g)

static func take_knot(g)->void:
	g.ribbon.prepare()
	g.world.rag=true;g.world["float_knot"]=g.knot_pick;g.active="float";g.screen="walk"
	g.alert("备用木片系好了。水上那块还是原来的系法。" if g.world.drift=="moving" else "系好了。点渠口的木沿，手里的木浮就能下水。",3.4)
	g.persist()

static func slabs(g)->void:
	if course(g)==NORTH and g.world.drift=="moving" and duration(NORTH)-g.float_left<MOUTH_TIME:
		g.say("阿澄","盖石缝里有水声。一块接一块，湿缝一直排到南边石嘴。")
	else:g.say("阿澄","石板边沿长着青苔。几道湿缝贴着墙根，一路排向南边。")

static func duration(course:String)->float:
	match course:
		NORTH:return NORTH_TIMES[-1]
		GUTTER:return GUTTER_TIMES[-1]
		OUT:return OUT_TIMES[-1]
	return 4.5

static func position_at(course:String,t:float)->Vector2:
	var times:Array
	var points:Array
	match course:
		NORTH:
			if (t>=ENTRY_TIME and t<MOUTH_TIME) or (t>=BRIDGE_IN and t<BRIDGE_OUT):return Vector2.INF
			times=NORTH_TIMES;points=NORTH_POINTS
		GUTTER:times=GUTTER_TIMES;points=GUTTER_POINTS
		OUT:times=OUT_TIMES;points=OUT_POINTS
		_:return Vector2.INF
	for i in range(1,times.size()):
		if t<=times[i]:
			var u:=clampf(inverse_lerp(times[i-1],times[i],t),0,1)
			return Vector2(points[i-1]).lerp(points[i],u)+Vector2(0,sin(PI*u)*1.8)
	return points[-1]

static func course(g)->String:return g.world.get("float_course","")

static func mouth_in_sight(g)->bool:
	return g.room=="street" and g.screen=="walk" and g.hero.distance_squared_to(Vector2(983,648))<86*86

static func at_mouth(g)->bool:
	var t:=duration(NORTH)-float(g.float_left)
	return course(g)==NORTH and g.world.drift=="moving" and t>=MOUTH_TIME and t<9.55

static func witness_mouth(g)->void:
	var added:bool=g.float_sketchbook.record(g,1,int(g.world.get("float_run_knot",0)))
	if g.notes.has("float_mouth"):
		if added:g.persist()
		return
	if not g.notes.has("water"):g.world["float_proof_site"]="mouth"
	g.world["float_mouth_mark"]=g.world.get("float_run_knot",0)
	g.fact("float_mouth");g.fact("water");g.play_foley(RUN)
	g.alert(knot_name(g.world.get("float_run_knot",0))+"先冒了出来。是刚才放下的那块！",3.6);g.persist()

static func advance(g,dt:float)->void:
	if g.world.drift=="moving" and not g.rail_sieve.caught(g):
		var prior:float=duration(course(g))-g.float_left
		if not g.rail_sieve.intercept(g,prior,prior+dt):g.float_left=maxf(0,g.float_left-dt)
		if at_mouth(g) and mouth_in_sight(g):witness_mouth(g)
		if g.float_left<=0:
			g.world.drift="caught"
			if course(g)!="":
				g.world["float_rest_"+course(g)]=true
				g.world["float_knot_"+course(g)]=g.world.get("float_run_knot",0)
			g.refresh_open_hint();g.renderer.queue_redraw();g.persist()
	var spare:float=g.world.get("spare_left",0.0)
	if spare>0:
		spare=maxf(0,spare-dt);g.world["spare_left"]=spare
		if spare<=0:g.world["spare_rest"]=true;g.refresh_open_hint();g.persist()

static func release_marked(g,from:String)->void:
	if not g.world.rag:
		g.say("阿澄","手里还没有系红布的木片。北边渠沿上搁着一束。");return
	if g.world.drift=="moving":
		g.screen="walk";g.alert("上回那道红布还在水上。明沟边另搁着没系布的木片。",3.8);return
	if g.world.get("float_rest_"+from,false):
		g.screen="walk";g.alert("上一块还在西渡拦枝上。" if from==NORTH else "上一块还在南埠石阶旁。捡回来就能再试。",3.5);return
	if from==NORTH:
		g.world.erase("float_west_loose")
		g.world.erase("channel_steps")
		g.world.erase("channel_times")
		g.world["float_trip"]=int(g.world.get("float_trip",0))+1
	g.world["float_run_knot"]=g.world.get("float_knot",0)
	if from==NORTH:
		g.float_sketchbook.record(g,0,int(g.world.float_run_knot));g.fact("float_sketch_begin")
	g.world["float_course"]=from;g.world.drift="moving";g.float_left=duration(from)
	g.screen="walk";g.play_foley(RUN)
	var words:="跟上水光，踩一踩发亮的石缝。"
	if from==OUT:words="木片贴着墙脚向外漂了。"
	elif from==GUTTER:words="沿着石槽试一回。红结贴上了水。"
	g.alert(words,2.8);g.persist()

static func release_spare(g)->void:
	if float(g.world.get("spare_left",0))>0:
		g.screen="walk";g.alert("木片还在沟里，沿石槽往下看。",2.5);return
	if g.world.get("spare_rest",false):
		g.screen="walk";g.alert("刚才那块浅木片还贴在南埠的石阶边。",3);return
	g.world["spare_left"]=duration(GUTTER)
	g.screen="walk";g.play_foley(RUN);g.alert("小木片在缺角那头转了半圈，顺着明沟漂开了。",3);g.persist()

static func check_south(g)->void:
	var spare_seen:bool=g.world.get("spare_rest",false)
	var marked:bool=g.world.get("float_rest_gutter",false)
	if spare_seen or marked:
		if not g.notes.has("wrongwater"):g.world["float_gutter_mark"]=g.world.get("float_knot_gutter",0) if marked else -1
		g.fact("wrongwater")
		var marker: String=knot_name(g.world.get("float_knot_gutter",0)) if g.world.get("float_rest_gutter",false) else knot_name(g.world.get("float_run_knot",0))
		g.say("阿澄",("我的"+marker+"贴着南边石沿。") if marked else "那块缺了一角的浅木片还贴着南边石沿。","明沟从头到尾都露在外面，水一直往大河走。")
		g.world["spare_rest"]=false;g.world["float_rest_gutter"]=false
		if course(g)==GUTTER and g.world.drift=="caught":g.world.drift="none"
	else:g.say("阿澄","水沿浅槽往南埠走。槽边有几块试水用的木片。")
	g.persist()

static func take_out(g)->void:
	if g.world.get("float_rest_out",false):
		g.world["float_rest_out"]=false
		if course(g)==OUT and g.world.drift=="caught":g.world.drift="none"
		if not g.notes.has("float_out"):g.world["float_out_mark"]=g.world.get("float_knot_out",0)
		g.fact("float_out");g.say("阿澄","这块系着"+knot_name(g.world.get("float_knot_out",0))+"。我在墙脚松的手，水把它推到了南埠。");g.persist()

static func collect_west(g)->void:
	if not g.world.get("float_rest_north",false) or not g.world.get("float_west_loose",false):return
	if not g.notes.has("water"):g.world["float_proof_site"]="west"
	g.float_sketchbook.record(g,3,int(g.world.get("float_knot_north",0)))
	if not g.notes.has("float_west"):g.world["float_west_mark"]=g.world.get("float_knot_north",0)
	g.fact("float_west");g.fact("water")
	g.world["float_rest_north"]=false
	g.world.erase("float_west_loose")
	if course(g)==NORTH and g.world.drift=="caught":g.world.drift="none"
	g.say("阿澄","枝杈里挂着我的"+knot_name(g.world.get("float_knot_north",0))+"。我把木片取了回来。","从茶铺北侧放下去，原来水能把它送到西渡。");g.persist()

static func west(g)->void:
	if g.world.get("float_rest_north",false):g.west_catch.open(g)
	elif g.world.drift=="moving" and course(g)==NORTH:
		g.say("阿澄","细枝顺着回水轻轻晃。下来的木片会搁在这里。")
	else:g.say("阿澄","水推着岸边的细枝，黄叶在杈口打转。")

static func outlet(g)->void:
	if course(g)=="":
		if g.world.drift=="caught":g.fact("water");g.say("阿澄","槽里挂着我系过的红结。北渠的水确实通到这里。");g.persist()
		else:g.fact("mouth");g.say("阿澄","刨花在槽口打转，碰着石壁又被水带开。");g.persist()
		return
	if at_mouth(g):
		witness_mouth(g);g.say("阿澄","红布刚从石嘴里露头，底下那块浅木也跟出来了。")
	elif course(g)==NORTH and g.world.drift=="moving" and g.float_left>duration(NORTH)-MOUTH_TIME:
		g.screen="walk";g.alert("石嘴在吐水。顺着水面看一眼，红布还在屋底。",3.2)
	elif course(g)==NORTH:g.say("阿澄","石嘴前只剩刨花。西岸低阶上头有一簇拦枝，回水会把轻东西留下。")
	else:g.say("阿澄","石嘴还在吐刨花。刚才是在墙外放的木浮。")

static func wait_at_mouth(g)->void:
	g.screen="walk"
	if course(g)==NORTH and g.world.drift=="moving" and duration(NORTH)-g.float_left<MOUTH_TIME:
		advance(g,maxf(0,g.float_left-(duration(NORTH)-MOUTH_TIME+.35)))
		g.alert("我蹲下来，看着石嘴边的水纹。",1.7);g.persist()
	else:outlet(g)
