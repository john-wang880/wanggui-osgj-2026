extends "res://tests/story_thread_route.gd"

func statement(tag:String)->void:
	chapter_file=dest.path_join("%s-%d.cfg"%[tag,Time.get_ticks_usec()])
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.6)
	tap(KEY_E);arrive();finish_talk();walk_time(.25)
	select_note("departure")
	tap(KEY_T);arrive();walk_time(.35)
	check(g.screen=="interact" and g.menu_items()[g.focus]=="问起西渡的木托","Shen offers the real account")
	tap(KEY_E);walk_time(.22)
	check(g.screen=="talk" and g.notes.has("mooring"),"hear Shen's words")
	await frame(tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await statement("speech")
	tap(KEY_R)
	check(g.screen=="journal" and g.journal_leaf.link.available(g),"compare from the spoken line")
	if failures.is_empty():
		await frame("pair")
		check(g.came_from=="walk" and not g.notes.has("two_empty_places"),"wait for the reader")
		tap(KEY_1);tap(KEY_2);tap(KEY_T);arrive();walk_time(.16)
		check(g.screen=="interact" and g.talk_fold=="fold:fare","ask the new question at the same mooring")
		await frame("again")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	graphics=false
	for choose_pair in [true,false]:
		await statement("hand" if choose_pair else "lamp")
		var voice=g.renderer.Voice
		var card:Rect2=g.renderer.speech_rect()
		var words:String=g.journal_leaf.link.POST if choose_pair else voice.clue(g)
		var boxes:Array=voice.phrase_boxes(g.renderer,card,g.lines[0],words,voice.clue(g))
		check(boxes.size()==1 and card.encloses(boxes[0]),"each spoken phrase fits in one line")
		var last:float=card.position.x
		for item in voice.buttons(g.renderer,g,card):
			check(item.box.position.x>=last and card.encloses(item.box),"choices remain inside the conversation")
			last=item.box.end.x
		if boxes.size()==1:
			click_book(boxes[0].get_center())
			if choose_pair:
				check(g.screen=="journal" and g.journal_leaf.link.available(g),"tap Shen's words about the post")
				tap(KEY_TAB)
				check(g.screen=="walk" and not g.notes.has("two_empty_places"),"leave without committing to a connection")
			else:
				arrive();walk_time(.3)
				check(g.screen=="landing_lamp" and not g.notes.has("two_empty_places"),"the lamp still has its own invitation")
		g.hush();g.writer.poll(true);await create_timer(.22).timeout
		cleanup();await create_timer(.22).timeout
	print("VOICE_PAIR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
