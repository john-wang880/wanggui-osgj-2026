extends RefCounted
const Sill:=preload("res://doorstep_call.gd")
const Heel=preload("res://heel_trail.gd")
const Skiff=preload("res://river_skiff.gd")
const Punt=preload("res://reed_punt.gd")
const Court=preload("res://drying_court.gd")
const Hinge=preload("res://hinge_lane.gd")
const Quay=preload("res://inner_quay.gd")
const Shed=preload("res://net_shed.gd")
const Sketch=preload("res://return_sketch.gd")
const Loft=preload("res://dye_loft.gd")
const Wharf=preload("res://wharf_life.gd")
const Mill=preload("res://paper_mill.gd")
const Ground=preload("res://floors.gd")
const South=preload("res://southern_paths.gd")
const FAMILY_WALK:=["home","street","tea","market"]
const OUTDOORS=["street","alley","market","marsh","mill","shed","quay","hinge","court"]
const Stair=preload("res://alley_stair.gd")
const ALLEY_ZONES=[Rect2(52,589,1420,132),Rect2(468,562,94,90),Rect2(1237,505,87,103)]+Stair.TREADS
const WEST_STEPS=Rect2(487,676,43,66)
const GATE=Rect2(1429,397,55,46)
const GATE_OPENING_Y:=430.0
const QUAY_APPROACH=Rect2(939,352,41,91)
static var floors:Dictionary=pack_floors()
static func pack_floors()->Dictionary:
	var result:Dictionary={}
	for id in Ground.FLOORS:
		var polys:Array[PackedVector2Array]=[]
		for poly in Ground.FLOORS[id]:polys.append(PackedVector2Array(poly))
		result[id]=polys
	result["hinge"]=Hinge.floors
	result["market"]=South.market_polys
	result["marsh"]=South.marsh_paths()
	return result
const Supper=preload("res://supper_place.gd")
const NAMES={"court":"染坊晒廊","hinge":"后渠北廊","quay":"背侧内埠","shed":"船娘棚屋","loft":"染坊楼廊","mill":"旧纸坊","home":"阿澄家","street":"柳桥水街","tea":"桥东茶铺","alley":"茶铺后巷","market":"南市桥埠","marsh":"芦湾环堤"}
const SIZE={"court":Vector2(1536,1024),"hinge":Vector2(1536,1024),"quay":Vector2(1536,1024),"shed":Vector2(1536,1024),"loft":Vector2(1536,1024),"mill":Vector2(1536,1024),"street":Vector2(1536,1024),"home":Vector2(768,1024),"tea":Vector2(768,1024),"alley":Vector2(1536,1024),"market":Vector2(1536,1024),"marsh":Vector2(1536,1024)}
const SPAWN={"court":Vector2(1385,407),"hinge":Vector2(78,511),"quay":Vector2(47,337),"shed":Vector2(110,566),"loft":Vector2(194,696),"mill":Vector2(101,579),"home":Vector2(372,575),"street":Vector2(315,465),"tea":Vector2(382,842),"alley":Vector2(146,710),"market":Vector2(450,285),"marsh":Vector2(118,90)}
static func point(id:String,x:float,y:float,label:String,person:=false)->Dictionary:
	return {"id":id,"p":Vector2(x,y),"label":label,"person":person}
