extends "res://tests/quay_creel_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("leaves-%d.cfg"%Time.get_ticks_usec())
	sit()
	var f=g.fishing
	var page=f.print_page
	tap(KEY_B)
	check(not page.active,"no blank book at first cast")
	for i in 3:
		await bring_in()
		var fresh:Dictionary=g.world.west_carp_live
		tap(KEY_B)
		hold(page.point(35),true);hold(page.point(0),false)
		tap(KEY_ESCAPE);tap(KEY_R)
		tap_mark(page.PRESS.get_center())
		check(page.active and page.fish==fresh and page.leaves.size()==i+1,"open on the newest catch")
		if i==0:
			tap(KEY_D);tap_mark(page.tab(1).get_center())
			check(page.fish==fresh,"blank tab stays blank")
			await frame("one")
		else:
			tap(KEY_A)
			check(page.fish.kind!=fresh.kind,"previous page")
			tap_mark(page.RIGHT.get_center())
			check(page.fish==fresh,"turn forward with mouse")
		tap(KEY_B)
		check(not page.active and f.phase==f.Phase.READY,"put the book away without casting")
	await frame("bank")
	var archive:Dictionary=g.world.fish_prints.duplicate(true)
	tap(KEY_B)
	for i in 3:
		tap_mark(page.tab(i).get_center())
		check(page.fish.kind==i and page.fish==archive[str(i)],"one complete print per back colour")
		await frame("tab%d"%i)
	tap(KEY_D)
	check(page.fish.kind==0,"turn the last page")
	tap_mark(page.BACK.get_center())
	check(archive==g.world.fish_prints and not g.world.has("west_carp_live"),"archive cannot change the river")
	tap_mark(f.school());tap(KEY_B)
	check(not page.active and f.phase==f.Phase.FLIGHT,"no browsing mid-cast")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CARP_LEAVES ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
