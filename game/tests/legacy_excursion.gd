extends "res://tests/route.gd"
func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("migrated-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"use isolated v0.3.1 slot")
	var cfg:=ConfigFile.new();cfg.load(chapter_file)
	var was:Dictionary=cfg.get_value("episode","data",{})
	check(was.has("show_minimap") and not was.has("guide_target"),"genuine pre-guide record")
	spawn();tap(KEY_ENTER)
	check(g.room=="home" and g.hero==was.pos and g.notes==was.notes and g.world==was.world,"resume legacy story and coordinates")
	tap(KEY_H);check(g.screen=="journal" and g.hint_level==1,"first contextual hint")
	tap(KEY_TAB);use("exit")
	if walk(Vector2(504,804)):
		key(KEY_S,true);ticks(9);key(KEY_S,false)
	check(g.room=="market","walk through the sign without pressing E")
	use("reed_w")
	choose_at("reeds","拨开芦根看水痕")
	check(g.notes.has("reedline") and not g.notes.has("tidepair"),"reeds can be examined first")
	use("quay_e");choose_at("gauge","蹲下比一比水线")
	check(g.notes.has("tidepair") and not g.world.get("gangway",false),"full ring accessible before operating ramp")
	await create_timer(.18).timeout;g.hush();await create_timer(.18).timeout
	cleanup();spawn();tap(KEY_ENTER)
	check(g.room=="market" and g.notes.has("tidepair"),"expanded save reopens on south quay")
	print("LEGACY_EXCURSION ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions}))
	await create_timer(.18).timeout;g.hush();await create_timer(.18).timeout
	cleanup();await create_timer(.25).timeout;quit(0 if failures.is_empty() else 1)

