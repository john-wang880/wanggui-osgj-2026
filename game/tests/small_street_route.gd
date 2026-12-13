extends "res://tests/slow_street_route.gd"

# Compare like for like at the real viewport size. The scene position
# stays fixed while the same fixtures move between render targets.
func test_sheet(label_:String,spot:Vector2)->void:
	var view=g.scene_view
	var sheet=view.street_print
	g.enter("street",spot,1)
	g._process(.016)
	g.cam=g.camera_target();view.sync()
	var full:=await paint(label_+"-full")
	g.picture.switch(g,true)
	view.sync(.016)
	var live:=await paint(label_+"-live")
	check(not sheet.page,"light hardware should still get the live scene on fast frames")
	for i in 5:view.sync(.15)
	g.minimap.sync()
	var cached:=await paint(label_+"-cached")
	var small:Vector2i=sheet.page.size
	var at:Vector2=g.hero
	var parent=view.fixtures.get_parent()
	g.picture.switch(g,true)
	view.sync(.016)
	var clear:=await paint(label_+"-clear")
	var large:Vector2i=sheet.page.size
	g.picture.switch(g,true);view.sync(.016)
	await paint(label_+"-again")
	trace.append([label_,small,large,full,live,cached,clear])
	check(g.hero==at and view.fixtures.get_parent()==parent,"resizing keeps the player and art in place")
	check(large==sheet.SHEET and small==sheet.page.size,"returning to a picture size restores its resolution")
	check(small==Vector2i(1536,720) and small*4==large*3,"match world pixels with square texels in compact mode")
	if graphics:check(cached+100<live and clear+100<full,"either resolution still batches the fixtures")
	g.enter("tea",g.Map.SPAWN.tea,0);g._process(.016)
	check(not sheet.page,"release the smaller target indoors")
	g.picture.switch(g,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("small-sheet-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	for i in 3:await process_frame
	var speed:=Engine.time_scale
	if graphics:Engine.time_scale=0.
	g.begin(true)
	await test_sheet("bridge",Vector2(685,518))
	await test_sheet("door",Vector2(327,436))
	await test_sheet("tea",Vector2(1248,483))
	Engine.time_scale=speed
	g.hush();g.writer.poll(true);g.queue_free();await create_timer(.22).timeout
	print("SMALL_STREET ",JSON.stringify({"calls":trace,"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
