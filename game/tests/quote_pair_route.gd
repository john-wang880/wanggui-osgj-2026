extends "res://tests/hand_to_person_route.gd"

func all_pairs(page)->void:
	var pair=page.pair
	var thoughts:Dictionary={}
	for a in 4:
		for b in range(a+1,4):
			pair.clear()
			click_book(pair.clip(a).get_center())
			click_book(pair.clip(b).get_center())
			var words:String=pair.thought(page.question)
			check(not words.is_empty() and not thoughts.has(words),"a distinct reflection for each combination")
			thoughts[words]=true
			click_book(pair.clip(a).get_center())
			number_key(a)
			check(pair.marked==[b,a] and pair.thought(page.question)==words,"swap which line is read first")
	check(thoughts.size()==6,"six pairs per bank")
	pair.clear()

func number_key(i:int)->void:
	tap([KEY_1,KEY_2,KEY_3,KEY_4][i])

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("pair-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	question_at("mother","问爹几时离的家")
	tap(KEY_B)
	pin(0,0)
	tap(KEY_ESCAPE)
	finish_talk()
	use("exit")
	question_at("boatwoman","问起西渡的木托")
	tap(KEY_B)
	pin(1,1)
	tap(KEY_F)
	var page=g.testimony
	var pair=page.pair
	check(page.question=="west" and pair.marked.is_empty(),"two voices on the dock")
	await capture("listen")
	all_pairs(page)
	tap(KEY_2)
	tap(KEY_1)
	tap(KEY_4)
	check(pair.marked==[0,3] and not g.notes.has("witness_west"),"third word replaces oldest without making a deduction")
	await capture("post")
	click_book(pair.BACK.get_center())
	check(page.question.is_empty() and page.places(g)==[0,1,-1],"leave by the paper edge, keep both pins")
	tap(KEY_F)
	check(pair.marked.is_empty(),"no leftover circles")
	tap(KEY_DOWN)
	tap(KEY_E)
	tap(KEY_ESCAPE)
	finish_talk()
	use("tea")
	question_at("teaman","问桥东的响声")
	tap(KEY_B)
	pin(2,3)
	tap(KEY_F)
	check(page.question=="east" and not g.notes.has("witness_east"),"the second question")
	all_pairs(page)
	click_book(pair.clip(2).get_center())
	lift_at(pair.clip(3).get_center())
	check(pair.hover==3 and pair.marked==[2],"hover does not select")
	await capture("sound")
	click_book(pair.clip(3).get_center())
	await capture("wood")
	click_book(page.ANSWERS[1].get_center())
	check(not g.notes.has("witness_east"),"the right clues cannot award a wrong conclusion")
	tap(KEY_F)
	tap(KEY_E)
	check(g.notes.count("witness_east")==1 and g.notes.count("witness_west")==1,"keep the direct choice")
	g.hush()
	g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.3).timeout
	print("QUOTE_PAIR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
