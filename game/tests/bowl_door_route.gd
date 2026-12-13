extends "res://tests/bowl_touch_route.gd"

func supper_offer()->void:
	by_window("sill")
	g.set_process(false)
	var b=g.bowl_setting
	click_book(b.RING);wait_for_bowl()
	click_book(b.WINDOW);wait_for_bowl()
	click_book(b.center);g._process(.25)
	check(g.screen=="talk" and g.renderer.Voice.clue(g)==g.stub.PHRASE,"the first hint still allows a ferry question")
	tap(KEY_E);g._process(.32)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	supper_offer()
	var v=g.renderer
	var phrase:String=v.Voice.clue(g)
	check(phrase==g.door_wedge.AFTER_BOWL and g.door_wedge.invited(g),"the second line refers to the same door")
	var actions:Array=v.Voice.buttons(v,g,v.speech_rect())
	check(actions.map(func(a):return a.code)==[KEY_P,KEY_E,KEY_F,KEY_ESCAPE],"keep drawing, listening and wedging separate")
	var spans:Array=v.Voice.phrase_boxes(v,v.speech_rect(),g.lines[0],phrase)
	check(spans.size()==1,"only the spoken request is underlined")
	await capture("second")
	if spans.size()==1:click_book(spans[0].get_center())
	check(g.screen=="walk" and g.scene_walk.reply_action=="door","clicking her words starts walking")
	arrive();g._process(.25)
	check(g.screen=="door_wedge" and not g.notes.has("door_left_ajar"),"kneeling does not place the wedge yet")
	await capture("sill")
	for n in 7:tap(KEY_RIGHT)
	tap(KEY_TAB);tap(KEY_RIGHT);tap(KEY_E)
	for n in 130:g._process(.017)
	check(g.notes.has("door_left_ajar") and g.world.rice_place=="table" and g.notes.count("departure")==1,"both actions coexist")
	await capture("gap")
	tap(KEY_ESCAPE)
	use("exit");use("home")
	choose_at("mother","问爹几时离的家");tap(KEY_E)
	check(not g.door_wedge.invited(g),"the duplicate request stays hidden")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup()
	await process_frame
	supper_offer();tap(KEY_P)
	check(g.wayslip.has_paper(g) and not g.notes.has("door_left_ajar"),"choose a drawing instead from the same line")
	await capture("paper")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup()
	await create_timer(.28).timeout
	print("BOWL_DOOR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
