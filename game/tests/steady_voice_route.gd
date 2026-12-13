extends "res://tests/river_dialogue_route.gd"

func read_both(tag:String)->void:
	var v=g.renderer
	var samples: Array[Dictionary]=[]
	for i in 2:
		g._process(.5)
		var card: Rect2=v.speech_rect()
		check(card.has_area() and g.lines.size()==2-i,"both lines are real speech: "+tag)
		if not card.has_area():return
		var sample={"paper":card}
		for item in v.Voice.buttons(v,g,card):
			sample[item.code]=item.box
		samples.append(sample)
		await capture(tag+str(i))
		check(sample.has(KEY_E) and sample.has(KEY_ESCAPE),"continue and close on both lines")
		if not sample.has(KEY_E) or not sample.has(KEY_ESCAPE):return
		if i==0:click_book(sample[KEY_E].end-Vector2(8,17))
	click_book(samples[0][KEY_E].end-Vector2(8,17))
	check(g.screen=="walk" and g.lines.is_empty() and not g.scene_walk.destination.is_finite(),"two clicks in one place finish "+tag+" without accepting a side trip")
	for field in ["paper",KEY_E,KEY_ESCAPE]:
		check(samples[0][field]==samples[1][field],"keep "+str(field)+" steady when the choices change for "+tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("steady-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	question_at("mother","问爹几时离的家")
	await read_both("home")
	if failures.is_empty():
		select_note("departure")
		tap(KEY_T)
		arrive()
		check(g.screen=="interact" and g.talk_fold=="fold:fare","bring Ma's words to Shen")
		tap(KEY_F)
		if failures.is_empty():await read_both("quay")
	g.hush()
	g.writer.poll(true)
	await create_timer(.24).timeout
	cleanup()
	await create_timer(.24).timeout
	print("STEADY_VOICE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
