extends "res://tests/pear_bank_route.gd"

func carry_home()->void:
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");settle()
	var dip=g.wayslip.prints.pear
	approach(dip.JAR);tap(KEY_E)
	check(g.screen=="pear_bank","open from the street")
	if not failures.is_empty():return
	g.folded_note="night"
	tap(KEY_F)
	check(not g.notes.has(dip.NOTE),"no blank page")
	for pos in [313,708,486]:
		click_book(Vector2(pos,208))
		walk_time(3.55)
	tap(KEY_F);walk_time(1.)
	for i in 16:
		if dip.current.home==3:break
		tap(KEY_SPACE);walk_time(.67)
	walk_time(3.)
	check(dip.current.home==3 and not g.notes.has(dip.NOTE),"keeping the page is a choice")
	await frame("decision")
	click_book(dip.Current.KEEP.get_center())
	check(g.screen=="journal" and g.current_note()==dip.NOTE and not dip.active,"turn directly to the three flowers")
	check(g.notes.count(dip.NOTE)==1 and g.folded_note=="night","do not displace the earlier fold")
	await frame("book")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("clip-%d.cfg"%Time.get_ticks_usec())
	await carry_home()
	if not failures.is_empty():quit(1);return
	tap(KEY_TAB)
	check(g.screen=="walk" and not g.wayslip.has_paper(g),"the walk resumes with no route drawing")
	await reenter();g.set_process(false)
	var dip=g.wayslip.prints.pear
	check(g.notes.count(dip.NOTE)==1,"saved after leaving the water")
	walk(Vector2(349,563));settle()
	select_note(dip.NOTE)
	tap(KEY_E);walk_time(.25)
	check(g.screen=="walk" and g.guide_target=="west" and g.guided_spot().get("id")==dip.JAR,"return to the painted jar")
	await frame("pin")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEAR_FOLD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
