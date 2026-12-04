extends "res://tests/chart_route.gd"

func no_cover(panel:Rect2,partner:Dictionary)->bool:
	for p:Vector2 in [g.hero,partner.p]:
		var at:Vector2=(p-g.cam)*g.zoom_factor
		if panel.intersects(Rect2(at-Vector2(23,78),Vector2(46,80))):return false
	return true

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("kitchen.cfg")
	spawn();tap(KEY_ENTER);approach("mother");var foot:Vector2=g.hero
	tap(KEY_E);var person:Dictionary=g.Conversation.partner(g);var card:Rect2=g.Conversation.box(g,person)
	check(g.screen=="interact" and person.id=="mother" and no_cover(card,person),"kitchen questions leave both actors visible")
	await capture("01_灶前问娘");var first:Rect2=g.Conversation.row_box(card,0)
	click_at(first.get_center());check(g.screen=="talk" and g.lines.size()==2 and g.speaker=="阿芸","first question opens two replies")
	check(g.renderer.speech_rect().has_area(),"speech card attached to mother")
	await capture("02_阿芸回话")
	click_at(Vector2(2,2));check(g.lines.size()==2,"outside click keeps the reply")
	click_at(g.renderer.speech_rect().get_center());check(g.lines.size()==1 and g.screen=="talk","inside click advances once")
	click_at(g.renderer.speech_rect().get_center());check(g.screen=="walk" and g.hero==foot,"second click returns to the same foot")
	tap(KEY_E);check(g.Conversation.asked(g,0),"heard question marked")
	var sit:int=g.menu_items().find("陪娘坐一会儿");check(sit>=0,"find the sit-by-the-fire topic")
	for i in sit:tap(KEY_S)
	tap(KEY_ENTER)
	check(g.screen=="talk" and g.lines[0].contains("袖口"),"keyboard selects a different question")
	tap(KEY_ESCAPE);g.persist();g.writer.poll(true);cleanup();spawn();tap(KEY_ENTER);tap(KEY_E)
	check(g.Conversation.asked(g,g.menu_items().find("陪娘坐一会儿")),"remembered after normal reload");tap(KEY_ESCAPE)
	use("exit");approach("rack");tap(KEY_E);check(g.Conversation.partner(g).is_empty(),"physical workbench keeps its own actions");tap(KEY_ESCAPE);cleanup()
	chapter_file=dest.path_join("keeper.cfg");check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"old tea save")
	spawn();tap(KEY_ENTER);tap(KEY_E);person=g.Conversation.partner(g);card=g.Conversation.box(g,person)
	check(person.id=="teaman" and no_cover(card,person) and g.Conversation.asked(g,0),"old tea visit retained; two actors in view")
	await capture("03_茶柜旁选话");click_at(g.Conversation.row_box(card,1).get_center())
	check(g.screen=="talk" and g.lines[0].contains("石嘴"),"asked about the back wall by mouse")
	await capture("04_问茶伯后墙水口");click_at(g.renderer.speech_rect().get_center())
	tap(KEY_E);check(g.Conversation.asked(g,1),"second tea question checked")
	# Only the current six choices are on the card. Scroll to the last page.
	for i in g.options.size():
		if g.Conversation.first_row(g)+g.Conversation.ROWS>g.options.size():break
		var wheel:=InputEventMouseButton.new()
		wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN;wheel.pressed=true
		wheel.position=g.renderer.get_global_transform_with_canvas()*card.get_center()
		root.push_input(wheel,true)
	click_at(g.Conversation.row_box(card,g.options.size()-g.Conversation.first_row(g)).get_center());check(g.screen=="walk","mouse can say goodbye")
	cleanup();chapter_file=dest.path_join("boatwoman.cfg");check(DirAccess.copy_absolute(args[2],chapter_file)==OK,"old lamp save")
	spawn();tap(KEY_ENTER);approach("boatwoman");tap(KEY_E);person=g.Conversation.partner(g);card=g.Conversation.box(g,person)
	check(g.present_label(g.source)=="给沈娘看灯" and no_cover(card,person),"show the lamp from a nearby conversation")
	await capture("05_西渡递灯")
	var gift:int=g.Conversation.evidence_row(g);check(gift>=0 and g.options[gift][1]=="showlamp","R and the lamp share one action row")
	click_at(g.Conversation.row_box(card,gift-g.Conversation.first_row(g)).get_center());check(g.screen=="talk" and g.speaker=="沈娘" and g.lines[0].contains("灯芯"),"click sends actual evidence to the boatwoman")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("TALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions}));quit(0 if failures.is_empty() else 1)
