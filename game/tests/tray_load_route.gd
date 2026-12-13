extends "res://tests/wayside_seal_route.gd"

const Cache=preload("res://painting_cache.gd")
const Rooms=preload("res://room_paintings.gd")
const Lantern=preload("res://landing_lamp.gd")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("prelude-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	var path:String=Cache.FLOATING_LAMP
	g._process(.02)
	if graphics:
		for i in 4:await RenderingServer.frame_post_draw
		await frame("title")
	check(g.dusk_lamp.TITLE_LAMP.get_size()==Vector2(453,216) and (not graphics or g.dusk_lamp.TITLE_LAMP.get_image().has_mipmaps()),"small filtered lamp for the title and reflection")
	check(not ResourceLoader.has_cached(path),"do not decode the landing before showing the title")
	tap(KEY_ENTER)
	walk_time(.52);Cache.finish(true)
	check(Cache.plates.has(Rooms.PATHS.street) and not ResourceLoader.has_cached(path),"the next street backdrop has priority")
	var approach=g.scene_view.approach
	approach.prepare("street",false)
	check(Cache.pending.is_empty(),"skip the painting for an already recovered lamp")
	walk_time(.42)
	Cache.finish(true)
	check(Cache.plates.has(path) and Cache.pending.is_empty(),"ready at the next idle interval")
	var plate:Texture2D=Cache.plates.get(path)
	check(plate!=null and Lantern.FLOAT.diffuse_texture==plate and Lantern.FLOAT.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"filter only the moving street lamp")
	check(preload("res://mill_fit_art.gd").FIT_FLOAT==plate and preload("res://sill_net.gd").TRAY==plate and preload("res://home_window.gd").LAMP==plate,"one original shared by the window, net, and close-up")
	await frame("home")
	use("exit");walk_time(.7)
	check(g.room=="street" and Cache.recent.size()<=Cache.LIMIT,"walk to the bank with bounded memory")
	await frame("water")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("TRAY_LOAD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
