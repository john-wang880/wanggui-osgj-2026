extends "res://tests/wayside_match_route.gd"

func point_at(world_at:Vector2) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=g.renderer.get_global_transform_with_canvas()*((world_at-g.cam)*g.zoom_factor)
	root.push_input(motion,true)

func clear_view(site:Rect2) -> bool:
	var box:=Rect2((site.position-g.cam)*g.zoom_factor,site.size*g.zoom_factor)
	var map:=Rect2(g.minimap.position,g.minimap.SIZE)
	var paper:Rect2=g.wayslip.CARD
	paper.position+=g.wayslip.paper_offset(g)
	return Rect2(0,0,960,540).encloses(box) and not map.intersects(box) and not paper.intersects(box)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tea-front-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	var walk_to=g.scene_walk
	var face=walk_to.Front
	var s=g.wayslip
	s.take(g,"east")
	g.world.wayside_slips.east=1
	g.enter("street",Vector2(1103,552),2)
	settle()
	check(clear_view(face.KETTLE),"the kettle sits below the map at the east end of the bridge")
	check(walk_to.target_at(g,face.KETTLE.get_center())=="","kettle does not enter the alley")
	await capture("east")
	drop_on(4)
	arrive()
	settle()
	check(s.current(g)==5,"match at the kettle actually depicted")
	point_at(face.DOOR.get_center())
	check(walk_to.hover_id=="tea","the walking surface of the shop")
	await capture("shop")
	point_world(Vector2(1233,390))
	check(g.room=="tea","point at the stone step to enter")
	if not failures.is_empty():quit(1);return
	walk(Vector2(402,536))
	settle()
	check(clear_view(s.LOOK[5]),"indoor fire is visible below the map and clear of the paper")
	await capture("fire")
	drop_on(5)
	arrive()
	check(g.notes.has("walked_tea_slip"),"match the fire without an intervening menu")
	tap(KEY_P)
	use("exit")
	settle()
	point_at(face.PANEL.get_center())
	check(walk_to.hover_id=="gateface","solid boards next to the tray")
	await capture("wood")
	point_world(face.PANEL.get_center())
	check(g.screen=="talk" and not g.world.gate_open,"the solid panel is still solid")
	finish_talk()
	settle()
	point_at(face.GATE.get_center())
	check(walk_to.hover_id=="gate","find the lattice under the awning")
	await capture("lattice")
	point_world(face.GATE.get_center())
	check(g.room=="street" and g.screen=="interact" and not g.world.gate_open,"cannot walk through a closed gate")
	pick("凑近格孔")
	check(g.screen=="lattice_gate","old view through the slats")
	tap(KEY_ESCAPE)
	g.world.hook=true
	g.active="hook"
	point_world(face.GATE.get_center())
	lift_alley_bar()
	settle()
	check(g.world.gate_open,"opening the gate from outside")
	point_at(face.GATE.get_center())
	await capture("open")
	point_world(face.GATE.get_center())
	check(g.room=="alley" and g.screen=="walk","one click through the opening")
	if not failures.is_empty():quit(1);return
	use("gateback")
	approach("gate")
	tap(KEY_E)
	check(g.screen=="interact" and g.menu_items().has("再看看木闩后头"),"keyboard keeps the option to look back at the hinge")
	tap(KEY_ESCAPE)
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("TEA_FRONT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