static func objects(room:String,world:Dictionary)->Array:
	var result:=base_objects(room,world)
	for b in preload("res://caltrop_yoke.gd").spots(room,world):result.append(point(b[0],b[1].x,b[1].y,b[2]))
	if room=="street" and Sill.waiting(world):
		result.append(point(Sill.ID,Sill.FOOT.x,Sill.FOOT.y,"阿芸",true))
	var outing:Dictionary=world.get("mother_walk",{})
	if room=="home" and outing.get("room","")!=room and outing.get("room","") in FAMILY_WALK and outing.get("mode","")=="waiting":result=result.filter(func(b):return b.id!="mother")
	if outing.get("room","")==room and room in FAMILY_WALK:
		var at:Vector2=outing.at
		if room!="home":result.append(point("mother",at.x,at.y,"阿芸",true))
		else:
			for b in result:
				if b.id=="mother":b.p=at
	if room=="home":
		var drawer:=preload("res://repair_drawer.gd")
		result.append(point(drawer.ID,drawer.FOOT.x,drawer.FOOT.y,"柜上的修灯抽屉"))
		if world.get("tofu_home",false):
			var fresh:=preload("res://tofu_scale.gd")
			result.append(point(fresh.HOME,583,507,"灶边的青盘" if world.has("tofu_fried") else ("灶边的铁锅" if world.has("tofu_frying") else "灶边的荷叶包")))
		var rice:=preload("res://rice_wrap.gd")
		result.append(point(rice.ID,rice.FOOT.x,rice.FOOT.y,"桌上的糯米蒸笼"))
		if not world.get("home_stub",false):
			var stub:=preload("res://ferry_ticket.gd")
			result.append(point(stub.ID,stub.FOOT.x,stub.FOOT.y,"饭桌角的半张渡条"))
		if not world.get("oil_umbrella",false):
			var base:=preload("res://eaves_umbrella.gd").HOME_BASE
			result.append(point("home_umbrella",base.x,base.y,"门边的油纸伞"))
		if not world.get("family_whistle",false):
			var whistle:=preload("res://family_whistle.gd").FOOT
			result.append(point("family_whistle",whistle.x,whistle.y,"床沿的竹哨"))
		var chest:=preload("res://travel_bundle.gd").FOOT
		result.append(point("bundle_chest",chest.x,chest.y,"床头的旧木箱"))
	if room=="street":
		for p in preload("res://bridge_lost_scoop.gd").spots(world):result.append(point(p[0],p[1].x,p[1].y,p[2]))
		if not world.get("swallow_kite",false):
			var kite:=preload("res://swallow_kite.gd")
			result.append(point(kite.ID,kite.FOOT.x,kite.FOOT.y,"桥栏上的纸燕"))
		var toy:=preload("res://shuttlecock.gd")
		result.append(point(toy.ID,toy.FOOT.x,toy.FOOT.y,"石板上的花毽"))
		var skip:=preload("res://stone_skip.gd")
		result.append(point(skip.ID,skip.FOOT.x,skip.FOOT.y,"临水石阶上的扁石片"))
		var bare:Vector2=preload("res://witness_chart.gd").FOOT
		var seeds:=preload("res://balsam_seeds.gd")
		for i in 2:
			if seeds.shows(world,i):result.append(point(seeds.PLACES[i],seeds.FEET[i].x-27,seeds.FEET[i].y+6,seeds.NAMES[i]))
		var jar:=preload("res://pear_dipper.gd")
		result.append(point(jar.JAR,jar.FOOT.x,jar.FOOT.y,"白花下接一瓢春天"))
		var flower:=preload("res://eaves_garden.gd").FOOT
		result.append(point("eaves_flower",flower.x,flower.y,"檐下的凤仙"))
		result.append(point("witness_post",bare.x,bare.y,"西渡的空桩"))
		var hoop:=preload("res://bridge_hoop.gd")
		var hoop_at:Vector2=world.get(hoop.ID,{}).get("at",hoop.START)
		result.append(point(hoop.ID,hoop_at.x,hoop_at.y,"红绳铁环"))
		var ford:=preload("res://bridge_ford.gd")
		result.append(point(ford.IDS[0],ford.POINTS[ford.WEST].x,ford.POINTS[ford.WEST].y,"桥下汀步西头"))
		result.append(point(ford.IDS[1],ford.POINTS[ford.EAST].x,ford.POINTS[ford.EAST].y,"桥下汀步东头"))
	if room=="home":result.append(point(Heel.HOME_ID,Heel.HOME_FOOT.x,Heel.HOME_FOOT.y,"看看门槛里的泥印"))
	elif room=="street":result.append(point(Heel.WEST_ID,Heel.WEST_FOOT.x,Heel.WEST_FOOT.y,"辨认岔开的鞋印"))
	if room=="street":
		if world.get("tofu_ferry_docked",false):
			var boat:=preload("res://fog_ferry.gd")
			result.append(point(boat.ID,boat.FOOT.x,boat.FOOT.y,"卖豆腐的周伯"))
		var pen:=preload("res://live_fish_pen.gd")
		result.append(point(pen.ID,pen.FOOT.x,pen.FOOT.y,"石阶边的竹网鱼围"))
		var foot:=preload("res://quay_fishing.gd").FOOT
		result.append(point("fishing_rod",foot.x,foot.y,"石阶边的手竿"))
	if Skiff.waiting(room,world):
		var foot:Vector2=Skiff.FEET[Skiff.dock(world)]
		result.append(point("river_skiff",foot.x,foot.y,"系在岸边的小划子"))
	if room=="tea" and world.has("tide_shop_print"):
		result.append(point("tea_paper",325,422,"茶柜边的拓片"))
	for b in Court.spots(room):result.append(point(b[0],b[1],b[2],b[3]))
	for b in Hinge.spots(room):result.append(point(b[0],b[1],b[2],b[3]))
	if Hinge.helping(world):
		if room=="hinge":result.append(point("board_helper",603,463,"扶绳的茶伯",true))
		if room=="tea":
			for b in result:
				if b.id=="teaman":b.person=false;b.label="茶伯的空椅"
	for b in Quay.spots(room,world):result.append(point(b[0],b[1],b[2],b[3]))
	if room=="street" and not world.lamp:
		var post:Vector2=preload("res://landing_lamp.gd").POST
		result.append(point("scoop_post",post.x,post.y,"竹圈兜网"))
	for b in Sketch.spots(room,world):result.append(point(b[0],b[1],b[2],b[3]))
	if room=="loft":
		for b in Loft.spots(world):result.append(point(b[0],b[1],b[2],b[3]))
	if room=="mill":
		for b in Mill.spots(world):result.append(point(b[0],b[1],b[2],b[3]))
	for b in Mill.guests(room,world):result.append(point(b[0],b[1],b[2],b[3],true))
	if room=="alley" and world.get("crew",false) and not world.get("rescued",false):result=result.filter(func(b):return b.id!="adu")
	if room=="street" and world.get("crew",false) and not world.get("rescued",false):result=result.filter(func(b):return b.id!="boatwoman")
	if room=="marsh":
		for i in Punt.IDS.size():
			result.append(point(Punt.IDS[i],Punt.POSTS[i].x,Punt.POSTS[i].y,Punt.NAMES[i]+"的小排桩"))
	if room=="home":
		if world.get("father_home",false):result=result.filter(func(b):return b.id!="chair")
		if Supper.where(world)!="table":result.append(point("rice_bench",Supper.BENCH.x,Supper.BENCH.y,"门边的矮凳"))
	return result

