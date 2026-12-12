extends "res://tests/route_base.gd"

# Take both images in the same viewport and freeze shader time so that
# moving rain and reflections don't pollute the pixel comparison.
var trace := []
var graphics := false

func render() -> int:
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)

func sample(expected:String, full:=true) -> void:
	check(g.screen==expected,"reached "+expected+" instead of "+g.screen)
	g._process(.016)
	var room = g.scene_view
	check(room.covered()==full and room.visible!=full,expected+" background visibility")
	if not graphics:return
	# Force the right room even after travelling between two close-ups.
	room.visible=true
	room.sync_room()
	var original := await render()
	var before := root.get_texture().get_image()
	room.visible = false
	var reduced := await render()
	var after := root.get_texture().get_image()
	var same := before.get_data()==after.get_data()
	trace.append([expected,original,reduced,same])
	print("compare ",trace.back())
	check(same==full,expected+" compositing changed")
	if same!=full:
		before.save_png(dest.path_join(expected+"-with.png"))
		after.save_png(dest.path_join(expected+"-without.png"))
	room.visible=not full

func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("covers-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	graphics=DisplayServer.get_name()!="headless"
	if graphics:
		for i in 4:await RenderingServer.frame_post_draw
	var speed := Engine.time_scale
	Engine.time_scale = 0.
	g.begin(true)
	g.enter("street",Vector2(742,512),0)
	g.bridge_listen.open(g)
	await sample("bridge_listen")
	g.bridge_listen.leave(g)
	g.enter("street",Vector2(507,633),0)
	await sample("walk",false)
	g.choices("boatwoman")
	await sample("interact",false)
	g.screen="walk"
	g.rail_sieve.open(g,false)
	await sample("rail_sieve")
	g.lost_scoop.read(g)
	await sample("scoop_notice",false)
	for i in 4:
		g.lost_scoop.inspect(g,i)
		await sample("scoop_seam")
	g.world.float_sketch_runs=[{"trip":1,"knot":0,"order":[0],"filed":false}]
	g.float_sketchbook.open(g,"walk")
	await sample("float_sketchbook")
	g.fish_pen.open(g)
	await sample("live_fish_pen")
	g.garden.open(g)
	await sample("eaves_garden")
	g.seeds.open(g)
	await sample("balsam_pod")
	g.world.flower_errand="note"
	g.umbrella.read(g)
	await sample("eaves_note")
	g.jianzi.open(g)
	await sample("shuttlecock")
	g.west_catch.open(g)
	await sample("west_catch")
	g.bridge_trial.open(g)
	await sample("bridge_trial")
	g.lattice_gate.open(g)
	await sample("lattice_gate")
	g.world.piling_lines_lent=true
	g.piling_lines.open(g,"walk")
	await sample("piling_lines")
	g.screen="duck_course"
	g.duck_duet.open(g,0)
	await sample("duck_duet")
	g.fog_ferry.open(g)
	await sample("fog_ferry")
	g.world.tofu_ferry_docked=true
	g.tofu.open(g)
	await sample("tofu_scale")
	g.screen="walk"
	g.enter("tea",Vector2(401,485),1)
	await sample("walk",false)
	g.window_knock.open(g)
	await sample("window_knock")
	g.tea_counter.open(g)
	await sample("tea_counter")
	g.mother_walk.location="tea"
	g.mother_walk.mode="waiting"
	g.local_spots.mother={"id":"mother","p":Vector2(506,504),"person":true}
	g.world.lidded_tea={"leaves":1,"water":.9,"flowers":true,"steep":.8}
	g.shared_tea.open(g)
	await sample("shared_tea")
	g.screen="walk"
	g.enter("home",Vector2(391,825),0)
	g.world["rail_sounds"]=[0,1,2]
	g.fact("rail_pair")
	g.fact("rail_song")
	g.table_echo.open(g)
	await sample("table_echo")
	g.table_echo.leave(g)
	g.home_window.open(g)
	g.world["landing_partner"]=true
	g.sill_net.open(g)
	await sample("sill_net")
	g.sill_net.close(g)
	g.world.erase("landing_partner")
	g.screen="walk"
	g.rice.open(g)
	await sample("rice_wrap")
	g.rice.finish(g)
	await sample("rice_parcel")
	g.family_map.open(g)
	await sample("family_map")
	g.travel_bundle.open(g,"bundle_chest")
	await sample("travel_bundle")
	g.door_wedge.open(g)
	await sample("door_wedge")
	g.world.tofu_home=true
	g.fry.open(g)
	await sample("tofu_fry")
	g.screen="walk"
	g.enter("mill",Vector2(575,512),1)
	g.world.lamp=true
	g.fit.open(g)
	g.mill_rope.open(g)
	await sample("mill_rope_match")
	g.vat.open(g)
	await sample("paper_vat")
	g.screen="walk"
	g.enter("shed",Vector2(929,318),1)
	g.Map.Shed.open_bench(g)
	await sample("shed_bench")
	g.Map.Shed.bench_key(g,KEY_D)
	g.Map.Shed.bench_key(g,KEY_E)
	await sample("shed_bench")
	g.screen="walk"
	g.enter("marsh",Vector2(300,405),1)
	g.net_mend.open(g)
	await sample("net_mend")
	g.reed_hide.open(g)
	await sample("reed_hide")
	g.reed_hide.close_up=true
	await sample("reed_hide")
	g.world.kept_paper=true
	g.paper_boat.open(g)
	await sample("paper_boat")
	g.fact("paper_boat")
	g.paper_current.open(g)
	await sample("paper_current")
	g.screen="walk"
	g.enter("street",Vector2(477,663),1)
	g.world.hook=true
	g.world.lamp=true
	g.world.landing_method="hook"
	g.fact("tray_scratch")
	g.ring_fit.open(g)
	await sample("ring_fit")
	g.screen="walk"
	await sample("walk",false)
	Engine.time_scale = speed
	g.hush()
	g.writer.poll(true)
	root.remove_child(g)
	g.free()
	await create_timer(.4).timeout
	print("COVERS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"pixels":trace.size()}))
	quit(0 if failures.is_empty() else 1)
