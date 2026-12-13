extends RefCounted

# Foot-level geometry shared by collision, the minimap and the moving props.
const Planks:=preload("res://mill_planks.gd")
const LANE=Rect2(34,534,263,91)
const STEP=Rect2(297,548,58,57)
const YARD=Rect2(355,435,1030,225)
const PIER=Rect2(1206,694,151,57)
const PLATFORM=Rect2(916,690,105,65)
const WORK_BOARD=Rect2(944,656,45,42)
const LONG_WALK=Rect2(1093,659,46,65)
const END_RAMP=Rect2(1137,696,72,28)
const PRESS_AISLE=Rect2(576,215,112,225)
const SUN_YARD=Rect2(410,373,945,77)
const LOOK={
	"sheet":"纸角在筐沿上翘起来。透过光，可以看见帘纹。",
	"mill_exit":"湿脚印沿着墙根一直折回茶铺后面。",
	"frame":"空抄纸框横在石阶上。墙根干了一块，刚好是这个框子的宽度。",
	"iron":"断铁钩弯口上挂着一缕麻丝，尖上有一道磨亮的槽。",
	"longboard":"长板的一端磨出两种痕迹。一道在盖下面，一道横在台口。",
	"shortboard":"这块短板能搭上侧台。倒过来，斜面正好接到船头那一级。",
	"clasp":"侧台外有只铁环。检修盖垂下来时，正好把环挡住。",
	"lightstand":"一只挂钩在盖檐上，另一只钉在外侧矮柱上。两处都能挂灯。",
	"prow":"乌篷船走外河。靠船的那一面，比石阶足足矮了一级。"
}
const FACTS={
	"lamp_account":"爹说，灯本来照着纸坊门槽。绳子被磨断，木托才漂走。爹扶豆子上阶时扭了脚。",
	"watermark":"斜着迎光，纸帘的细丝里藏着一尾小鱼。",
	"petal_boat":"我让纸船绕了个弯，捎上三瓣落花。豆子把最小那瓣留给了纸上的鱼。",
	"caught_paper":"我拨起水纹，豆子把竹筛沉在下游。等鱼纹纸船荡进筛心，我们一同把它捧回石阶。",
	"paper_boat":"豆子把有鱼纹的纸角折成小船，藏在袖口，带回了西渡。",
	"mill_meet":"爹在旧纸坊。他扭了脚，程素和豆子陪着他。窄阶容不下搀扶的人。",
	"mill_iron":"原先系灯的麻绳在断钩上磨开了。灯连着木托入了水。",
	"ferry_clothes":"我在纸坊石阶上移吊轮、放绳，把程婶的蓝印花包搁进了船。",
	"gangway_walked":"我先站稳，再回身拉爹一把。船头抬起，和木板齐平的时候，我们一前一后挪进了船里。",
	"mill_crew":"沈娘从外河过来，阿渡带来了木螺夹。船就泊在纸坊下边。",
	"mill_clasp":"侧台的铁环扣牢了。长板抽走，检修盖也能立住。",
	"mill_return":"沈娘把爹、程素和豆子一同接回了西渡。",
	"supper":"爹的碗翻过来了。今夜一家人都在桌边。"
}

static var walkable_layouts:Dictionary={}

static func floor_rects(w:Dictionary)->Array:
	var layout:=int(w.get("frame_dry",false)) | (int(w.get("slope",true))<<1) | (int(w.get("span",true))<<2) | (int(w.get("clipped",false))<<3)
	if walkable_layouts.has(layout):return walkable_layouts[layout]
	var paths:Array=[LANE,YARD,PIER,PLATFORM,SUN_YARD,PRESS_AISLE]
	if w.get("frame_dry",false):paths.append(STEP)
	if not w.get("slope",true):paths.append(WORK_BOARD)
	if w.get("span",true):
		paths.append(LONG_WALK if w.get("clipped",false) else Rect2(1093,659,46,10))
	if w.get("slope",true):paths.append(END_RAMP)
	walkable_layouts[layout]=paths
	return paths

static func ready(w:Dictionary)->bool:
	return w.get("clipped",false) and w.get("span",true) and w.get("slope",true)

static func can_escort(g)->bool:
	var w:Dictionary=g.world
	return g.room=="mill" and w.get("crew",false) and not w.get("rescued",false) and ready(w) and w.get("lamp_seat","")=="low" and not w.get("gangway_walked",false)

