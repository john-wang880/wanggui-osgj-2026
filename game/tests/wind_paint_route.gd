extends "res://tests/kite_leaf_route.gd"

var paints:=0

func book_painted()->void:
	paints+=1

func watch(frames:int)->int:
	if graphics:
		await process_frame
		await RenderingServer.frame_post_draw
	paints=0
	for i in frames:
		fly(.05)
		if graphics:
			await process_frame
			await RenderingServer.frame_post_draw
	return paints

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ink-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("放飞纸燕");settle();fly(.8)
	var k=g.kite
	var p:Vector2=k.on_screen(g)
	mouse(p,true);lead(p+Vector2(130,-100));fly(1.6)
	lead(p+Vector2(122,94));fly(1.6);mouse(p,false);fly(.3)
	tap(KEY_TAB);fly(.2)
	var wind=g.journal_leaf.wind
	check(wind.entry(g),"start from the real page")
	g.renderer.draw.connect(book_painted)
	var before:=await watch(6)
	tap(KEY_L)
	var playing:=await watch(26)
	await frame("sky")
	check(wind.age>1.2 and wind.age<1.5,"the kite has lifted")
	tap(KEY_S);fly(.14)
	await frame("other")
	check(wind.age<0.,"turning to the next page clears the picture")
	tap(KEY_W);fly(.14);g.picture.switch(g,true)
	click_book(g.journal_leaf.PICTURE.get_center())
	var compact:=await watch(24)
	await frame("small")
	fly(2.3)
	var after:=await watch(6)
	await frame("quiet")
	check(wind.age<0.,"replay retires at the end")
	if graphics:
		check(before==0 and after==0,"idle pages stay still")
		check(playing==0 and compact==0,"do not typeset every page on every frame of flight")
	g.picture.switch(g,true);g.renderer.draw.disconnect(book_painted)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("WIND_PAINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"draws":[before,playing,compact,after]}))
	quit(0 if failures.is_empty() else 1)
