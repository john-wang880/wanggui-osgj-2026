extends "res://tests/route.gd"

const Cache := preload("res://painting_cache.gd")
const TABLE := "res://assets/first_supper_place.webp"
const DESK := "res://assets/ferry_tickets_desk.webp"

func run() -> void:
	dest = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("paintings-%d.cfg" % Time.get_ticks_usec())
	spawn()
	check(not ResourceLoader.has_cached(TABLE) and not ResourceLoader.has_cached(DESK), "the title can open without decoding the close-ups")
	var table: Texture2D = g.bowl_setting.TABLE
	check(table != null and table.get_size() == Vector2(1440, 810), "first request loads the original supper painting")
	var desk: Texture2D = g.stub.DESK
	check(desk == Cache.fetch(DESK) and g.bowl_setting.TABLE == table, "repeated use returns the same texture")
	var old: WeakRef = weakref(desk)
	desk = null
	var count := 0
	for photo in DirAccess.get_files_at("res://assets"):
		if not photo.ends_with(".webp"): continue
		var path := "res://assets/" + photo
		if path == TABLE or path == DESK: continue
		var texture := Cache.fetch(path)
		check(texture != null, "load " + path)
		check(Cache.plates.size() <= Cache.LIMIT, "bounded illustration cache")
		count += 1
		if count >= Cache.LIMIT - 1: break
	check(Cache.plates.has(TABLE) and not Cache.plates.has(DESK), "keep the last page touched, evict the older page")
	check(old.get_ref() == null, "no hidden strong reference keeps a closed page in memory")
	check(g.stub.DESK.resource_path == DESK, "returning to an evicted painting loads the correct art")
	table = null
	g.hush()
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.2).timeout
	print("PAINTING_CACHE ", JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
