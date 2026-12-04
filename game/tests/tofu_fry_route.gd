extends "res://tests/tofu_scale_route.gd"

func enter_stove(pointer:bool)->void:
	approach(g.tofu.HOME);tap(KEY_E)
	if pointer:click_book(g.fry.INVITE.get_center())
	else:tap(KEY_T)
	check(g.screen=="tofu_fry","reach the iron pan through the parcel in the kitchen")

func until_crust(i:int,value:float)->void:
	for frame in 400:
		var s:Dictionary=g.fry.slices[i]
		if float(s.heat[int(s.face)])>=value:return
		g._process(1./30.)
	check(false,"the skillet warms the face actually touching the oil")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("family-tofu-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");begin();shove(465.);tap(KEY_SPACE);drift(11.);shove(230.);drift(5.)
	tap(KEY_ESCAPE);ask_board(true);cut_line(.5,true);weigh(0,true)
	for k in 10:tap(KEY_UP)
	drift(.9);tap(KEY_F);finish_talk();use("home");tie_second(g.tofu.ITEM)
	approach("mother");g._process(.5);tap(KEY_E);tap(KEY_2);finish_talk()
	var plain:=dest.path_join("parcel-at-home.cfg")
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,plain)==OK,"save a separate copy before lighting the stove")
	enter_stove(true);var f=g.fry
	drag_piece(f.LEAF[0],f.PAN)
	drag_piece(f.LEAF[1],f.PAN+Vector2(-11,5))
	check(f.where(0)=="pan" and f.where(1)=="leaf","the second piece cannot occupy the same patch of oil")
	drag_piece(f.LEAF[1],f.PAN+Vector2(-148,0));drift(1.5)
	check(float(f.slices[0].heat[0])>float(f.slices[1].heat[0])*1.6,"one center and one edge slice see genuinely different heat")
	click_book(f.spot(0));check(f.slices[0].chipped and f.slices[0].face==1,"a premature lift chips a real corner")
	tap(KEY_F);check(f.where(0)=="pan","an unheated second face cannot be served")
	until_crust(0,.81);click_book(f.spot(0));until_crust(0,.85)
	mouse(f.spot(0),true);lift_at(f.PASS);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var h:float=f.slices[1].heat[0];drift(4.);mouse(f.PASS,false)
	check(f.grip==-1 and f.where(0)=="pan" and f.slices[1].heat[0]==h,"a lost mouse grab and focus cannot plate or scorch the meal")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);drag_piece(f.spot(0),f.PASS)
	tap(KEY_ESCAPE);await reenter();enter_stove(false);f=g.fry
	check(f.where(0)=="plate" and f.slices[0].chipped and f.where(1)=="pan" and absf(float(f.slices[1].heat[0])-h)<.06,"save and return to the same cooked faces and the real plated piece")
	tap(KEY_2);until_crust(1,1.72);tap(KEY_E);until_crust(1,.8);tap(KEY_F)
	tap(KEY_3);tap(KEY_E);tap(KEY_LEFT);until_crust(2,.86);tap(KEY_E);until_crust(2,.9)
	await capture("锅里翻出金皮，盘上两片留下各自的火候")
	tap(KEY_F)
	check(g.screen=="talk" and g.speaker=="阿芸" and g.lines[0].contains("焦边") and g.world.tofu_fried==["掉角","焦边","两面金黄"] and not g.world.has("tofu_frying"),"serve the actual mixed plate and hear a response to its own browning")
	finish_talk();await reenter();approach(g.tofu.HOME);tap(KEY_E);tap(KEY_T)
	check(g.screen=="talk" and g.lines[0].contains("深褐色") and g.notes.count("tofu_fried")==1,"the same cooked meal replaces the parcel without producing more raw tofu")
	await capture("青盘里留着刚刚煎出的三片豆腐")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	chapter_file=plain;spawn();tap(KEY_ENTER);enter_stove(false);f=g.fry
	for i in 3:
		tap(KEY_1+i);tap(KEY_E);until_crust(i,.87);tap(KEY_E)
		until_crust(i,.89);tap(KEY_F)
	check(g.screen=="talk" and g.lines[0].contains("金灿灿") and g.world.tofu_fried==["两面金黄","两面金黄","两面金黄"],"an untouched saved parcel can be cooked entirely by keyboard, with a different family response")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("TOFU_FRY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
