extends "res://tests/wayside_seal_route.gd"

var samples:={}

func picture()->Dictionary:
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var calls:=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	return {"calls":calls,"pixels":root.get_texture().get_image().get_data()}

func sample(tag:String,opaque:bool)->void:
	var view=g.scene_view
	g._process(.02)
	check(view.visible!=opaque and view.covered()==opaque,"room visibility in "+tag)
	if not graphics:return
	view.visible=true
	view.sync_room()
	var before:Dictionary=await picture()
	view.visible=false
	var after:Dictionary=await picture()
	var equal:bool=before.pixels==after.pixels
	samples[tag]=[before.calls,after.calls,equal]
	check(equal==opaque,"full-frame pixel equality only under water at "+tag)
	view.visible=not opaque
	await frame(tag)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("below-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);choose_at("mother","请娘画一张去西渡的路笺")
	use("exit");settle()
	if graphics:
		for i in 3:await RenderingServer.frame_post_draw
	var scale_before:=Engine.time_scale
	Engine.time_scale=0.
	drop_on(0);tap(KEY_COMMA);walk_time(.5)
	await sample("paper",false)
	tap(KEY_F)
	await sample("pool",true)
	var fish=g.wayslip.prints.fish
	for i in 3:
		click_book(fish.gap(i));walk_time(1.5)
	walk_time(2.)
	check(fish.done(),"swim three gates")
	await sample("pair",true)
	tap(KEY_ESCAPE)
	await sample("thread",false)
	tap(KEY_ESCAPE);tap(KEY_L)
	await sample("drawing",false)
	Engine.time_scale=scale_before
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("MEMORY_WATER ",JSON.stringify({"samples":samples,"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
