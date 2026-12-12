extends "res://tests/cover_replay.gd"

# Compare both paths within one frame clock. Shaders use global time, so
# images from separate launches are unsuitable for exact rain comparisons.
class EntireStreet extends "res://street_fixture.gd":
	func _draw() -> void:
		for id in Part.values():
			part=id
			super._draw()

class SeparateWashes extends "res://room_light.gd":
	func pool(at: Vector2, radii: Vector2, angle: float, tint: Color) -> void:
		wash(self,at,radii,angle,tint)

class AllMotion extends "res://river_motion.gd":
	func street_bounds() -> Rect2:
		return Rect2(-300,-300,2400,1800)

var river := AllMotion.new()
var full := EntireStreet.new()
var washes := SeparateWashes.new()

func compare_view(label: String) -> void:
	var view = g.scene_view
	g._process(.016)
	g.cam=g.camera_target()
	view.sync()
	var street: bool = g.room=="street"
	check(view.fixtures.visible==street,"no street props inside "+label)
	full.texture_filter=view.fixtures.texture_filter
	river.texture_filter=view.effects.texture_filter
	full.visible=street
	full.queue_redraw()
	washes.switch_to(view.room_light.room)
	washes.set_landing(view.room_light.landing_seat)
	washes.show()
	view.fixtures.hide()
	view.room_light.hide()
	var original := await render()
	var before := root.get_texture().get_image()
	washes.hide()
	view.room_light.show()
	await render()
	var lit := root.get_texture().get_image()
	full.hide()
	view.fixtures.visible=street
	var reduced := await render()
	var after := root.get_texture().get_image()
	var uncropped := reduced
	if street:
		view.effects.hide()
		river.show()
		river.queue_redraw()
		uncropped = await render()
		var reference := root.get_texture().get_image()
		check(reference.get_data()==after.get_data(),"same river pixels at "+label)
		check(reduced<=uncropped,"no extra river calls at "+label)
		# The 1021-unit western view includes every stone and both banks of the ford.
		if label in ["steps","east"]:check(reduced<uncropped,"fewer offscreen props at "+label)
		river.hide()
		view.effects.show()
	# Constant vertex colours in the combined triangles may round by one
	# channel step. Require exact pixels for all the scenery behind them.
	var light_error := 0.
	if before.get_data()!=lit.get_data():
		light_error = before.compute_image_metrics(lit,false).max
	var same := lit.get_data()==after.get_data()
	if not same or light_error>1.:
		before.save_png(dest.path_join(label+"-before.png"))
		lit.save_png(dest.path_join(label+"-light.png"))
		after.save_png(dest.path_join(label+"-after.png"))
	check(same,"unchanged scenery "+label)
	check(light_error<=1.,"light tint within one channel step "+label)
	check(reduced<original,"fewer draw calls "+label)
	trace.append([label,original,reduced,light_error,uncropped])

func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("street-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	for i in 4:await RenderingServer.frame_post_draw
	var speed := Engine.time_scale
	Engine.time_scale=0.
	g.begin(true)
	var view=g.scene_view
	river.g=g
	river.hide()
	view.add_child(river)
	view.move_child(river,view.effects.get_index())
	full.g=g
	view.add_child(full)
	view.move_child(full,view.fixtures.get_index())
	washes.texture_filter=view.room_light.texture_filter
	view.add_child(washes)
	view.move_child(washes,view.room_light.get_index())
	for spot in [["west",317,425], ["bridge",749,480], ["east",1233,425], ["water",516,722], ["steps",982,802]]:
		g.enter("street",Vector2(spot[1],spot[2]),1)
		await compare_view(spot[0])
	g.world["ferry_board_up"]=true
	g.world["cat_home"]=true
	g.world["gate_open"]=true
	g.world["basket_aside"]=true
	g.world["hook"]=true
	g.world["rescued"]=true
	g.enter("street",Vector2(471,709),1)
	await compare_view("return")
	g.hero=Vector2(1300,470)
	await compare_view("gate")
	for room in g.Map.NAMES:
		if room=="street":continue
		g.enter(room,g.Map.SPAWN[room],0)
		await compare_view(room)
	Engine.time_scale=speed
	g.hush()
	g.writer.poll(true)
	g.queue_free()
	await create_timer(.2).timeout
	print("STREET_REPLAY ",JSON.stringify({"views":trace,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