static func guests(room:String,w:Dictionary)->Array:
	if w.get("rescued",false):
		var site:String=w.get("sketch_site","")
		var readers:Array=[]
		if room=="tea" and site=="board_tea":readers=[["chengsu",482,474,"程素"],["douzi",527,496,"豆子"]]
		if w.get("walking_home",false) and not w.get("father_home",false) and room!="street":
			readers.append(["father",0,0,"陈和"]);return readers
		match room:
			"home":return [["father",556,526,"陈和"]] if w.get("father_home",false) else []
			"street":
				var at_dock:Array=[["chengsu",345,552,"程素"],["douzi",309,564,"豆子"]]
				if site=="board_tea":at_dock.clear()
				elif site=="board_west":at_dock=[["chengsu",273,557,"程素"],["douzi",219,551,"豆子"]]
				if not w.get("father_home",false):at_dock.append(["father",405,561,"陈和"])
				return at_dock
		return readers
	if room!="mill":return []
	var seats:Array=[["father",655,508,"陈和"],["chengsu",770,497,"程素"],["douzi",812,539,"豆子"]]
	if w.get("gangway_walked",false):seats[0]=["father",1242,744,"陈和"]
	if w.get("crew",false):
		seats.append(["adu",1002,603,"阿渡"]);seats.append(["boatwoman",1282,703,"沈娘"])
	return seats

static func spots(w:Dictionary)->Array:
	var long_foot:Vector2=Planks.rest(w,Planks.LONG)[3]
	var short_foot:Vector2=Planks.rest(w,Planks.SHORT)[3]
	return [
		["sheet",630,261,"纸槽边的余纸"],["vat_work",595,289,"窗下的抄纸槽"],["mill_exit",75,585,"沿检修道回后巷"],["frame",291,564,"石阶上的纸框"],
		["iron",574,630,"门槽上的断钩"],["longboard",long_foot.x,long_foot.y,"长板与支撑槽"],
		["shortboard",short_foot.x,short_foot.y,"短板与跳板槽"],["clasp",975,720,"侧台铁环"],
		["lightstand",1182,632,"高钩与矮灯座"],["prow",1305,598,"船头看台阶"]]

static func people_talk(g,id:String)->Array:
	if id=="douzi" and g.world.get("kept_paper",false) and not g.notes.has("paper_boat"):
		var options:Array=[["把鱼纹纸角递给他","mill:fold"]]
		options.append(["蹲到豆子身边看台阶","mill:child_view"] if g.room=="mill" else ["说几句话","mill:child_chat"])
		return options
	if g.world.get("rescued",false):
		match id:
			"father":
				if g.room=="home":return [["挨着爹坐下","mill:supper"]]
				if g.world.get("walking_home",false):return [["扶爹直接回家","mill:home"],["再歇一口气","mill:rest"]]
				return [["陪爹沿岸走走","mill:walk_home"],["扶爹回家","mill:home"]]
			"mother":return [["把爹的碗翻过来","mill:supper"],["和娘说句话","mill:welcomed"]]
			"chair":return [["在桌边坐下","mill:supper"]]
			"chengsu","douzi","boatwoman","adu","teaman":return [["说几句话","mill:ashore"]]
	if g.room=="mill":
		match id:
			"father":
				if g.world.get("met_father",false):return [["陪爹歇口气","mill:stay"],["问起那盏旧灯","mill:lamp_story"]]
				return [["爹，脚还疼吗？","mill:meet"],["我找你好久了","mill:found"],["问起那盏旧灯","mill:lamp_story"]]
			"chengsu":
				var opts:=[["问程素要带什么","mill:parcel"]]
				if g.world.get("crew",false):
					opts.push_front(["换一处搁衣包" if g.world.has("ferry_cargo_side") else "把干衣包先吊到船上","mill:load_clothes"])
				return opts
			"douzi":return [["蹲到豆子身边看台阶","mill:child_view"]]
			"boatwoman":
				var options:Array=[["可以接人了","mill:board"],["从船头看看灯","mill:boat_view"]]
				if ready(g.world) and g.world.get("lamp_seat","bag")=="low":options.push_front(["我来安排船上的座位","mill:seats"])
				return options
			"adu":return [["请阿渡看看接台","mill:inspect"]]
	if id=="boatwoman" and g.room=="street" and g.world.get("met_father",false) and not g.world.get("crew",false):
		return [["请沈娘从外河接人","mill:summon"]]
	if id=="mother" and g.world.get("met_father",false):
		return [["告诉娘，我亲眼见到爹了","mill:tell_home"]] if not g.told.get("firsthand",false) else [["问娘给爹留了什么","motherknows"]]
	return []

