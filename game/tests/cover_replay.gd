extends "res://tests/route_base.gd"

# Take both images in the same viewport and freeze shader time so that
# moving rain and reflections don't pollute the pixel comparison.
var trace := []

func render() -> int:
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)

func sample(expected:String, full:=true) -> void:
	check(g.screen==expected,"reached "+expected+" instead of "+g.screen)
	g._process(.016)
	var room = g.scene_view
	check(room.visible != full, "room visibility behind "+expected)
	room.visible = true
	room.sync_room()
	var original := await render()
	var before := root.get_texture().get_image()
	# Also hide the world under transparent controls as a negative control.
	room.sync()
	if not full: room.visible = false
	var reduced := await render()
	var after := root.get_texture().get_image()
	var same := before.get_data()==after.get_data()
	trace.append([expected,original,reduced,same])
	check(same == full, "unexpected pixel difference for "+expected)
	if full: check(reduced < original, "no reduction for "+expected)
	if same != full:
		before.save_png(dest.path_join(expected+"-with.png"))
		after.save_png(dest.path_join(expected+"-without.png"))
	room.sync()

func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("covers-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	for i in 4:await RenderingServer.frame_post_draw
	var speed := Engine.time_scale
	Engine.time_scale = 0.
	g.begin(true)
	g.enter("home",g.stub.FOOT,1)
	await sample("walk",false)
	g.home_window.open(g)
	await sample("home_window")
	g.stub.corner.open(g)
	await sample("ticket_corner")
	g.world["rice_place"]="hand"
	g.bowl_setting.open(g)
	await sample("bowl_setting")
	g.repair_drawer.open(g)
	await sample("repair_drawer")
	g.enter("tea",Vector2(373,483),0)
	g.tea_sight.open(g)
	await sample("tea_sight")
	g.enter("street",Vector2(516,720),0)
	await sample("walk",false)
	g.choices("boatwoman")
	await sample("interact",false)
	g.screen="walk"
	g.open_book()
	await sample("journal",false)
	g.open_chart()
	await sample("journal")
	g.testimony.open(g,"journal")
	await sample("witness_chart")
	g.piling.open(g)
	await sample("piling_rubbing")
	g.stub.open(g,"walk")
	await sample("ferry_tickets")
	g.skipping.open(g)
	await sample("stone_skip")
	g.duck_course.open(g)
	await sample("duck_course")
	g.bank_hook.enter(g)
	await sample("bank_hook")
	g.bank_hook.leave(g)
	g.landing.open(g,"look")
	await sample("landing_lamp")
	g.world["landing_in_net"]=true
	g.net_haul.open(g)
	await sample("net_haul")
	g.world.erase("landing_in_net")
	g.world.lamp=true
	g.choices("lamp_detail")
	await sample("interact")
	g.wick_glass.open(g)
	await sample("wick_glass")
	g.lamp_fiber.open(g)
	await sample("lamp_fiber")
	g.lamp_marks.open(g)
	await sample("lamp_marks")
	g.lamp_marks.flip(g,false)
	await sample("lamp_marks")
	g.lamp_bench.open(g)
	await sample("lamp_bench")
	g.world["home_stub"]=true
	g.world.lit=true
	g.ticket_light.open(g)
	await sample("ticket_light")
	g.screen="walk"
	g.stub.open(g,"walk")
	g.ticket_light.open(g)
	await sample("ticket_light")
	g.enter("home",g.stub.FOOT,1)
	g.home_window.open(g)
	g.ticket_light.open(g)
	await sample("ticket_light")
	g.enter("street",Vector2(516,720),0)
	g.pocket.open(g)
	await sample("bag")
	g.Samples.browse(g)
	await sample("samples")
	g.screen="ending"
	g.focus=0
	await sample("ending")
	g.screen="walk"
	await sample("walk",false)
	# Returning after a room change under a full cover must update both
	# the map and the rendered actors on the first visible frame.
	g.enter("home",g.stub.FOOT,1)
	g.pocket.open(g)
	g._process(.016)
	check(not g.scene_view.visible, "keep a new room hidden under the bag")
	g.screen="walk"
	g._process(.016)
	check(g.scene_view.visible and g.scene_view.scene_room=="home" and g.scene_view.kitchen.visible,"restore the correct room")
	Engine.time_scale = speed
	g.hush()
	g.writer.poll(true)
	root.remove_child(g)
	g.free()
	await create_timer(.4).timeout
	print("COVERS ",JSON.stringify({"errors":failures,"rows":trace}))
	quit(0 if failures.is_empty() else 1)
