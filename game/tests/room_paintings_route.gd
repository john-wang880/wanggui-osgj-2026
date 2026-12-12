extends "res://tests/route.gd"

const Art := preload("res://room_paintings.gd")
const Cache := preload("res://painting_cache.gd")

func run() -> void:
	dest = OS.get_cmdline_user_args()[0]
	graphics = OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("places-%d.cfg" % Time.get_ticks_usec())
	spawn()
	for path in Art.PATHS.values():
		check(not ResourceLoader.has_cached(path), "skip decoding " + path + " before the title")
	tap(KEY_ENTER)
	g._process(.6)
	var loader = g.scene_view.approach
	check(loader.next_room(g) == "street", "the first crossing leads out to the street")
	Cache.finish(true)
	check(Cache.plates.has(Art.PATHS.street), "have street ready from home")
	check(not ResourceLoader.has_cached(Art.PATHS.mill), "no speculative loading of remote rooms")
	for room in ["street", "tea", "alley", "mill", "marsh", "market", "loft", "court", "shed", "quay", "hinge", "home"]:
		g.enter(room, g.Map.SPAWN[room], 0)
		g._process(.05)
		var plate: Sprite2D = g.scene_view.painted_plate
		var key: String = "home" if room == "tea" else room
		check(plate.texture.resource_path == Art.PATHS[key], "correct world layer " + room)
		var offset := 768 if room == "tea" else 0
		check(plate.region_rect == Rect2(Vector2(offset, 0), g.Map.SIZE[room]), "correct crop " + room)
		check(Cache.recent.size() <= Cache.LIMIT, "bounded while travelling")
		if room == "street":
			g.scene_walk.spot_id = "south_w"
			check(loader.next_room(g) == "market", "mouse destination before the closest door")
			g.scene_walk.stop()
			g.hero = g.local_spots.to_quay.p
			check(loader.next_room(g) == "quay", "find nearby threshold on foot")
			loader.prepare("quay")
			var shared: Texture2D = Art.fetch("quay")
			check(Cache.pending.is_empty(), "take ownership of the load on demand")
			check(Cache.plates[Art.PATHS.quay] == shared, "entering during a pending load keeps one copy")
		await capture(room)
	for landmark in Art.SHARED:
		check(Art.fetch(landmark) == Art.fetch(Art.SHARED[landmark]), "same painting in map and scene " + landmark)
	var current: Sprite2D = g.scene_view.painted_plate
	for key in Art.PATHS:
		if key != "home": Art.fetch(key)
	check(not Cache.plates.has(Art.PATHS.home) and current.texture.resource_path == Art.PATHS.home, "map browsing cannot evict the visible world")
	check(Art.fetch("tea") == current.texture, "reuse the world after cache eviction")
	g.hush()
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.2).timeout
	print("ROOM_PAINTINGS ", JSON.stringify({"passed":failures.is_empty(), "errors":failures}))
	quit(0 if failures.is_empty() else 1)