static func entries(g,id:String)->Array:
	var w:Dictionary=g.world
	var people:=people_talk(g,id)
	if id=="douzi" and not g.fieldbook.pages(g).is_empty():
		people.append(["给豆子看看白鹭小像","mill:show_egret"])
	if id in ["father","boatwoman"] and can_escort(g):
		people.append(["接着搀爹上船" if w.has("gangway_steps") else "我来搀爹走跳板","mill:escort"])
	if id=="douzi" and g.room in ["mill","street"] and g.notes.has("paper_boat"):
		people.append(["陪豆子到水边放纸船","mill:paper_current"])
	if not people.is_empty():return people
	match id:
		"sheet":return [["把纸角迎着光转一转","mill:raise_sheet"],["把竹帘放进纸槽学抄纸","mill:vat"]]
		"mill_exit":return [["沿窄阶回后巷","mill:leave"]]
		"frame":return [["沿墙走过石阶","mill:step"]] if w.get("frame_dry",false) else [["把空框立到墙根干印处","mill:dry"],["平放在门扇旁","mill:wet"]]
		"iron":
			var options:=[["察看断钩上的麻丝","mill:iron"]]
			if g.fit.carried(w):options.append(["把木托放回去试试","mill:fit"])
			return options
		"longboard":return [["把长板横搭在通路槽","mill:span"]] if not w.get("span",true) else [["把长板支在盖下","mill:support"]]
		"shortboard":return [["把短板翻作缓坡","mill:slope"]] if not w.get("slope",true) else [["把短板搭回侧台","mill:work"]]
		"clasp":return [["检查扣紧的铁环","mill:inspect"]] if w.get("clipped",false) else [["用长钩够铁环","mill:clip"]]
		"lightstand":
			var a:Array=[["把灯挂在高钩上","mill:high"],["把灯挪到矮柱上","mill:low"]]
			if g.sight.carry.available(g):a.push_front(["提着旧灯看台阶","mill:try_lamp"])
			if w.get("lamp_seat","bag")!="bag":a.append(["把旧灯取回手里","mill:take_lamp"])
			return a
		"prow":return [["从船头高度看台阶","mill:boat_view"]]
	return []

