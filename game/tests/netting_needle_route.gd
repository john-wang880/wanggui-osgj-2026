extends "res://tests/reed_punt_route.gd"

func recover_shuttle()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("bay-needle-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");use("south_w");use("reed_e")
	approach("net");g._process(.4);point_world(Vector2(289,680));row("翻看网眼")
	check(str(g.lines).contains("朱线"),"the bare peg gives a visible clue before the find");dismiss()
	use("punt_east")
	check(g.punt.aboard(g),"start the search on the borrowed bamboo punt")
	if g.punt.aboard(g):
		var initial:Vector2=g.Needle.position(g)
		point_toward(initial+Vector2(32,0),150)
		# Put a fresh stroke behind the deck while it is beside the floating thread.
		for i in 50:
			if g.punt.cooldown<=.04:break
			ticks(1)
		click_water(g.hero+Vector2(-180,0));g._physics_process(.016)
		check(g.Needle.within_reach(g) and g.punt.velocity.length()>g.Needle.LIFT_SPEED,"the object is within reach but the raft is still moving fast")
		click_water(g.Needle.position(g))
		check(g.Needle.state(g)=="water" and g.world.has("needle_pool") and g.Needle.position(g).distance_to(initial)>45,"bow wave sends the loose shuttle away")
		tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		check(g.punt.aboard(g) and g.Needle.state(g)=="water" and g.world.has("needle_pool"),"the displaced wood stays in its eddy after reload")
		point_toward(g.Needle.position(g)+Vector2(32,4),180)
		click_book(g.punt.BRAKE.get_center())
		check(g.punt.velocity.length()<g.Needle.LIFT_SPEED and g.Needle.within_reach(g),"the planted pole steadies the deck at arm's length")
		await capture("定篙伸手够水里的朱线")
		click_book(g.punt.MOOR.get_center())
		check(g.Needle.state(g)=="carried" and not g.notes.has("needle_home"),"lifting the shuttle is distinct from returning it")
		tap(KEY_Q);pick("朱线网梭");check(g.active=="shuttle" and g.punt.aboard(g),"the recovered physical item can be held while aboard")
		point_toward(Vector2(478,550),160);point_toward(Vector2(444,659),150);tap(KEY_E)
		check(g.punt.dock(g.world)==2 and not g.punt.aboard(g),"bring it back to the net on the south bank")
		approach("net");g._process(.4);point_world(Vector2(287,682));row("把朱线网梭挂回木钉");dismiss()
		check(g.Needle.state(g)=="returned" and g.active=="hands" and g.notes.has("needle_home"),"hang the item actually held and release both hands")
		await capture("网梭挂回晒网架的木钉")
		tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		tap(KEY_Q);check(not g.menu_items().has("朱线网梭") and g.notes.count("needle_home")==1,"returned shuttle stays out of the bag and the water");tap(KEY_ESCAPE)

func run()->void:
	await recover_shuttle()
	g.writer.poll(true);g.hush();await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("NETTING_NEEDLE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
