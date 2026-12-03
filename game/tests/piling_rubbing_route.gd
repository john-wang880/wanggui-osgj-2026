extends "res://tests/witness_chart_route.gd"

func motion(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(e,true)

func rub(i:int,a:float,b:float)->void:
	var page=g.piling
	mouse(Vector2(a,page.groove(i,a)),true)
	for index in range(1,7):
		var x:=lerpf(a,b,index/6.0)
		motion(Vector2(x,page.groove(i,x)))
	mouse(Vector2(b,page.groove(i,b)),false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("charcoal-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");approach("witness_post");tap(KEY_E)
	check(g.screen=="piling_rubbing" and not g.notes.has("bare_piling"),"looking closely is distinct from feeling the groove")
	var page=g.piling
	await capture("石阶上未系缆的老桩")
	click_book(Vector2(460,260));check(not g.notes.has("bare_piling"),"plain grain has no rope impression")
	click_book(Vector2(470,216));check(g.notes.has("bare_piling") and not page.mounted,"feel a lip with an empty hand")
	mouse(page.FOLDED.get_center(),true);motion(Vector2(35,220));mouse(Vector2(35,220),false)
	check(not page.mounted,"paper dropped over water goes back in hand")
	mouse(page.FOLDED.get_center(),true);motion(page.SHEET.get_center());mouse(page.SHEET.get_center(),false)
	check(page.mounted and not page.ready(g),"attach a clean sheet to the timber")
	rub(0,290,450);var partial:Array=page.masks(g).duplicate()
	check(partial[0]>0 and partial[0]!=page.FULL and partial[1]==0,"charcoal takes just the rubbed part of this line")
	tap(KEY_E);check(not page.lifted and not g.notes.has("piling_print"),"a broken rubbing stays on the wood")
	tap(KEY_ESCAPE);await reenter();approach("witness_post");tap(KEY_E);page=g.piling
	check(page.mounted and page.masks(g)==partial,"the same half-finished sheet survives a normal save and restart")
	rub(0,452,655);rub(1,653,482)
	await capture("桩上用炭擦出一宽一细的缆印")
	tap(KEY_DOWN);key(KEY_A,true)
	for i in 110:g._process(.016)
	key(KEY_A,false)
	check(page.ready(g) and not g.notes.has("piling_print"),"a held key completes the other half; the paper is still on the post")
	click_book(page.ACTION.get_center())
	check(g.screen=="piling_rubbing" and page.lifted and g.notes.has("piling_print"),"lift the actual finished physical impression")
	await capture("揭下两道留白的船缆拓片")
	tap(KEY_E);tap(KEY_TAB);check(g.current_note()=="piling_print","the physical rubbing is on the newest journal page")
	click_book(g.testimony.BOOK.get_center());check(g.screen=="piling_rubbing" and page.lifted,"read the original impression from the pocket")
	tap(KEY_ESCAPE);check(g.screen=="journal","close onto the same notebook page");tap(KEY_ESCAPE)
	question_at("boatwoman","把桩上的缆痕拓片给沈娘看")
	check(g.notes.has("piling_reader") and g.speaker=="沈娘" and g.lines[0].contains("小划子") and g.lines[1].contains("粗缆"),"the woman identifies the thin tether and her neighbour's heavy line")
	finish_talk();await reenter();check(g.notes.has("piling_reader") and page.ready(g),"the firsthand paper and the witness's identification persist")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("PILING_RUBBING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
