extends "res://tests/sample_gallery_route.gd"

func wheel(direction:MouseButton)->void:
	var e:=InputEventMouseButton.new()
	e.button_index=direction;e.pressed=true;e.position=g.renderer.get_global_transform_with_canvas()*Vector2(159,270)
	root.push_input(e,true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("chapters-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");back_to_title();var main:=FileAccess.get_file_as_bytes(chapter_file)
	pick("水街片段")
	click(g.Samples.NEXT.get_center());check(g.focus==6,"turn a real page with the pointer")
	var box:Rect2=g.renderer.front_menu_box()
	check(g.renderer.front_row(box.get_center())==6,"second page points at the corresponding saved chapters")
	wheel(MOUSE_BUTTON_WHEEL_UP);check(g.focus==0,"wheel back to first page")
	tap(KEY_RIGHT);tap(KEY_DOWN);tap(KEY_LEFT);check(g.focus==1,"horizontal navigation preserves the position on a page")
	tap(KEY_DOWN);tap(KEY_DOWN)
	check(g.menu_items()[g.focus]=="接一家人回西渡","return ferry appears on the first page")
	await capture("水街片段的归船")
	click(g.Samples.START.get_center())
	check(g.room=="mill" and g.closest().get("id","")=="boatwoman","the saved chapter starts where Shen is ready to board")
	tap(KEY_E);pick("我来安排船上的座位")
	# Swap the father at the inner bench with the child at the bracing post.
	tap(KEY_RIGHT);tap(KEY_E);tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_E);tap(KEY_G);tap(KEY_ENTER)
	check(g.screen=="ferry_mooring" and g.mooring.homecoming,"the family story carries through the seating to the mooring line")
	for i in 4:tap(KEY_LEFT)
	for i in 2:tap(KEY_UP)
	tap(KEY_E);g._process(.72)
	for i in 6:
		if g.screen!="ferry_mooring":break
		key(KEY_E,true);g._process(.86);key(KEY_E,false);g._process(.8)
	g._process(4);finish_talk()
	check(g.room=="street" and g.world.get("moored_family",false),"reach the western quay within the chapter")
	back_to_title()
	pick("水街片段");click(box.get_center()+Vector2(0,box.size.y*2))
	check(g.closest().get("id","")=="scoop_post" and g.world.get("landing_in_net",false),"new net chapter starts close to the full hoop")
	tap(KEY_E);tap(KEY_E);haul_through_posts()
	check(g.world.lamp and g.world.get("landing_method","")=="scoop","haul the tray past the piles within its own chapter")
	tap(KEY_ESCAPE);back_to_title()
	pick("水街片段");pick("接一家人回西渡")
	check(g.room=="street" and g.world.get("moored_family",false),"return story resumes its completed rescue")
	back_to_title();check(FileAccess.get_file_as_bytes(chapter_file)==main,"main journey is byte-for-byte intact")
	g.writer.poll(true);cleanup();await create_timer(.3).timeout
	print("FERRY_CHAPTERS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
