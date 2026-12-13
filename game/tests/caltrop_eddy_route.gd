extends "res://tests/caltrop_leaf_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	bring_fruit("eddy")
	tap(KEY_J);finish_talk();walk_time(.7)
	await frame("drift")
	walk_time(.62)
	await frame("turn")
	var reply=g.greeting.reply
	tap(KEY_Y);walk_time(.3)
	await frame("point")
	var box:Rect2=g.landing.float_box(g)
	var point:Vector2=(box.position+box.size*Vector2(.9,.65)-g.cam)*g.zoom_factor
	click_book(point)
	check(g.scene_walk.reply_action=="look" and g.screen=="walk","click the actual iron ring while answering")
	arrive()
	check(g.screen=="landing_lamp" and not g.world.lamp and not g.world.get("landing_partner",false),"arrive without skipping the investigation")
	await release_game()
	if failures.is_empty():
		bring_fruit("tap")
		g.picture.switch(g,true)
		tap(KEY_J);finish_talk();walk_time(.86)
		reply=g.greeting.reply
		check(g.picture.compact and not reply.opened and reply.Eddy.visible(g),"find the leaf on the smaller canvas before opening replies")
		await frame("small")
		var leaf:Vector2=reply.Eddy.leaf(reply.Eddy.ring(g.landing.float_box(g)),g.age)
		check(not reply.Eddy.touched(g,(g.landing.HOOP-g.cam)*g.zoom_factor),"the net keeps a separate target")
		click_book((leaf-g.cam)*g.zoom_factor)
		check(g.scene_walk.reply_action=="look" and not reply.Eddy.visible(g),"follow the moving leaf with a single click")
		arrive()
		check(g.screen=="landing_lamp" and not g.world.lamp,"arrive in the same scene")
		await frame("there")
		g.picture.switch(g,true)
		await release_game()
	print("CALTROP_EDDY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
