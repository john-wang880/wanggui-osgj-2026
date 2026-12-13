extends "res://tests/lock_ink_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await lock_trip()
	g.market_lock.arrive(g)
	walk_time(.82)
	check(g.room=="mill" and g.market_lock.return_trip(g),"on the steps with a boat waiting")
	g.cam=g.camera_target();g.scene_view.sync()
	await swatch("mill")
	var map=g.Map.Mill
	var plate:Texture2D=g.scene_view.MILL
	check(plate.get_size()==g.Map.SIZE.mill,"use the full courtyard at its native size")
	for at in [Vector2(487,524),Vector2(624,263),Vector2(1100,432),Vector2(1285,634)]:
		check(g.Map.on_floor("mill",at,g.world),"walkable "+str(at))
		if not walk(at):break
		walk_time(.45)
		g.cam=g.camera_target();g.scene_view.sync()
		await swatch("x%d"%at.x)
	for ledge in [map.PLATFORM,map.PIER]:
		check(g.Map.on_floor("mill",ledge.get_center(),g.world),"the two wooden landings")
		check(not g.Map.on_floor("mill",ledge.get_center()+Vector2(0,78),g.world),"the water beyond the ledge")
	if failures.is_empty():
		walk(g.market_lock.Reach.MILL_FOOT)
		walk_time(.4);g.cam=g.camera_target();g.scene_view.sync()
		await swatch("back")
		check(g.market_lock.return_trip(g),"boat trip back to West Ferry after walking")
	await done_bank()
	print("MILL_LIGHT ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
