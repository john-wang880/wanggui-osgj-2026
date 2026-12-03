extends Node
# Optional, isolated performance route. Only created for the --frame-test launch argument.
var g
var output:String
var wall_ticks:Array[int]=[]
var tags:Array[String]=[]
# Route timings follow the original four-minute traversal at either refresh rate.
const ROUTE_STEP_US:=31500
var route_tick:=0
var next_step_at:=0
var prev:=0
var first_frame:=0
var phase:="startup"
var held:Key=KEY_NONE
var walk_goal:=Vector2.INF
var errors:Array=[]
var frame_phase:=""
var window_history:Array=[]
func _ready()->void:
	call_deferred("start")
func start()->void:
	g=get_parent()
	if not g.known_save.is_empty():g.known_save.clear()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	first_frame=Time.get_ticks_usec()
	var ready:=FileAccess.open(output+".ready",FileAccess.WRITE);ready.store_line("drawn");ready.close()
	prev=first_frame;next_step_at=first_frame
	record_window_size();get_window().size_changed.connect(record_window_size)
	get_tree().process_frame.connect(sample)
func record_window_size()->void:
	var extent:=str(get_window().size)
	if window_history.is_empty() or window_history[-1].size_px!=extent:
		window_history.append({"from_frame":wall_ticks.size(),"size_px":extent})

func key(k:Key,pressed:bool)->void:
	var e:=InputEventKey.new();e.physical_keycode=k;e.keycode=k;e.pressed=pressed
	Input.parse_input_event(e);Input.flush_buffered_events()
func tap(k:Key)->void:key(k,true);key(k,false)
func move(k:Key,target:=Vector2.INF)->void:
	walk_goal=target
	if held!=KEY_NONE:key(held,false)
	held=k
	if k!=KEY_NONE:key(k,true)
func expect(ok:bool,what:String)->void:
	if not ok:errors.append(what)
