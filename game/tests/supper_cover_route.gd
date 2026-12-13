extends "res://tests/returned_bite_route.gd"
var draws:=0
func drawn()->void:draws+=1

func render()->int:
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)

func sample(expected:String)->void:
	check(g.screen==expected,"reach "+expected)
	g._process(.016)
	var room=g.scene_view
	check(room.covered() and not room.visible,expected+" hides the room")
	if not graphics:return
	room.visible=true;room.sync_room()
	var before:=await render()
	var original:=root.get_texture().get_image()
	room.visible=false
	var after:=await render()
	var current:=root.get_texture().get_image()
	print("CALLS ",expected," ",before," ",after," ",original.get_data()==current.get_data())
	check(original.get_data()==current.get_data(),expected+" compositing")
	check(after<before,expected+" fewer draw calls")
	room.visible=not room.covered()

func still(label:String)->void:
	if not graphics:return
	await render()
	draws=0
	for i in 8:
		g._process(.016)
		await RenderingServer.frame_post_draw
	print("REDRAWS ",label," ",draws)
	check(draws==0,label+" redraws while still")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("table-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(g_seed(),chapter_file)==OK,"homecoming save")
	spawn();g.set_process(false);tap(KEY_ENTER);sit()
	g.renderer.draw.connect(drawn)
	await sample("supper_serving")
	tap(KEY_E);tap(KEY_E);tap(KEY_1)
	await sample("returned_bite")
	key(KEY_E,true);flow(1.6);key(KEY_E,false);flow(.6)
	check(g.returned_bite.finished,"complete the bite")
	await still("received")
	tap(KEY_E);tap(KEY_ESCAPE);pick("再沿河走走");g._process(.1)
	check(g.screen=="walk" and g.scene_view.visible,"room restored")
	g.hush();g.writer.poll(true);cleanup()
	chapter_file=dest.path_join("door-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);approach("exit");tap(KEY_R);g._process(.04)
	g.renderer.draw.connect(drawn)
	check(g.screen=="door_wedge","door")
	await still("closed")
	for i in 7:tap(KEY_RIGHT)
	tap(KEY_TAB);tap(KEY_E);flow(2.3)
	check(g.door_wedge.seated,"door seated")
	await still("seated")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("SUPPER_COVER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
