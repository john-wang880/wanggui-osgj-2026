extends "res://tests/hand_to_person_route.gd"

func caress_keys(page)->void:
	for i in 4:tap(KEY_R if page.source=="window" else KEY_Q)
	for i in 65:
		var offset:Vector2=page.light_at()-page.on_paper(page.SIGNS[1])
		if absf(offset.x)<=7 and absf(offset.y)<=7:break
		if absf(offset.x)>7:tap(KEY_RIGHT if offset.x>0 else KEY_LEFT)
		if absf(offset.y)>7:tap(KEY_DOWN if offset.y>0 else KEY_UP)

func new_slot(name_:String)->void:
	g.hush();g.writer.poll(true);await create_timer(.26).timeout;cleanup();await create_timer(.24).timeout
	chapter_file=dest.path_join(name_+"-%d.cfg"%Time.get_ticks_usec());spawn();tap(KEY_ENTER)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("sun-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);approach("home_window");tap(KEY_E);tap(KEY_L)
	check(g.screen=="home_window","there is nothing to hold up to the light before taking the ticket")
	tap(KEY_ESCAPE);use(g.stub.ID);inspect_pocket();tap(KEY_L)
	check(g.screen=="ferry_tickets" and g.ticket_light.source_at(g)=="","a ticket in a dim corner cannot be read by backlighting it")
	tap(KEY_ESCAPE);tap(KEY_Q);approach("home_window");tap(KEY_E)
	click_book(g.ticket_light.ENTRY.get_center());var page=g.ticket_light
	check(g.screen=="ticket_light" and page.source=="window","hold the actual ticket up to the family's open back window")
	if g.screen!="ticket_light":quit(1);return
	click_book(page.on_paper(page.SIGNS[0]));check(page.words.contains("朱砂") and not g.notes.has("ticket_fibre"),"the red seal is ordinary surface ink")
	var anchor:Vector2=page.paper;var desired:Vector2=page.light_at()-page.SIGNS[1]
	drag_piece(anchor,desired)
	click_book(page.on_paper(page.SIGNS[1]));check(not g.notes.has("ticket_fibre"),"moving into the sunlight with the paper flat does not identify the thin wires")
	var corner:Vector2=page.on_paper(Vector2(134,88))
	drag_piece(corner,corner+Vector2(0,30))
	var p:Vector2=page.paper;var tilt:float=page.turn
	check(tilt>.26,"tilt the sheet by lifting its actual lower corner")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter();approach("home_window");tap(KEY_E);tap(KEY_L);page=g.ticket_light
	check(page.paper.distance_to(p)<.2 and absf(page.turn-tilt)<.01 and not g.notes.has("ticket_fibre"),"restore paper placement and wrist angle before making an inference")
	await capture("后窗的亮光透出一截鱼尾")
	click_book(page.on_paper(page.SIGNS[1]))
	check(g.notes.has("ticket_fibre") and not g.notes.has("ticket_stock") and not g.notes.has("ferry_guest_pair"),"recognize the wire tail without learning how many guests there were or where the stock came from")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);use("exit");question_at("boatwoman","问沈娘渡条里的鱼尾纹")
	check(g.notes.has("ticket_stock") and not g.notes.has("watermark") and g.lines[0].contains("旧纸坊"),"only a living witness can identify the mill's paper stock")
	await new_slot("lamplight")
	use(g.stub.ID);use("exit");choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1);tap(KEY_ESCAPE)
	tap(KEY_1);tap(KEY_L);check(g.screen=="ferry_tickets" and not g.world.lit,"recovering an unlit lantern does not provide transmitted light")
	tap(KEY_ESCAPE);choose_at("rack","擦干灯把，借火点灯")
	var b=g.lamp_bench
	mouse(b.CLOTH,true);lift_at(b.DROPS[0]);lift_at(b.DROPS[1]);lift_at(b.DROPS[2]);mouse(b.DROPS[2],false)
	drag_piece(b.EMBER,b.WICK);click_book(b.TAKE.get_center())
	check(g.world.lit,"dry and light the lamp from the regular lending counter")
	tap(KEY_1);tap(KEY_L);page=g.ticket_light
	check(g.screen=="ticket_light" and page.source=="lamp","a lit lamp and an actual pocket ticket work together away from home")
	if g.screen!="ticket_light":quit(1);return
	caress_keys(page);tap(KEY_F);tap(KEY_E)
	check(not g.notes.has("ticket_fibre"),"the chosen printed seal is still the wrong material after alignment")
	tap(KEY_F);tap(KEY_E);check(g.notes.has("ticket_fibre") and page.visibility()>.64,"move, incline and identify the fish beneath the old lamp entirely by keyboard")
	await capture("用捞回来的灯辨出渡条的暗纹")
	tap(KEY_ESCAPE);check(g.screen=="ferry_tickets" and g.carried_items().has(g.stub.ITEM),"lower the intact original back to the pocket inspection")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("TICKET_LIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