func sample()->void:
	var clock:=Time.get_ticks_usec()
	if route_tick>0:wall_ticks.append(clock-prev);tags.append(frame_phase)
	prev=clock
	if walk_goal!=Vector2.INF:
		var reached:bool=(held==KEY_D and g.hero.x>=walk_goal.x) or (held==KEY_W and g.hero.y<=walk_goal.y) or (held==KEY_S and g.hero.y>=walk_goal.y)
		if reached:move(KEY_NONE)
	if clock<next_step_at:return
	next_step_at=maxi(next_step_at+ROUTE_STEP_US,clock)
	match route_tick:
		0:phase="title"
		75:phase="home-entry-save";tap(KEY_ENTER);expect(g.room=="home","home")
		103:phase="home-walk";move(KEY_S)
		202:move(KEY_NONE);phase="first-street-entry-save";g.enter("street",Vector2(520,513),2)
		228:phase="bridge-east";move(KEY_D)
		370:move(KEY_NONE);phase="journal";tap(KEY_TAB);tap(KEY_H);expect(g.screen=="journal","journal")
		402:tap(KEY_D)
		431:tap(KEY_TAB);phase="bridge-west";move(KEY_A)
		551:move(KEY_NONE);phase="tea-entry-save";g.enter("tea",Vector2(383,860),3)
		574:phase="tea-walk";move(KEY_W)
		662:move(KEY_NONE);phase="pause-save";tap(KEY_ESCAPE)
		689:tap(KEY_ESCAPE);phase="street-reentry-save";g.enter("street",Vector2(1452,455),3)
		718:
			phase="gate-open-save";g.world.hook=true;g.active="hook";tap(KEY_E)
			tap(KEY_LEFT);tap(KEY_E)
			for i in 3:tap(KEY_UP)
			expect(g.world.gate_open,"gate");tap(KEY_ESCAPE)
		744:phase="alley-entry-save";tap(KEY_E);tap(KEY_E);expect(g.room=="alley","alley")
		774:phase="alley-run";move(KEY_D);key(KEY_SHIFT,true)
		904:move(KEY_NONE);key(KEY_SHIFT,false);phase="alley-walk";move(KEY_D)
		974:move(KEY_NONE);phase="bag";tap(KEY_Q)
		997:tap(KEY_Q);phase="return-save";g.enter("street",Vector2(749,511),1)
		1020:phase="river-walk";move(KEY_A)
		1100:move(KEY_NONE);phase="west-idle"
		1200:phase="north-channel-entry-save";g.enter("street",Vector2(1047,455),3)
		1224:phase="channel-tie-closeup";tap(KEY_E);tap(KEY_E);expect(g.screen=="float_knot","open mark bench")
		1250:tap(KEY_D);tap(KEY_R);tap(KEY_E);expect(g.world.rag and g.world.float_knot==1,"tie two short tails")
		1280:phase="launch-float-save";tap(KEY_E);expect(g.world.drift=="moving","float moving")
		1336:phase="downstream-walk";move(KEY_S)
		1400:move(KEY_NONE);phase="outlet-observation";g.enter("street",Vector2(986,651),1);tap(KEY_E);tap(KEY_E)
		1460:expect(g.notes.has("float_mouth"),"observe red emerging");phase="journal-new-clues";tap(KEY_TAB);tap(KEY_H)
		1510:tap(KEY_TAB);phase="plank-entry-save";g.enter("street",Vector2(952,541),1)
		1540:phase="hold-plank";key(KEY_E,true);expect(g.hold,"plank hold")
		1650:key(KEY_E,false);phase="release-plank-save"
		1670:
			phase="recover-marked-float";g.enter("street",Vector2(986,651),1);tap(KEY_E);tap(KEY_E)
			expect(g.notes.has("water"),"retrieve the marked float after its travel time")
		1700:phase="tea-again-save";g.enter("tea",Vector2(399,508),3)
		1732:phase="tea-dialogue";tap(KEY_E);tap(KEY_S);tap(KEY_E);expect(g.notes.has("tea"),"teaman recounts the sound")
		1790:tap(KEY_E);phase="tea-walk-return";move(KEY_S)
		1860:move(KEY_NONE);phase="west-return-save";g.enter("street",Vector2(520,708),1)
		1900:phase="western-water"
		2100:phase="market-west-entry";g.enter("market",Vector2(458,417),2)
		2120:phase="south-stone-bridge";move(KEY_D)
		2270:move(KEY_NONE);phase="route-chart";tap(KEY_G);tap(KEY_S)
		2300:tap(KEY_E);phase="market-to-marsh";g.enter("marsh",Vector2(892*1.6,322*1.6),3)
		2324:phase="reed-hide";g.enter("marsh",Vector2(1420,462),1);tap(KEY_E);tap(KEY_E)
		2360:phase="egret-flight";tap(KEY_LEFT);tap(KEY_E);tap(KEY_E)
		2525:phase="ramp-release";g.enter("marsh",Vector2(402,483),2);tap(KEY_E);tap(KEY_E)
		2550:phase="walk-pontoon";move(KEY_D)
		2690:move(KEY_NONE);phase="wallgate";g.enter("marsh",Vector2(1220,176),3);tap(KEY_E);tap(KEY_E)
		2730:tap(KEY_E);tap(KEY_E);phase="towpath-transfer";tap(KEY_E);tap(KEY_E)
		2770:
			expect(g.room=="alley","new towpath transfer");phase="mill-entry"
			g.enter("mill",Vector2(101,579),2)
		2800:phase="mill-walk";g.world["frame_dry"]=true;move(KEY_D)
		2960:
			move(KEY_NONE);phase="mill-paper";g.enter("mill",Vector2(638,276),3)
			tap(KEY_E);tap(KEY_E);tap(KEY_D);tap(KEY_D);expect(g.screen=="paper","paper view")
		3000:tap(KEY_ESCAPE);phase="mill-lamp";g.Mill.act(g,"summon");tap(KEY_ESCAPE)
		3030:phase="child-view";g.Mill.act(g,"child_view")
		3080:
			tap(KEY_R);phase="mill-boarding"
			g.world["clipped"]=true;g.world["span"]=true;g.world["slope"]=true;g.world["lamp_seat"]="low"
			g.enter("mill",Vector2(1280,638),0);g.Mill.act(g,"board");expect(g.screen=="crossing","boarding")
		3340:tap(KEY_ESCAPE);tap(KEY_ESCAPE);expect(g.room=="street" and g.world.get("rescued",false),"landing");phase="supper-entry"
		3360:g.enter("home",Vector2(465,511),3);g.Mill.act(g,"supper");phase="supper"
		3450:expect(g.screen=="ending","supper");phase="west-quay-arrival";g.Mill.land(g,true)
		3600:tap(KEY_ESCAPE);tap(KEY_ESCAPE);phase="net-shed-entry";g.enter("street",Vector2(127,536),1)
		3620:
			g.world["basket_aside"]=true;g.world["stool_at"]="marks";phase="cat-jumps";move(KEY_D)
		3680:move(KEY_NONE);expect(g.world.get("cat_home",false),"cat stepped down");phase="shed-open"
		3760:
			phase="guide-around-pond";g.world["gangway"]=false;g.enter("marsh",Vector2(398,479),2)
			g.guide_target="hide";g.show_minimap=true
		3870:
			expect(g.minimap.trail.points.size()>=3,"pin found a way around pond");phase="guide-open-bridge"
			tap(KEY_E);tap(KEY_E);expect(g.world.gangway,"pontoon lowered for route")
		3895:
			if g.screen=="talk":tap(KEY_ESCAPE)
		3980:
			expect(g.minimap.trail.visible and g.minimap.trail.points.size()>=2,"route refreshed on open bridge")
			phase="guide-follow";move(KEY_D)
		4090:move(KEY_NONE);phase="guide-fold";tap(KEY_M)
		4120:phase="notebook";tap(KEY_TAB)
		4134:
			expect(g.screen=="journal" and not g.reading_hint,"open personal notebook")
			for i in g.notes.size():
				if g.current_note()=="water":break
				tap(KEY_S)
			phase="notebook-compare";tap(KEY_R);expect(g.pair_index>=0,"compare discovered records")
		4170:
			tap(KEY_ESCAPE);tap(KEY_E);phase="notebook-revisit"
			expect(g.guide_note=="water" and g.screen=="walk","pin a record from paper")
		4210:
			phase="bridge-listening";g.enter("street",Vector2(750,513),2);tap(KEY_R)
			expect(g.knocking.listening,"listen while walking");move(KEY_D)
		4280:move(KEY_NONE);phase="bridge-passing-source"
		4400:
			expect(g.notes.has("two_knocks") and g.knocking.panner.pan<0,"hear both beats after passing the post")
			tap(KEY_R);expect(not g.knocking.listening,"end listening using R")
			phase="bridge-quiet"
		4440:
			phase="escort-start";g.world["father_home"]=false;g.world.erase("walking_home")
			g.enter("street",Vector2(423,580),1);g.Mill.act(g,"walk_home");tap(KEY_ESCAPE)
			expect(g.walking_with_father(),"walking together");move(KEY_W)
		4470:phase="escort-walk";move(KEY_D)
		4560:phase="escort-turn";move(KEY_A)
		4600:
			move(KEY_NONE);phase="escort-save";tap(KEY_ESCAPE)
			expect(g.known_save.has("companion"),"save companion position and corners")
		4620:
			phase="dye-rack-entry";g.enter("market",Vector2(362,327),3);tap(KEY_R)
			expect(g.screen=="cloth","workshop closeup")
		4640:phase="dye-flip";tap(KEY_E);tap(KEY_D);tap(KEY_R)
		4670:phase="dye-gauze";tap(KEY_E);expect(g.notes.has("cloth_vine"),"uncovered both layers")
		4700:
			tap(KEY_ESCAPE);phase="dye-swatch";g.enter("market",Vector2(316,453),3)
			tap(KEY_R);tap(KEY_E);expect(g.screen=="swatch" and g.notes.has("cloth_swatch"),"handle physical swatch")
		4740:
			tap(KEY_ESCAPE);phase="loft-front-stairs";g.enter("market",Vector2(214,339),1)
			tap(KEY_E);expect(g.room=="loft","enter gallery via physical front stair");move(KEY_D)
		4790:
			move(KEY_NONE);phase="loft-cart";g.enter("loft",Vector2(765,550),3)
			tap(KEY_E);expect(g.screen=="roll_cart","start rolling measuring bench")
		4910:
			expect(g.world.get("measure_parked",false),"cart finished");phase="loft-window"
			g.enter("loft",Vector2(760,367),3);tap(KEY_E);expect(g.screen=="loft_window","open physical window")
		4930:tap(KEY_D)
		4950:
			tap(KEY_ESCAPE);phase="leave-handwritten-mark";tap(KEY_G);tap(KEY_F);tap(KEY_G)
			expect(g.map_mark.get("room","")=="loft","placed a personal mark")
		4970:
			phase="street-call";g.enter("market",Vector2(276,359),3)
		4990:
			expect(g.greeting.speaker=="xiaoman" and g.screen=="walk","apprentice speaks without stopping the walk")
			phase="revisit-handwritten-mark";tap(KEY_G)
			g.chart_index=g.Guide.choices(g).find(g.Mark.ID);tap(KEY_E)
			expect(g.guided_spot().id=="up_front","mark points to real stair")
		5070:
			phase="sketch-draft";g.guide_target="";g.enter("street",Vector2(324,588),3)
			g.Sketch.start(g);expect(g.sketch_mode=="draft","two paper sketches")
		5110:
			phase="sketch-bridge";g.enter("street",Vector2(507,754),3);tap(KEY_R)
			expect(g.sketch_subject=="fish_low","bridge viewed from low steps")
		5140:tap(KEY_R);expect(g.notes.has("fish_seen"),"bridge margin annotated")
		5170:
			phase="sketch-paper-aisle";g.enter("mill",Vector2(1140,409),0);tap(KEY_R)
			expect(g.sketch_subject=="pole_aisle","landward drying aisle")
		5200:tap(KEY_R);expect(g.notes.has("pole_seen"),"pole margin annotated")
		5230:
			phase="sketch-card-order";g.enter("street",Vector2(324,588),3);g.Sketch.child(g)
			expect(g.sketch_mode=="arrange","three paper pieces on the plank")
		5260:tap(KEY_R);tap(KEY_R);tap(KEY_E);tap(KEY_D);tap(KEY_D);tap(KEY_E);tap(KEY_ENTER)
		5290:phase="sketch-clear-style";tap(KEY_D);tap(KEY_E)
		5330:
			phase="sketch-gallery";g.enter("tea",Vector2(536,460),3);tap(KEY_E);tap(KEY_E)
			expect(g.world.get("sketch_site","")=="board_tea" and g.local_spots.has("douzi"),"chart and readers at the teahouse")
		5360:tap(KEY_D);tap(KEY_ESCAPE)
		5390:
			phase="shed-entrance";g.enter("street",Vector2(62,550),0);tap(KEY_E)
			expect(g.room=="shed","walk into the net-mender's quay")
		5420:
			phase="shed-guided-detour";g.enter("shed",Vector2(622,708),2);g.guide_target="market";g.guide_note=""
		5480:
			phase="shed-lift-net";g.enter("shed",Vector2(716,708),2);tap(KEY_E)
			expect(g.world.get("shed_net_up",false),"move real wet net off the boards")
			move(KEY_D)
		5525:
			move(KEY_NONE);phase="shed-net-table";g.enter("shed",Vector2(930,291),3);tap(KEY_E)
			expect(g.screen=="shed_bench","visible mending table")
		5555:tap(KEY_D);tap(KEY_R);tap(KEY_E);expect(g.notes.has("shed_patch"),"recognized repair")
		5580:
			phase="shed-back-exit";tap(KEY_ESCAPE);g.enter("shed",Vector2(1466,682),2);tap(KEY_E)
			expect(g.room=="market","wooden quay connects to the dyers")
		5620:
			phase="lamp-west-entry";g.begin(true);g.enter("street",Vector2(463,647),3)
			tap(KEY_E);tap(KEY_E);tap(KEY_ESCAPE)
			expect(g.active=="hook","borrow the real hook")
		5650:
			phase="lamp-hook-detail";g.enter("street",Vector2(518,719),2);tap(KEY_E)
			expect(g.screen=="landing_lamp" and g.landing.method=="hook","real hook at low steps")
		5680:phase="lamp-branch";tap(KEY_E)
		5720:phase="lamp-tow";tap(KEY_A);tap(KEY_E);expect(g.world.lamp,"lamp on shore")
		5790:
			expect(g.screen=="interact" and g.source=="lamp_detail","offer to inspect physical item")
			phase="lamp-net-entry";g.begin(true);g.enter("street",Vector2(495,764),2);tap(KEY_E)
		5820:tap(KEY_E);tap(KEY_A)
		5850:phase="lamp-net-drift";tap(KEY_E);expect(g.world.get("landing_in_net",false),"caught in the net")
		5900:phase="lamp-net-lift";tap(KEY_E)
		5970:expect(g.world.get("landing_method","")=="scoop" and g.source=="lamp_detail","both people lifted the tray")
		5990:
			phase="inner-quay-first-entry";g.enter("street",Vector2(960,376),3);tap(KEY_E)
			expect(g.room=="quay","enter tea-side quay")
		6030:
			phase="inner-quay-lower-deck";g.enter("quay",Vector2(716,657),2);tap(KEY_E)
			expect(g.screen=="quay_detail","approach lamp workbench");tap(KEY_R)
		6070:
			phase="inner-quay-two-lamps";tap(KEY_E);expect(g.quay.aligned,"place actual old lamp on the bench")
		6105:
			phase="inner-quay-sign";tap(KEY_ESCAPE);g.enter("quay",Vector2(878,711),3);tap(KEY_E);tap(KEY_E)
			expect(g.notes.has("quay_sign"),"turn the name board")
		6140:
			phase="inner-quay-tea-sill";g.enter("tea",Vector2(253,426),3);tap(KEY_R);tap(KEY_W);tap(KEY_R)
			expect(g.notes.has("quay_window"),"recognize canopy from a restricted sightline")
		6175:
			tap(KEY_ESCAPE);phase="inner-quay-back-gate";g.enter("alley",Vector2(702,615),3);tap(KEY_E);tap(KEY_ESCAPE);tap(KEY_E)
			expect(g.room=="quay","cross the alley-side latch")
		6220:
			phase="channel-open-gutter";g.enter("street",Vector2(1021,783),1);tap(KEY_E);tap(KEY_E)
			expect(g.world.get("spare_left",0)>0,"spare shaving floats")
		6410:phase="channel-south-current";move(KEY_A)
		6570:
			move(KEY_NONE);phase="channel-south-steps";g.enter("street",Vector2(958,843),1);tap(KEY_E);tap(KEY_E)
			expect(g.notes.has("wrongwater"),"find the gutter wood at the lower stone step")
		6640:
			phase="hinge-first-entry";g.begin(true);g.enter("hinge",Vector2(447,359),3);tap(KEY_E)
			expect(g.world.get("board_line",false),"picked up the fixed line")
		6710:
			phase="hinge-rope-drop";g.enter("hinge",Vector2(526,209),2);tap(KEY_E)
			expect(g.board.down(g.world) and not g.board.locked(g.world),"board lowers onto opposite shoe")
		6810:
			phase="hinge-lock-closeup";g.enter("hinge",Vector2(638,557),2);tap(KEY_E);tap(KEY_D)
			expect(g.screen=="board_pin" and g.board.pin_step==1,"first iron ear")
		6860:tap(KEY_D);phase="hinge-misaligned";expect(not g.board.locked(g.world),"high second ear stops pin")
		6900:tap(KEY_S);phase="hinge-seat-board"
		6950:tap(KEY_D);expect(g.board.locked(g.world),"latched plank")
		7010:
			tap(KEY_E);phase="hinge-walk-across";g.enter("hinge",Vector2(652,514),2);move(KEY_D)
		7120:move(KEY_NONE);expect(g.notes.has("hinge_cross"),"physical crossing");tap(KEY_G);phase="hinge-chart"
		7170:
			tap(KEY_ESCAPE);g.begin(true);g.enter("market",Vector2(264,345),3);phase="focus-prompt";tap(KEY_F)
		7220:
			g.enter("market",Vector2(283,352),3);tap(KEY_E);tap(KEY_E);phase="speech-card";expect(g.screen=="talk","speaker card")
		7270:
			tap(KEY_ESCAPE);g.enter("court",Vector2(771,407),1);phase="court-enter";tap(KEY_F1)
		7310:
			expect(g.screen=="keyboard","keyboard overlay");tap(KEY_F1);tap(KEY_E);phase="court-carry-cloth";move(KEY_D,g.Map.Court.HOOKS[1]-Vector2(5,0))
		7343:move(KEY_W,g.Map.Court.HOOKS[1]+Vector2(0,5))
		7362:
			move(KEY_NONE);tap(KEY_E);phase="court-hang";expect(g.notes.has("court_cloth"),"hung cloth at wall")
		7390:
			g.enter("court",Vector2(810,712),1);tap(KEY_E);phase="court-carry-baskets";move(KEY_D,g.Map.Court.NESTS[1]-Vector2(5,0))
		7420:move(KEY_S,g.Map.Court.NESTS[1]-Vector2(0,5))
		7434:
			move(KEY_NONE);tap(KEY_E);expect(g.notes.has("court_basket"),"nested baskets");phase="court-clear"
		7475:
			tap(KEY_TAB);phase="court-notebook"
		7530:
			tap(KEY_TAB);g.enter("market",Vector2(329,466),0);tap(KEY_G);phase="painted-map"
		7580:
			tap(KEY_RIGHT);expect(g.Guide.choices(g)[g.chart_index]=="gauge","map arrow selects opposite bank");phase="gauge-preview"
		7625:
			tap(KEY_E);expect(g.guide_target=="gauge","map selection pins a real street");tap(KEY_G);tap(KEY_F);phase="map-pencil"
		7680:
			tap(KEY_X);tap(KEY_E);tap(KEY_G);phase="map-free-look"
		7740:
			tap(KEY_G);g.begin(true);g.enter("tea",Vector2(408,504),3);tap(KEY_E);phase="keeper-topics"
			expect(g.screen=="interact" and not g.Conversation.partner(g).is_empty(),"keeper questions")
		7790:
			tap(KEY_S);tap(KEY_E);expect(g.screen=="talk" and g.renderer.speech_rect().has_area(),"keeper reply");phase="keeper-reply"
		7830:
			tap(KEY_E);tap(KEY_E);expect(g.screen=="interact" and g.Conversation.asked(g,1),"remembered topic");phase="heard-topic"
		7880:
			tap(KEY_ESCAPE);g.enter("home",Vector2(452,514),0);tap(KEY_E);tap(KEY_E);phase="two-part-reply"
		7910:
			tap(KEY_E);expect(g.screen=="talk" and g.lines.size()==1,"second line at stove")
		7940:finish();return
	frame_phase=phase;route_tick+=1
func finish()->void:
	get_tree().process_frame.disconnect(sample)
	var file:=FileAccess.open(output,FileAccess.WRITE)
	file.store_line("phase,elapsed_us")
	for i in tags.size():file.store_line(tags[i]+","+str(wall_ticks[i]))
	file.close()
	var meta:=FileAccess.open(output+".json",FileAccess.WRITE)
	meta.store_string(JSON.stringify({"engine_to_first_draw_ms":first_frame/1000.0,"window":str(get_window().size),"window_history":window_history,"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"os":OS.get_name()+" "+OS.get_version(),"max_fps":Engine.max_fps,"errors":errors,"frames":wall_ticks.size(),"route_ticks":route_tick,"route_step_us":ROUTE_STEP_US}, "  "))
	meta.close()
	g.hush();await get_tree().create_timer(.2).timeout
	get_tree().quit(0 if errors.is_empty() else 1)