static func act(g,verb:String)->void:
	var w:Dictionary=g.world
	g.screen="walk"
	if verb=="slope" and (WORK_BOARD.has_point(g.hero) or PLATFORM.has_point(g.hero)):
		g.say("阿澄","这块板还托着我呢。回岸上再挪吧。");return
	if verb in ["work","support"] and (END_RAMP.has_point(g.hero) or PIER.has_point(g.hero)):
		g.say("阿澄","先回石岸吧。撤了板，船头这边可就没路了。");return
	if verb=="support" and LONG_WALK.has_point(g.hero):
		g.say("阿澄","脚底下这块不能抽。得先站回石岸。");return
	match verb:
		"wet","dry","support","span","work","slope":g.play_foley(preload("res://assets/wood_slide.wav"))
		"fold","raise_sheet":g.play_foley(preload("res://assets/paper_rustle.wav"))
	match verb:
		"vat":g.vat.open(g)
		"fit":g.fit.open(g)
		"raise_sheet":g.light_sheet.open(g)
		"show_egret":g.fieldbook.album(g,"child")
		"paper_current":g.paper_current.open(g)
		"fold":g.paper_boat.open(g)
		"child_chat":g.say("豆子","那张纸上，是不是真的有条鱼？")
		"walk_home":
			# A following companion always stays within reach. Release the
			# conversation focus so the next doorway can be selected.
			g.chosen_spot=""
			w["walking_home"]=true;g.reset_companion(g.local_spots.father.p);g.say("陈和","你补的两道绳没松。我跟着你走，到了门槛扶一把。" if g.notes.has("sandal_father") else "你按你的步子走。过门槛时，我扶一把门框。")
		"rest":g.say("陈和","我站稳了。你呢，这一路鞋子都潮了吧？")
		"leave":g.enter("alley",g.Map.Stair.RETURN_FOOT if w.get("mill_high_stair",false) else Vector2(1267,587),0)
		"wet":g.say("阿澄","门才推开一掌，就顶住了纸框。墙根倒是空着。")
		"dry":
			w["frame_dry"]=true;g.alert("纸框立稳了，露出两级干石阶。")
		"step":g.say("阿澄","石阶已经让开。贴着墙往右，就是纸坊。")
		"meet","found","lamp_story","saved_bowl":
			w["met_father"]=true;g.fact("mill_meet")
			var from_water:bool=g.notes.has("paper_channel")
			if verb=="lamp_story":
				g.fact("lamp_account");g.say("陈和","灯原是照门槽的。铁钩断了半截，绳一磨开，连木托一道漂走了。","船好好的。我是扶豆子上这道阶时，脚底下一滑。")
			elif verb=="saved_bowl" and g.notes.has("rice_saved"):
				var line:="还用我那只青碗吧？你娘说换一只，我总舍不得。"
				if g.notes.has("bowl_by_window"):line="铜钉朝着窗了？你小时候总说，那儿藏着一粒太阳。"
				g.say("陈和",line,"爹扭了脚。你去西渡，请沈娘从外河来接。等她到了，咱们再搭宽跳板。")
			elif verb=="found":g.say("陈和","阿澄？你娘肯定还给我温着饭。来，手给爹捂一捂。","你能爬木梯，可我这脚踩不实。程婶还牵着豆子。咱们得从宽跳板一起上船。" if from_water else "我这脚踩不实。程婶牵着豆子，也过不去你来时那道窄阶。")
			else:g.say("陈和","坐着就不疼了。你别蹲在风口，挨爹近些。","小划子在木梯下头吧？我脚蹬不上直梯。得搭条宽跳板，再请沈娘来接。" if from_water else "窄阶只能侧着走。要搭把手，得有条宽点的路，再从外河上船。")
		"iron":w["iron_examined"]=true;g.fact("mill_iron");g.say("阿澄","这截麻丝咬在铁口里。一边毛，一边亮。水把木托带走，系灯的绳却留在这儿。")
		"stay":g.say("陈和","听，外头有桨声了。" if w.get("crew",false) else "别光顾着看我的脚。你一路跑来，也坐一会儿。")
		"load_clothes":g.ferry_cargo.open(g)
		"parcel":
			if w.has("ferry_cargo_side"):g.say("程素","干衣裳已经搁上了船。走，豆子，手给娘。")
			else:g.say("程素","一小包干衣裳。等船来，可以先吊下去，我就能空出手来。")
		"tell_home":
			g.told["firsthand"]=true;g.told["mother"]=true;g.say("阿芸","你跟他说上话了？那我把干布留着。等他回来，我自己给他系。")
		"summon":
			var missing_lamp:=not bool(w.lamp)
			var in_net:bool=w.get("landing_in_net",false)
			if missing_lamp:w["landing_method"]="boatwoman"
			w.erase("landing_in_net");w.erase("landing_partner");w.erase("haul_net")
			w.erase("lamp_handle_dry")
			w["crew"]=true;w.hook=true;w.lamp=true;w.lit=true;w.wick=true;g.fact("mill_crew")
			g.enter("mill",Vector2(865,595),2);g.source="boatwoman"
			g.say("沈娘","阿渡带夹具，我从外河撑船。你上来，替我看着前头那根桩。", ("你送进网里的旧灯，我收了缆带来。灯芯点好了。" if in_net else "西渡桩边的旧灯我顺手捞了，芯也点着了。长钩就在你手边。") if missing_lamp else "灯芯点好了，长钩也带来了。咱们就靠在外侧。")
		"support","span":w["span"]=verb=="span";g.refresh_sketch_spots();g.alert("长板横跨外沿的缺口。" if w.span else "长板顶住检修盖，侧面露出一只铁环。")
		"work","slope":w["slope"]=verb=="slope";g.refresh_sketch_spots();g.alert("短板斜搭向船头，侧台前空出一道缝。" if w.slope else "短板搭回侧台。可以走到铁环旁边。")
		"clip":
			if not w.get("crew",false):g.say("阿澄","这只环得有人接着。阿渡有夹具，还要跟沈娘约好停船的地方。")
			elif w.get("span",true):g.say("阿渡","盖落下来了。铁环藏在盖后头，钩尖过不去。")
			elif w.get("slope",true) or not PLATFORM.has_point(g.hero):g.say("阿澄","隔着水够不到。侧台有块能落脚的地方。")
			elif g.active!="hook":g.say("阿渡","手指差一截。你把长钩拿出来，我在这头接着。")
			else:w["clipped"]=true;g.play_foley(preload("res://assets/iron_clasp.wav"));g.fact("mill_clasp");g.say("阿渡","接到了！夹具咬牢了。你抽开长板试试，盖不会往下掉了。")
		"inspect":g.say("阿渡","扣件牢，长板平，短坡也接上了。" if ready(w) else ("扣件吃住力了。两块板可以挪去接船。" if w.get("clipped",false) else "我守着夹具。站到侧台，才够得着盖下那只环。"))
		"high","low":
			if not w.lamp:g.say("阿澄","两处都是空灯座。西渡借用台边能找到给船照路的灯。")
			elif not w.lit:g.say("阿澄","灯芯还是暗的。沈娘那边有火种。")
			else:w["lamp_seat"]=verb;g.active="hands";g.alert("灯挂在盖檐上方。" if verb=="high" else "灯在矮柱上亮起，光落到坡脚。")
		"take_lamp":w["lamp_seat"]="bag";g.active="lamp";g.alert("把旧灯拿回了手里。")
		"try_lamp":g.sight.open(g,"child_view",true)
		"child_view","boat_view":
			g.sight.open(g,verb)
		"board","seats","escort","helm":
			if w.get("rescued",false):return
			if not ready(w):g.say("陈和","我能扶栏。可这中间要是少一级，就得有人把我背过去。")
			elif w.get("lamp_seat","bag")!="low":g.say("豆子","娘，你先别走。坡最下面那一级，我还没看见。")
			elif verb=="escort":g.gangway.open(g)
			elif verb=="seats":g.ferry_seats.open(g)
			else:
				w.erase("ferry_seat_draft");w.erase("gangway_steps")
				w["boarding"]=true;g.crossing_time=0;g.screen="crossing";g.notice_time=0
				if verb=="helm":
					w["ferry_at_helm"]={"trim":g.ferry_seats.moment()}
					g.helm.open(g)
		"home":
			g.enter("home",Vector2(468,617),3);g.source="mother"
			g.say("阿芸","鞋留在门口。人都进来，让我好好看看。","门楔是阿澄出门前搁的。你看，她一直给你留着门。" if g.notes.has("door_came_home") else "")
		"ashore":
			match g.source:
				"teaman":g.say("茶伯","豆子的那碗我没倒满，小手捧得稳。程婶那碗可得趁热。")
				"douzi":
					match w.get("paper_boat_face",""):
						"inside":g.say("豆子","嘘，船肚里那条鱼在睡觉。我把它放得轻轻的。")
						"outside":g.say("豆子","姐，看船边的鱼！它和我的船一样快。")
						_:g.say("豆子","看，纸船真的漂起来了！" if g.notes.has("paper_boat") else "阿澄姐，岸一动也不动。船刚才还摇呢。")
				"chengsu":
					if not w.get("sketch_site","").is_empty():g.say("程素","这回不用我说了。你问他在哪儿上的岸，他自己就把你领到最后一张。")
					elif g.ferry_seats.valid_layout(w.get("ferry_seating",[])):
						g.say("程素","刚刚挨着我坐，他一路都在捏我这只袖口。你看，捏得一道褶子。" if w.ferry_seating.find("douzi")<w.ferry_seating.find("chengsu") else "挨着我那一路，他攥的都是我这只手。到了岸上才放开。")
					else:g.say("程素","等他把这半块饼吃完，我就带他回家。")
				"adu":g.say("阿渡","夹具带回来了。陈叔也回来了。")
				_:g.say("沈娘","头缆是你接的，跳板我来搭。送你爹回家吧。" if w.get("moored_family",false) else "缆绳系好了。送你爹回家吧。")
		"welcomed":g.say("阿芸","先吃一口再说。灶上的热气都熏了我一脸。")
		"supper":
			w["supper"]=true;g.told["mother"]=true;g.fact("supper");g.screen="ending"
			g.focus=g.menu_items().find("坐下夹一筷菜") if g.serving.next_seat(w)>=0 else 0
	g.persist()

static func land(g,show_arrival:=false)->void:
	g.world.erase("boarding");g.world["rescued"]=true;g.world["lamp_seat"]="bag";g.fact("mill_return")
	g.enter("street",Vector2(431,612),1)
	if show_arrival:
		g.crossing_time=0;g.screen="arriving"
	else:finish_arrival(g)
	g.persist()

static func finish_arrival(g)->void:
	g.scene_view.scene_room="";g.source="boatwoman"
	g.say("沈娘","脚下是西渡的石阶了。程婶，你牵好豆子。阿澄，你爹交给你了。")
	g.persist()
