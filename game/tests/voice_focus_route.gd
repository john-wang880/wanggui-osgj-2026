extends "res://tests/river_dialogue_route.gd"

func point_to(code:Key)->void:
	var v=g.renderer
	for choice in v.Voice.buttons(v,g,v.speech_rect()):
		if choice.code==code:
			lift_at(choice.box.get_center())
			return
	check(false,"missing spoken choice "+str(code))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("voice-focus-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	question_at("mother","问爹几时离的家")
	g._process(.5)
	var v=g.renderer
	var card:Rect2=v.speech_rect()
	var phrase:Array=v.Voice.phrase_boxes(v,card,g.lines[0],v.Voice.clue(g))
	check(phrase.size()==1,"underlined clue")
	if not phrase.is_empty():lift_at(phrase[0].get_center())
	check(g.voice_focus.hot(KEY_F),"hover the words to see how to follow them")
	await capture("clue")
	lift_at(g.testimony.badge(card).get_center())
	check(g.voice_focus.hot(KEY_B),"point at testimony")
	tap(KEY_LEFT)
	check(g.voice_focus.hot(KEY_F),"step left from continue to follow-up")
	tap(KEY_ENTER)
	check(g.stub.phrase(g)==g.stub.CORNER and not g.voice_focus.hot(KEY_F),"one follow-up with no carryover")
	tap(KEY_RIGHT)
	check(g.voice_focus.hot(KEY_ESCAPE),"select close")
	await capture("dismiss")
	tap(KEY_ENTER)
	check(g.screen=="walk","close selected by keyboard")
	question_at("mother","问爹几时离的家")
	tap(KEY_RIGHT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not g.voice_focus.hot(KEY_ESCAPE),"refocusing never closes the conversation")
	point_to(KEY_ESCAPE)
	check(g.voice_focus.hot(KEY_ESCAPE),"hover close")
	tap(KEY_ENTER)
	check(g.wayslip.Match.invitation(g) and g.again.available(g),"Enter continues despite mouse hover")
	lift_at(g.again.area(v.speech_rect()).get_center())
	check(g.voice_focus.hot(KEY_TAB),"return to the same person")
	await capture("again")
	tap(KEY_LEFT)
	check(g.voice_focus.hot(KEY_P),"select drawing invitation")
	await capture("draw")
	tap(KEY_KP_ENTER)
	check(g.screen=="walk" and g.wayslip.route(g)=="west" and g.wayslip.opened(g),"keypad Enter gets a real slip")
	g.hush()
	g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.3).timeout
	print("VOICE_FOCUS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
