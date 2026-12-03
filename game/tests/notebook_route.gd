extends "res://tests/guide_route.gd"

func select_note(id:String)->void:
	tap(KEY_TAB)
	for i in g.notes.size():
		if g.current_note()==id:return
		tap(KEY_S)
	check(false,"missing journal entry "+id)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("pages-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	for catalog in [g.Story.JOURNAL,g.Mill.FACTS,g.Wharf.FACTS,g.Sketch.FACTS,g.Map.Quay.EVIDENCE,g.Channel.FACTS,g.board.FACTS]:
		for id in catalog:check(g.Notebook.ENTRIES.has(id),"metadata for "+id)
	for id in g.Notebook.ENTRIES:
		var item:Array=g.Notebook.ENTRIES[id]
		var area:String=g.Guide.PLACES[item[2]][1]
		var found:=false
		var when_recorded:Dictionary=g.world.duplicate()
		if g.Sketch.FACTS.has(id):when_recorded.merge({"rescued":true,"sketch_started":true,"sketch_ready":true},true)
		if g.Sketch.BOARDS.has(item[3]):when_recorded["sketch_site"]=item[3]
		for b in g.Map.objects(area,when_recorded):
			if b.id==item[3]:found=true
		check(found,"valid landmark for "+id)
	tap(KEY_TAB);tap(KEY_R)
	check(g.current_note()=="night" and g.pair_index==-1,"blank book cannot reveal future events")
	tap(KEY_TAB);choose_at("mother","问爹几时离的家");use("exit");choose_at("boatwoman","问起西渡的木托")
	check(g.Notebook.related(g.notes,"departure").size()==1,"two independent witnesses can be read together")
	use("bridge");use("plank")
	select_note("plank");check(g.Notebook.related(g.notes,"plank").size()==1,"both firsthand observations are available")
	await capture("阿澄的手记");tap(KEY_R)
	check(g.pair_index==0,"open two pages");await capture("桥东的两声")
	tap(KEY_ESCAPE);check(g.screen=="journal" and g.current_note()=="plank","return to same entry")
	tap(KEY_H);tap(KEY_R);check(not g.reading_hint and g.current_note()=="plank","hints return to notebook selection")
	tap(KEY_TAB);use("tea");choose_at("teaman","问桥东的响声")
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,chapter_file+".before_notebook")==OK,"preserve real notebook fixture")
	select_note("plank");tap(KEY_E)
	check(g.guide_target=="bridge" and g.guide_note=="plank" and g.guided_spot().id=="exit","pin a particular scene from another room")
	g.hush();cleanup();spawn();tap(KEY_ENTER)
	check(g.guide_note=="plank" and g.guided_spot().id=="exit" and g.route_name()=="桥东木桩","saved pin preserves exact site")
	use("exit")
	check(g.guided_spot().id=="plank","street points to timber rather than bridge midpoint")
	verify(draw_path(g.guided_spot()),g.guided_spot())
	use("bridge");g._process(.1);check(g.guide_note=="plank","general landmark cannot satisfy a precise revisit")
	approach("plank");g._process(.1);check(g.guide_note=="" and g.guide_target=="","arrived at intended E interaction")
	select_note("tea");tap(KEY_E);pick_place("")
	check(g.guide_note=="" and g.guide_target=="","free exploration removes exact pin")
	var catalog_size:int=g.Notebook.ENTRIES.size()
	g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("NOTEBOOK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"actions":actions,"catalog":catalog_size}))
	quit(0 if failures.is_empty() else 1)
