extends "res://tests/eaves_garden_route.gd"

func walls(room:String)->void:
	var size:Vector2=g.Map.SIZE[room]
	var span:Vector2=Vector2(960,540)/g.zoom_factor
	check(g.room==room and g.scene_view.room_light.room==room,"lit wall in "+room)
	check(g.scene_view.painted_plate.region_rect.size==size,"preserve the room plate")
	check(g.cam.x<0. and g.cam.x>=-68 and g.cam.x+span.x<=size.x+68,"shutters cover the full width")
	for x in [-22,size.x+22]:
		var p:=Vector2(x,g.hero.y)
		check(not g.can_stand(p) and g.scene_walk.target_at(g,p).is_empty(),"the recess stays outside the walking area")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("interior-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);flow(.56)
	walls("home")
	await capture("opening")
	approach("exit");flow(.45)
	walls("home")
	await capture("porch")
	use("exit");approach("tea");tap(KEY_E);flow(.85)
	walls("tea")
	await capture("sill")
	approach("teaman");flow(.6)
	walls("tea")
	await capture("tea")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.22).timeout
	print("ROOM_SHUTTERS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
