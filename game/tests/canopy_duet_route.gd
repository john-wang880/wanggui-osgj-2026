extends "res://tests/swallow_ring_route.gd"

func visit_steps()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tug-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");tap(KEY_F);tap(KEY_E)
	for i in 3:tap(KEY_F)
	tap(KEY_T)
	follow_leg("north_w");follow_leg("home")
	approach("exit");tap(KEY_R);tap(KEY_B)
	var d=g.door_wedge
	var tug=d.silk.tug
	var s=g.wayslip
	var canopy=s.canopy
	tap(KEY_T)
	check(g.screen=="door_wedge","no rain route without the song")
	tap(KEY_U);walk_time(.4)
	tap(KEY_C);walk_time(.5);tap(KEY_C);walk_time(.6)
	check(g.notes.has(tug.duet.NOTE) and not s.has_paper(g),"answer the two knocks without a paper route")
	await capture("knocks")
	tap(KEY_T)
	check(g.room=="home" and g.screen=="walk" and g.guide_target=="west","select the old skiff on purpose")
	await capture("route")
	if g.closest().get("id","")!="exit":
		tap(KEY_O);walk_time(.3)
	tap(KEY_E);walk_time(.4)
	check(g.room=="street" and g.mother_walk.hand.joined(g),"walk out side by side")
	tap(KEY_O)
	for i in 650:
		g._physics_process(1./60.);g._process(1./60.)
		if g.scene_walk.pin_id=="":break
	walk_time(3.6)
	check(canopy.available(g,s) and not s.has_paper(g) and not g.world.hook,"reach the sound without receiving the paper or a hook")
	await capture("step")
	click_book(g.bank_hook.canvas(g,canopy.ROOF))
	walk_time(2.1)
	check(canopy.beat==1,"knock on the real roof and wait")
	await capture("one")
	key(KEY_M,true);walk_time(.45)
	check(canopy.beat==0 and not canopy.available(g,s),"reading the town map stops the answer")
	key(KEY_M,false);walk_time(.45)
	tap(KEY_C);walk_time(.3);tap(KEY_C);walk_time(.4)
	check(canopy.beat==2 and not g.world.hook and not g.world.lamp,"the two rings travel")
	await capture("two")
	walk_time(.9)
	check(canopy.beat==3 and not g.world.hook and not g.world.lamp,"noise points to the tray without taking a tool")
	await capture("answer")
	click_book(canopy.tag(g).get_center());walk_time(6.)
	check(g.screen=="bank_hook" and g.world.hook and not g.world.lamp,"take a hook and free the tray by hand")
	await capture("hook")

func run()->void:
	await visit_steps()
	var d=g.door_wedge
	var tug=d.silk.tug
	var s=g.wayslip
	tap(KEY_ESCAPE)
	use("home");approach("exit");tap(KEY_R)
	check(g.screen=="door_wedge" and d.silk.tied(g),"come back to play with the knocker")
	tap(KEY_U);walk_time(.35);tap(KEY_C);walk_time(.35);tap(KEY_C);walk_time(.35)
	check(tug.duet.can_listen(g,d),"an unclaimed lamp can be found again")
	g.world.wayside_slips={"route":"east","east":1,"open":true}
	click_book(tug.duet.WEST.get_center())
	check(g.guide_target=="west" and not s.opened(g) and s.stage(g,"east")==1,"tuck the other sketch without changing its seals")
	tap(KEY_P)
	check(s.opened(g) and s.stage(g,"east")==1,"can still read the stored sketch")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.3).timeout
	print("CANOPY_DUET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