static func base_objects(room:String,_world:Dictionary)->Array:
	match room:
		"shed":return [point("shed_west",55,555,"沿石阶回西渡"),point("shed_east",1470,688,"循蓝布去南市"),point("shed_net",766,707,"晾网的下纲"),point("shed_table",929,279,"沈娘的修网台"),point("shed_boat",1038,521,"池边的小扁舟")]
		"home":return [point("mother",464,471,"阿芸",true),point("chair",558,528,"空着的椅子"),point("home_window",338,419,"从后窗望西渡"),point("exit",383,952,"推门去水街")]
		"tea":return [point("teaman",391,483,"茶伯",true),point("backdoor",164,450,"茶铺后门"),point("kettle",612,440,"灶上的茶"),point("exit",383,952,"出茶铺")]
		"street":return [
			point("into_shed",61,549,"从西渡进船娘棚屋"),point("perch",96,480,"网棚高架"),point("basket",Wharf.BASKET_DRY.x if _world.get("basket_aside",false) else Wharf.BASKET_BLOCK.x,Wharf.BASKET_DRY.y if _world.get("basket_aside",false) else Wharf.BASKET_BLOCK.y,"盘绳的空篓"),point("stool",Wharf.FAR_STOOL.x if _world.get("stool_at","")=="far" else Wharf.STOOL.x,Wharf.STOOL.y,"刻着爪痕的矮凳"),point("net_pass",44,463,"网棚小路"),
			point("south_w",503,807,"沿西岸去南市"),point("south_e",1020,824,"沿东岸去南市"),
			point("home",317,394,"进家门"),point("ferry_board",537,478,"西渡招船板"),point("boatwoman",461,579,"沈娘",true),
			point("rack",462,641,"借用台"),point("upper",530,591,"埠头高岸"),point("lamp",519,717,"低木阶"),
			point("bridge",749,511,"扶栏听水"),point("plank",946,548,"拍桩的木片"),
			point("drift_west",516,676,"西渡拦枝"),point("channel_slabs",1007,548,"墙根盖石"),
			point("outlet",983,648,"墙脚吐水口"),point("ditch",1021,778,"临河雨沟"),point("channel_south",958,843,"南埠石阶"),
			point("inlet",1047,444,"北侧小渠"),point("tea",1233,394,"进茶铺"),
			point("gateface",1380,451,"实心门板"),point("gate",1452,436,"后巷格门")]
		"market":return [point("into_shed_back",79,777,"沿后埠去船娘棚屋"),point("up_front",Loft.FRONT_STAIR.x,Loft.FRONT_STAIR.y,"上坊前梯"),point("up_back",Loft.BACK_STAIR.x,Loft.BACK_STAIR.y,"上南埠后梯"),point("xiaoman",276,326,"小满",true),point("gauze_clip",415,290,"前杆木夹"),point("swatch_table",313,442,"染坊样桌"),point("dye_pass",170,456,"染坊侧门"),point("north_w",450,220,"返回西岸水街"),point("north_e",992,65,"返回东岸水街"),point("reed_w",224,972,"去芦湾西口"),point("reed_e",1292,970,"去芦湾东口"),point("dyer",362,314,"染坊晾布架"),point("gauge",1067,656,"石刻水尺"),point("southbridge",751,423,"南市石桥")]
		"marsh":return [point("wallgate",1222,173,"北堤堡门"),point("quay_w",86,38,"回南市染坊"),point("quay_e",1480,116,"回南市东埠"),point("reeds",702,184,"芦根水痕"),point("blind",1420,462,"听鸟棚"),point("winch",397,482,"西桩卷绳"),point("raftpin",528,484,"浮排扣绳"),point("net",335,738,"晒网架")]
		"alley":return [point("reedgate",1430,665,"去北堤堡门"),point("gateback",99,712,"回东岸水街"),point("bolt",510,579,"茶铺后门挂钩"),
			point("adu",892,654,"阿渡",true),point("tracks",1186,642,"湿地上的脚印"),point("landing",1281,554,"纸坊方向的检修道")]
	return []
