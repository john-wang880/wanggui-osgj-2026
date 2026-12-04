extends "res://tests/hand_to_person_route.gd"

func visit(i:int)->void:
	use(g.lost_scoop.IDS[i])
	check(g.screen=="scoop_seam" and g.lost_scoop.site==i,"crouch at the real post at this end of the bridge: "+str(i))

func slip_in_pocket()->void:
	tap(KEY_Q)
	var index:int=g.carried_items().find(g.lost_scoop.ITEM)
	check(index>=0,"picked up a real object")
	for i in g.carried_items().size():
		if g.focus==index:break
		tap(KEY_S)
	tap(KEY_1);tap(KEY_Q)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("tea-measure-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");var s=g.lost_scoop
	check(g.local_spots.has(s.IDS[2]) and not g.local_spots.has(s.IDS[1]),"the protruding blue handle can be discovered without ever reading the notice")
	walk(Vector2(433,531));g._process(.5)
	await capture("柳桥西头红棚下的寻物纸")
	click_book((s.SIGN_BOX.get_center()-g.cam)*g.zoom_factor);arrive()
	check(g.screen=="scoop_notice" and g.notes.has("scoop_notice"),"click the painted street sign to read the owner's route")
	await capture("茶伯写的竹茶则启事");tap(KEY_ENTER)
	for i in [0,1,3]:
		visit(i);tap(KEY_LEFT);check(not s.found(g),"other bridge corners cannot produce the scoop");tap(KEY_ESCAPE)
	visit(s.RIGHT_POST);var p:=Vector2(s.at_left()+24,s.Y)
	drag_piece(p,p-Vector2(183,0))
	check(s.drawn<30. and not s.found(g),"the lip catches a flat scoop")
	p=Vector2(s.at_left()+20,s.Y)
	mouse(p,true);lift_at(p+Vector2(-69,-68));mouse(p+Vector2(-69,-68),false)
	check(s.turn>.8 and s.drawn>84 and not s.found(g),"turn the thin bamboo on its edge to work it halfway out")
	tap(KEY_ESCAPE);await reenter();s=g.lost_scoop;visit(s.RIGHT_POST)
	check(s.turn>.8 and s.drawn>84 and s.words.contains("侧着"),"the half-extracted utensil survives the title screen")
	await capture("石缝里抽出缠蓝线的竹茶则")
	for i in 9:
		if g.screen!="scoop_seam":break
		tap(KEY_LEFT)
	check(g.screen=="talk" and s.carrying(g) and not g.local_spots.has(s.IDS[2]),"the same piece moves into inventory once clear of the far lip")
	finish_talk();slip_in_pocket();use("tea");approach("teaman");g._process(.5);tap(KEY_E);tap(KEY_1)
	check(s.returned(g) and not g.carried_items().has(s.ITEM) and g.speaker=="茶伯","hand the actual scoop over from the tied pocket")
	finish_talk();question_at("teaman","借茶灶，冲一碗茶");var t=g.tea_counter
	drag_piece(t.MEASURE.get_center(),Vector2(654,194))
	check(t.leaves==0,"a measure dropped outside the bowl adds no tea")
	drag_piece(t.MEASURE.get_center(),t.CUP.get_center())
	check(t.leaves==2 and "一平则" in t.words,"one level measure puts exactly two pinches into the working bowl")
	tap(KEY_3);check(t.leaves==2,"a second measure cannot overflow the old recipe")
	await capture("找回的竹茶则回到炒青罐旁")
	tap(KEY_ESCAPE);use("exit");use(s.SIGN)
	check(s.returned(g) and g.screen=="scoop_notice","the owner has replaced the lost notice with thanks")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	chapter_file=dest.path_join("scoop-first-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");s=g.lost_scoop;visit(s.RIGHT_POST)
	for i in 4:tap(KEY_UP)
	for i in 9:tap(KEY_LEFT)
	check(s.carrying(g) and g.notes.has("scoop_find") and not g.notes.has("scoop_notice"),"recognize and extract the tool on a fresh walk before seeing the sign")
	finish_talk();use("tea");question_at("teaman","把缠蓝线的竹茶则还给茶伯");finish_talk()
	use("exit");use(s.SIGN)
	check(s.returned(g) and not g.notes.has("scoop_notice") and g.screen=="scoop_notice","a chance finder only sees the owner's thank-you note")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("BRIDGE_SCOOP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
