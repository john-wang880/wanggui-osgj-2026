extends "res://tests/story_thread_route.gd"

var paints:=0

func book_painted()->void:
	paints+=1

func stroke(reverse:bool)->int:
	var a:=Vector2(695,259) if reverse else Vector2(243,259)
	var b:=Vector2(407,279) if reverse else Vector2(531,279)
	mouse(a,true)
	if graphics:
		await process_frame
		await RenderingServer.frame_post_draw
	paints=0
	for i in range(1,13):
		lead(a.lerp(b,i/12.))
		if graphics:
			await process_frame
			await RenderingServer.frame_post_draw
	var total:=paints
	check(g.journal_leaf.link.tip.distance_to(b)<1,"thread follows all the way to the last pointer event")
	await frame("back" if reverse else "out")
	return total

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("line-%d.cfg"%Time.get_ticks_usec())
	await prepare_pair()
	g.renderer.draw.connect(book_painted)
	var full:=await stroke(false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(Vector2(675,252),false)
	await frame("clear")
	check(not g.notes.has("two_empty_places"),"a cancelled line leaves no note")
	g.picture.switch(g,true)
	var small:=await stroke(true)
	mouse(Vector2(234,258),false)
	await frame("joined")
	check(g.notes.has("two_empty_places"),"complete a thread from the right on a smaller canvas")
	tap(KEY_TAB);walk_time(.2)
	await frame("street")
	if graphics:check(full==0 and small==0,"only the moving thread needs to be redrawn")
	g.picture.switch(g,true)
	g.renderer.draw.disconnect(book_painted)
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	print("THREAD_PAINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"pages":[full,small]}))
	quit(0 if failures.is_empty() else 1)
