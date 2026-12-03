extends "res://tests/skiff_egret_route.gd"

func motion(p:Vector2)->void:
	var event:=InputEventMouseMotion.new()
	event.position=g.renderer.get_global_transform_with_canvas()*p;event.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(event,true)

func frame_subject(offset:=Vector2.ZERO)->void:
	var pad=g.fieldbook
	var target:Vector2=g.skiff.bird.subject()+offset
	for i in 4:
		var shift:Vector2=((pad.eye-target)*pad.MAG).limit_length(172)
		if shift.length()<.2:return
		var start:=Vector2(460,233)
		mouse(start,true);motion(start+shift);mouse(start+shift,false)

func pencil_point(strip:int)->Vector2:
	var pad=g.fieldbook;var pose:int=pad.sheet.pose
	var tex:Texture2D=pad.DRAWINGS[pose];var box:Rect2=pad.art_box()
	var data:=tex.get_image();var highest:=-1.0;var here:=Vector2.ZERO
	for y in range(4,data.get_height()-3,4):
		for x in range(4,data.get_width()-3,4):
			var uv:=Vector2(x+.5,y+.5)/tex.get_size()
			if floori((uv.y if pose==0 else uv.x)*3)!=strip:continue
			var alpha:=data.get_pixel(x,y).a
			if alpha>highest:highest=alpha;here=uv
	return box.position+here*box.size

func fill_sheet()->void:
	for band in 3:
		var p:=pencil_point(band)
		mouse(p-Vector2(4,1),true);motion(p+Vector2(4,1));mouse(p,false)
	check(g.fieldbook.marks==7,"the pencil covers all three features of the chosen pose")
	click_book(g.fieldbook.ACTION.get_center())

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("fieldbook-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	var pad=g.fieldbook;var boat=g.skiff
	click_book(pad.READY.get_center())
	check(g.screen=="skiff_fieldbook" and pad.mode=="look","take the paper frame from a real boat")
	key(KEY_RIGHT,true);glide(1.4);key(KEY_RIGHT,false);tap(KEY_E)
	check(pad.mode=="look" and not g.world.has("egret_drawing"),"empty water cannot become a bird sketch")
	frame_subject(Vector2(26,0));tap(KEY_E)
	check(pad.mode=="draw" and pad.sheet.get("pose",-1)==0,"a stationary egret and the actual framing become a faint outline")
	if pad.mode=="draw":
		click_book(pencil_point(0));var first:int=pad.marks;var offset:Vector2=pad.sheet.offset
		check(first==1 and not g.notes.has("egret_drawing"),"unfinished pencil marks do not become a journal page")
		tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();spawn();tap(KEY_ENTER)
		pad=g.fieldbook;boat=g.skiff;tap(KEY_V)
		check(pad.mode=="draw" and pad.marks==first and pad.sheet.offset==offset,"the same draft and placement survive a title reload")
		fill_sheet();check(pad.mode=="album" and pad.pages(g).has("stand"),"the completed standing bird is kept")
		tap(KEY_ESCAPE)
		look_at_bird();until_feeding();tap(KEY_V);frame_subject(Vector2(-9,0))
		await capture("纸框里看见白鹭衔鱼")
		tap(KEY_E);check(pad.mode=="draw" and pad.sheet.pose==1,"the live feeding moment gives a distinct drawing")
		fill_sheet();await capture("膝上的衔鱼小像")
		tap(KEY_ESCAPE)
		for i in 130:
			g._process(.025)
			if boat.bird.flight<boat.bird.FLIGHT:break
		tap(KEY_V);glide(.6);frame_subject();tap(KEY_E)
		check(pad.mode=="draw" and pad.sheet.pose==2,"the flight can be caught in a moving frame")
		fill_sheet();check(pad.pages(g).size()==3 and g.notes.count("egret_drawing")==1,"three distinct pages survive in one fieldbook")
		tap(KEY_LEFT);check(pad.sheet.pose==1,"turn back to the feeding sheet");tap(KEY_ESCAPE)
		paddle_to(Vector2(554,178));paddle_to(boat.Reach.FORK_GATE);click_book(boat.LAND.get_center())
		paddle_to(Vector2(301,321));paddle_to(Vector2(417,308));paddle_to(Vector2(490,280));paddle_to(boat.Reach.LADDER,boat.Reach.LADDER_ART.get_center())
		tap(KEY_E);tied_at(3);tap(KEY_TAB)
		for i in g.notes.size():
			if g.current_note()=="egret_drawing":break
			tap(KEY_S)
		click_book(pad.ALBUM_BUTTON.get_center());check(g.screen=="skiff_fieldbook" and pad.source=="journal","the journal opens the saved sheets after disembarkation")
		tap(KEY_ESCAPE);check(g.screen=="journal" and g.current_note()=="egret_drawing","return to the same journal entry")
		tap(KEY_ESCAPE);choose_at("douzi","给豆子看看白鹭小像")
		check(pad.source=="child" and pad.sheet.pose==2,"Douzi can look at the actual carried fieldbook")
		tap(KEY_LEFT);tap(KEY_E);check(g.screen=="talk" and str(g.lines).contains("银光") and g.world.get("egret_shown",-1)==1,"he comments on the chosen feeding page")
		finish_talk()
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("EGRET_FIELDBOOK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
