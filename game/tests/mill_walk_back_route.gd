extends "res://tests/mill_lantern_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("return-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("接一家人回西渡")
	choose_at("lightstand","把灯挂在高钩上")
	choose_at("lightstand","提着旧灯看台阶")
	var lens=g.sight
	tap(KEY_F)
	check(g.screen=="sightline" and not lens.can_call(g),"the last step is still dark")
	tap(KEY_SPACE);tap(KEY_DOWN);tap(KEY_F)
	check(g.screen=="sightline" and lens.carry.lifting,"a preview does not summon father")
	tap(KEY_E)
	check(g.Mill.can_escort(g) and lens.can_call(g),"the real low hook completes the preparations")
	await capture("lit")
	var start:Vector2=g.hero
	tap(KEY_F)
	check(g.screen=="walk" and g.scene_walk.to_gangway and g.hero==start,"head for father on foot")
	key(KEY_D,true);g._physics_process(.04);key(KEY_D,false)
	check(not g.scene_walk.to_gangway and not g.world.has("gangway_steps"),"stepping aside cancels the invitation")
	choose_at("prow","从船头高度看台阶")
	click_book(lens.FATHER.get_center())
	for i in 58:g._physics_process(.016)
	await capture("return")
	arrive()
	check(g.screen=="mill_gangway" and g.hero.distance_to(g.local_spots.father.p)<78 and g.source=="father","step onto the timbers only after reaching him")
	await capture("help")
	var bridge=g.gangway
	click_book(Vector2(bridge.father+68,bridge.floor_y(bridge.father+68)))
	glide(.6);tap(KEY_E);glide(1.4)
	var step:float=bridge.father
	tap(KEY_ESCAPE)
	choose_at("douzi","蹲到豆子身边看台阶")
	check(step>bridge.BEGIN and g.world.has("gangway_steps"),"shore rest records both sets of footsteps")
	await capture("resume")
	tap(KEY_F);arrive()
	check(g.screen=="mill_gangway" and is_equal_approx(bridge.father,step),"offer a hand at the same place after a rest")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("MILL_WALK_BACK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
