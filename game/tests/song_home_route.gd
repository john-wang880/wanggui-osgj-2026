extends "res://tests/witness_visit_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("song-home-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	use("exit")
	approach("bridge")
	tap(KEY_L)
	var r=g.bridge_listen
	var e=g.table_echo
	tap(KEY_O)
	check(g.screen=="bridge_listen" and not e.offer(g),"no invitation for an unfinished tune")
	for point in [r.DRAIN,r.WEST,r.POST]:
		r.move_to(point.x)
		key(KEY_SPACE,true)
		for i in 170:g._process(1./60.)
		key(KEY_SPACE,false)
	check(e.offer(g) and r.song.order==[1,0,2],"a complete tune can go home")
	g.world["mother_walk"]={"location":"tea"}
	check(not e.offer(g),"Ma is away")
	g.world.erase("mother_walk")
	tap(KEY_R)
	tap(KEY_O)
	check(g.screen=="bridge_listen" and r.song.index>=0 and not e.offer(g),"listen first")
	tap(KEY_ESCAPE)
	await capture("bridge")
	click_book(e.HOME.get_center())
	check(g.screen=="walk" and g.scene_walk.pin_id=="home","click the invitation")
	follow("home")
	await capture("door")
	tap(KEY_E)
	check(g.room=="home" and g.guided_spot().get("id","")=="mother","reach only the threshold")
	follow("mother")
	await capture("mother")
	for item in g.prompts.layout(g.renderer,g,g.closest()):
		if item.code==KEY_L:
			check(g.prompts.ZONE.encloses(item.box),"the whole prompt can be clicked")
			click_book(item.box.get_center())
			break
	check(g.screen=="table_echo" and g.source=="mother","play the kitchen directly")
	await capture("kitchen")
	tap(KEY_ESCAPE)
	tap(KEY_L)
	check(g.screen=="table_echo","reopen with L")
	for k in [KEY_2,KEY_3,KEY_1,KEY_1]:tap(k)
	check(g.notes.has("table_echo") and not e.pending(g),"retire the invitation")
	tap(KEY_E)
	finish_talk()
	tap(KEY_E)
	check(g.screen=="interact" and g.menu_items().has("问爹几时离的家"),"keep the regular conversation")
	g.hush()
	g.writer.poll(true)
	await create_timer(.24).timeout
	cleanup()
	await create_timer(.24).timeout
	print("SONG_HOME ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
