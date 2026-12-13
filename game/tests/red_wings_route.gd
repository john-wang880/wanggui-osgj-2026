extends "res://tests/home_pair_route.gd"

func along(id:String)->void:
	await super.along(id)
	var bird=g.scene_view.pin_steps.swallow
	check(bird.pair,"both swallows follow the stitches through "+id)
	var at:Vector2=bird.perch
	var phase:int=bird.wing
	for i in 12:bird.sync(g)
	check(at==bird.perch and phase==bird.wing and not bird.is_queued_for_deletion(),"resting wings stay in place")
	if id=="street":
		tap(KEY_O);tick_walk()
		check(not bird.is_visible_in_tree(),"fold both wings on stopping")
		tap(KEY_G)
		await capture("ribbon")
		tap(KEY_G);tap(KEY_O)
