extends "res://tests/quay_creel_route.gd"

func free_one(index:int)->void:
	var p=g.fish_pen
	var t=p.trail
	await bring_in()
	tap(KEY_E);tap(KEY_V);walk_time(1.3)
	tap(KEY_1);tap(KEY_T)
	check(g.screen=="live_fish_pen" and not t.offered(g),"a stocked fish cannot lead out")
	var before:Dictionary=p.residents(g)[0].duplicate()
	tap(KEY_R);tap_mark(p.DISH.get_center());tap_mark(p.OUTLET)
	walk_time(8.)
	check(p.residents(g).is_empty() and t.offered(g) and t.last==before,"the same released fish, no copies")
	if index==0:
		await frame("choice")
		tap_mark(p.OUTLET)
	else:tap(KEY_T)
	walk_time(.34)
	check(t.swimming(g) and g.screen=="walk" and t.last.kind==before.kind and t.last.id==before.id,"see its markings in the river")
	if index==0:
		await frame("out")
		walk_time(1.29)
		await frame("turn")
		walk_time(.79)
		await frame("bow")
		walk_time(1.21)
		check(not g.notes.has("bare_piling") and t.at.distance_to(g.testimony.FOOT)<130. and t.at.x>600. and t.at.y<707.,"it waits for you without solving the clue")
		await frame("post")
		var point:Vector2=(t.at-g.cam)*g.zoom_factor
		check(g.scene_walk.target_at(g,t.at)==t.POST,"follow a turn in the water")
		tap_mark(point)
		check(g.screen=="walk" and g.scene_walk.spot_id==t.POST,"set off along the bank")
		key(KEY_A,true);g._physics_process(.016);key(KEY_A,false)
		check(g.screen=="walk" and not g.scene_walk.destination.is_finite(),"you can still go the other way")
		tap_mark((t.at-g.cam)*g.zoom_factor)
		walk_time(.05)
		await frame("go")
	else:tap(KEY_T)
	walk_time(1.8)
	check(g.screen=="piling_rubbing" and not t.swimming(g) and not g.notes.has("bare_piling"),"only arrive at the wood")
	tap_mark(Vector2(485,217))
	check(g.notes.has("bare_piling") and not g.notes.has("mooring"),"touching both grooves still takes a hand")
	if index==0:await frame("touch")
	tap(KEY_ESCAPE);walk_time(.2)
	check(not t.swimming(g) and p.residents(g).is_empty(),"no stale pointer target on return")
	use(p.ID)
	check(not t.offered(g),"a return to the net does not spawn this fish again")
	tap(KEY_ESCAPE)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for i in 2:
		chapter_file=dest.path_join("trail-%d.cfg"%Time.get_ticks_usec())
		if i==0:sit()
		else:
			spawn();g.set_process(false)
			pick("水街片段")
			for j in 3:tap(KEY_DOWN)
			tap(KEY_F);tap(KEY_E);walk_time(.42)
			g.picture.switch(g,true)
		await free_one(i)
		g.hush();g.writer.poll(true);await create_timer(.25).timeout
		cleanup();await create_timer(.25).timeout
	print("FISH_TRAIL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
