extends "res://tests/mother_walk_route.gd"

func question_at(id:String,caption:String)->void:
	approach(id);tap(KEY_E)
	var i:int=g.menu_items().find(caption)
	check(i>=0,"find the original conversation topic "+caption)
	if i<0:return
	while g.focus!=i:tap(KEY_S)
	tap(KEY_E)

func pin(who:int,place:int)->void:
	var page=g.testimony
	mouse(page.card(who).get_center(),true)
	var target:Vector2=page.MARKS[place]
	var motion:=InputEventMouseMotion.new();motion.position=g.renderer.get_global_transform_with_canvas()*target;root.push_input(motion,true)
	mouse(target,false)

func touch_piling()->void:
	approach("witness_post");tap(KEY_E);click_book(Vector2(485,217));tap(KEY_ESCAPE)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("witness-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);question_at("mother","问爹几时离的家")
	var page=g.testimony
	check(g.screen=="talk" and page.speech(g),"the first direct answer offers the street drawing")
	click_book(page.badge(g.renderer.speech_rect()).get_center())
	check(g.screen=="witness_chart" and page.heard(g,0) and not page.heard(g,1),"open the map with only mother's actual testimony")
	pin(0,2);tap(KEY_F);check(page.words.contains("出门") and not g.notes.has("witness_west"),"a mark at the bridge is still a guess")
	pin(0,0);tap(KEY_F);check(page.question=="" and not g.notes.has("witness_west"),"one account cannot establish an empty piling")
	tap(KEY_ESCAPE);check(g.screen=="talk" and g.lines.size()==2,"closing returns to exactly the same spoken line");finish_talk()
	use("exit");question_at("boatwoman","问起西渡的木托");tap(KEY_B)
	pin(1,1);tap(KEY_F);check(page.question=="west","two independent placed voices allow a deduction")
	tap(KEY_E);check(not g.notes.has("witness_west") and not g.notes.has("bare_piling"),"no witness claimed to see him board a boat")
	tap(KEY_F);tap(KEY_DOWN);tap(KEY_E)
	check(g.notes.has("witness_west") and g.local_spots.has("witness_post"),"a supported inference opens an actual check on the bank")
	tap(KEY_G);check(g.screen=="walk" and g.guided_spot().id=="witness_post","use the inset to route to the actual piling")
	touch_piling();check(g.notes.has("bare_piling"),"touch the old grooves at the marked spot")
	await reenter();page=g.testimony;tap(KEY_TAB)
	click_book(page.BOOK.get_center())
	check(g.screen=="witness_chart" and page.places(g)==[0,1,-1] and g.notes.has("bare_piling"),"resume the same map from the field journal after a restart")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);use("tea");question_at("teaman","问桥东的响声");tap(KEY_B)
	check(page.selected==2,"the living tea witness has his own map slip")
	tap(KEY_LEFT);tap(KEY_E)
	check(page.places(g)[2]==3,"keyboard pins the third account to the tea shop's water outlet")
	await capture("三人的原话落在水街图上")
	tap(KEY_F);check(page.question=="east","test what tea uncle personally observed")
	click_book(page.ANSWERS[1].get_center());check(not g.notes.has("witness_east"),"hearing a sound does not identify the person on the water")
	tap(KEY_F);click_book(page.ANSWERS[0].get_center());tap(KEY_H)
	check(g.screen=="walk" and g.guide_note=="witness_east","a second route leads to the existing water investigation")
	use("exit");check(g.guided_spot().id=="outlet","the route ends at the street's physical water outlet")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	chapter_file=dest.path_join("piling-first-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");touch_piling()
	check(g.notes.has("bare_piling") and not g.notes.has("mooring") and not g.notes.has("witness_west"),"the same piling can be found before any witness speaks")
	choose_at("boatwoman","问沈娘那根空桩系过谁的船");check(g.notes.has("mooring"),"ask about the empty post by following one's own observation")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.23).timeout
	print("WITNESS_CHART ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
