extends "res://tests/route.gd"

func click(at:Vector2)->void:
	var pos:Vector2=g.renderer.get_global_transform_with_canvas()*at
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=pos;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down
		root.push_input(e,true)

func back_to_title()->void:
	tap(KEY_ESCAPE);pick("存档并回标题")
	check(g.screen=="title" and g.save_path==chapter_file,"title is back on the main slot")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("main-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段");tap(KEY_ESCAPE)
	check(g.known_save.is_empty() and not FileAccess.file_exists(chapter_file),"browse and back with no main game yet")
	pick("水街片段");pick("归家的第一筷")
	check(g.room=="home" and g.world.get("father_home",false),"fresh sample opens even before starting the main story")
	choose_at("mother","把爹的碗翻过来");pick("坐下夹一筷菜");tap(KEY_E);tap(KEY_E)
	tap(KEY_ESCAPE);pick("再沿河走走");back_to_title()
	check(g.known_save.is_empty() and not FileAccess.file_exists(chapter_file),"serving dinner does not create a main save")
	tap(KEY_ENTER);choose_at("mother","问爹几时离的家");use("exit");back_to_title()
	var main_copy:=FileAccess.get_file_as_bytes(chapter_file)
	check(not main_copy.is_empty() and g.known_save.room=="street","main game resumes its own playthrough")
	var seeds:Dictionary={}
	for i in g.Samples.SEEDS.size():
		var path:String=g.Samples.seed_path(i)
		if args.has("bundled"):check(path.get_base_dir()==OS.get_executable_path().get_base_dir().path_join("samples"),"load shipped seeds from beside the executable")
		seeds[path]=FileAccess.get_md5(path)
	pick("水街片段")
	var box:Rect2=g.renderer.front_menu_box()
	click(box.get_center()+Vector2(0,box.size.y))
	check(g.room=="tea" and not g.rubbing.saved(g.world).is_empty(),"mouse selects the teahouse sample")
	choose_at("tea_paper","把两张拓片并排看");tap(KEY_R);tap(KEY_E);back_to_title()
	check(FileAccess.get_file_as_bytes(chapter_file)==main_copy,"a finished sample never changes the main save bytes")
	pick("水街片段");pick("给爹留饭")
	check(g.room=="home" and not g.world.get("father_home",false) and not g.notes.has("tide_letter"),"supper at the start of the story has a third independent slot")
	use("rice_bench");use("chair");back_to_title()
	g.hush();cleanup();spawn()
	pick("水街片段")
	for i in g.menu_items().find("豆子的归路图"):tap(KEY_S)
	await capture("标题上的水街片段");tap(KEY_E)
	check(g.room=="street" and g.world.get("rescued",false),"drawing sample starts at the rescued family")
	back_to_title();pick("水街片段");pick("茶柜对拓")
	check(g.notes.has("tide_letter") and g.room=="tea","sample resumes its own progress after application restart")
	back_to_title();pick("水街片段");pick("归家的第一筷")
	check(g.serving.portion(g.world,0)==0 and not g.notes.has("tide_letter"),"each part still has its original independent progress")
	back_to_title();tap(KEY_ENTER)
	check(g.room=="street" and g.notes.has("departure") and not g.notes.has("first_bites"),"regular continue returns to the original exact storyline")
	back_to_title()
	var sample_slot:String=g.Samples.slot(chapter_file,1)
	check(DirAccess.copy_absolute(sample_slot,sample_slot+".bak")==OK,"prepare a backup sample")
	var bad:=FileAccess.open(sample_slot,FileAccess.WRITE)
	bad.store_string("[episode]\ndata={}\n");bad.close()
	pick("水街片段");pick("茶柜对拓")
	check(g.notes.has("tide_letter"),"invalid primary still resumes the sample's valid backup")
	back_to_title()
	var broken_bytes:="[episode]\ndata={}\n"
	for path:String in [sample_slot,sample_slot+".bak"]:
		var invalid:=FileAccess.open(path,FileAccess.WRITE)
		invalid.store_string(broken_bytes);invalid.close()
	pick("水街片段");pick("茶柜对拓")
	check(g.screen=="samples" and g.sample_error!="" and g.save_path==chapter_file,"two unreadable saves leave the user in the library")
	check(FileAccess.get_file_as_string(sample_slot)==broken_bytes and FileAccess.get_file_as_bytes(chapter_file)==main_copy,"a bad sample does not overwrite either playthrough")
	tap(KEY_ESCAPE)
	for path:String in seeds:check(FileAccess.get_md5(path)==seeds[path],"packaged seed stays read-only")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("SAMPLE_STORIES ",JSON.stringify({"passed":failures.is_empty(),"keys":actions,"errors":failures}))
	quit(0 if failures.is_empty() else 1)
