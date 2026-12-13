extends "res://tests/caltrop_leaf_route.gd"

func spill_fruit(tag:String)->void:
	chapter_file=dest.path_join("return-%s-%d.cfg"%[tag,Time.get_ticks_usec()])
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.38)
	use("chestnut_yoke");tap(KEY_LEFT);tap(KEY_LEFT);tap(KEY_E)
	haul(KEY_S,.94,true);walk_time(.6)
	check(caltrops().has("loose") and g.hero.distance_to(caltrops().loose)>88,"leave one red fruit behind")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	spill_fruit("again")
	await frame("shed")
	var from:Vector2=g.hero
	tap(KEY_T)
	check(g.scene_walk.spot_id=="loose_caltrop" and g.hero==from and caltrops().has("loose"),"turn back without gathering at a distance")
	if failures.is_empty():
		walk_time(.1)
		check(g.hero!=from and caltrops().has("loose"),"walk toward the dropped fruit")
		check(g.prompts.active_spot(g).is_empty(),"keep the way back clear of unrelated prompts")
		await frame("back")
		tap(KEY_E);walk_time(.27)
		check(not g.scene_walk.destination.is_finite() and g.screen=="walk" and caltrops().has("loose"),"stop before the pickup without taking the nearby umbrella")
		tap(KEY_T);arrive();walk_time(.32)
		check(g.screen=="walk" and not caltrops().has("loose") and caltrops().left==7 and caltrops().right==1,"return the fruit to the lighter basket once")
		await frame("basket")
	await release_game()
	if failures.is_empty():
		spill_fruit("reload")
		await reenter();g.set_process(false);walk_time(.3)
		var y=g.chestnuts
		check(y.can_return(g),"a spill saved on the ground stays reachable")
		click_book(y.AGAIN.get_center());walk_time(.1)
		check(y.returning(g),"tap the same action after a reload")
		haul(KEY_D,.09)
		check(not y.returning(g) and caltrops().has("loose"),"steer away by hand")
		click_book(y.AGAIN.get_center());arrive()
		check(not y.can_return(g) and not y.returning(g) and caltrops().right==1,"one pickup clears both actions")
		await release_game()
	print("CALTROP_RETURN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