# The foot predicate is constant between successive floor boundaries. Include
# both positive and blocked shapes here so chart links can check whole segments.
static func floor_boundaries(room:String,world:Dictionary)->Array:
	var shapes:Array=[]
	if floors.has(room):shapes.append_array(floors[room])
	match room:
		"street":
			shapes.append_array([QUAY_APPROACH,WEST_STEPS,GATE,Rect2(GATE.position,Vector2(GATE.size.x,GATE_OPENING_Y-GATE.position.y)),Wharf.SHELF])
		"home":shapes.append_array([Supper.TABLE_FEET,Supper.BENCH_FEET])
		"quay":shapes.append_array(Quay.FLOOR+[Quay.BENCH])
		"court":shapes.append_array([Court.FLOOR,Court.VAT,Court.CLOTH,Court.BASKETS])
		"hinge":shapes.append(Hinge.DECK)
		"shed":shapes.append_array(Shed.FLOOR+[Shed.obstruction(world)])
		"loft":shapes.append_array([Loft.FLOOR,Loft.LEFT_RACK,Loft.RIGHT_RACK,Loft.cart(world)])
		"mill":shapes.append_array(Mill.floor_rects(world))
		"alley":shapes.append_array(ALLEY_ZONES)
		"marsh":shapes.append_array([South.RAFT,South.RAMP])
		"market":shapes.append_array([South.TABLE,South.TEA_TABLE])
	return shapes

static func on_floor(room:String,p:Vector2,world:Dictionary)->bool:
	if room=="home" and (Supper.TABLE_FEET.has_point(p) or Supper.BENCH_FEET.has_point(p)):return false
	if room=="court":return Court.allows(p,world)
	if room=="hinge" and Hinge.locked(world) and Hinge.DECK.has_point(p):return true
	if room=="quay":return Quay.allows(p)
	if room=="street" and QUAY_APPROACH.has_point(p):return true
	if room=="shed":return Shed.allows(p,world)
	if room=="loft":return Loft.allows(p,world)
	if room=="mill":
		for rect:Rect2 in Mill.floor_rects(world):
			if rect.has_point(p):return true
		return false
	if room=="alley":
		for rect:Rect2 in ALLEY_ZONES:
			if rect.has_point(p):return true
		return false
	if room=="marsh" and (South.RAFT.has_point(p) or (world.get("gangway",false) and South.RAMP.has_point(p))):return true
	if room=="market" and (South.TABLE.has_point(p) or South.TEA_TABLE.has_point(p)):return false
	if room=="street":
		if not world.get("cat_home",false) and Wharf.SHELF.has_point(p):return false
		if GATE.has_point(p):return world.gate_open or p.y>=GATE_OPENING_Y
		if WEST_STEPS.has_point(p):return true
	for poly in floors[room]:
		if Geometry2D.is_point_in_polygon(p,poly):return true
	return false


