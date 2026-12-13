extends "res://tests/door_request_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	hear_request();tap(KEY_F);arrive()
	for n in 7:tap(KEY_RIGHT)
	tap(KEY_TAB);tap(KEY_RIGHT);tap(KEY_E);flow(2.)
	tap(KEY_ESCAPE);use("exit");flow(.6)
	var id:String=g.Map.Sill.ID
	check(g.local_spots.has(id) and g.scene_view.room_light.door_gap>=.235,"door light and mother's silhouette")
	await capture("door")
	var at:Vector2=(g.Map.Sill.FOOT-Vector2(0,44)-g.cam)*g.zoom_factor
	lift_at(at);await capture("hover")
	click_book(at);arrive();flow(.42)
	check(g.screen=="talk" and g.speaker=="阿芸" and g.source==id and g.landing.trip=="rack","ask through the doorway about the handle")
	await capture("reply")
	tap(KEY_F);arrive();flow(.35)
	check(g.screen=="interact" and g.source=="rack","mother sends us to the right lending bench")
	await capture("rack")
	if failures.is_empty():
		pick("拿起借用台上的长钩")
		approach("home");tap(KEY_R)
		check(g.screen=="talk" and g.landing.trip=="lamp","the second clue knows the hook is in hand")
		await capture("next")
		tap(KEY_ESCAPE);use("home")
		check(g.local_spots.has("mother") and not g.local_spots.has(id),"mother remains in the house")
	for key in ["rescued","father_home","mother_walk","door_wedge_gap"]:
		var state:Dictionary=g.world.duplicate(true)
		state[key]={"mode":"waiting","room":"tea"} if key=="mother_walk" else (0. if key=="door_wedge_gap" else true)
		check(not g.Map.Sill.waiting(state),"no extra doorway figure for "+key)
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("DOORSTEP_CALL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
