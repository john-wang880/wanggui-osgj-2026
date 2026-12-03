extends "res://tests/notebook_route.gd"

const BOOK:="tide_print"
const SHOP:="tide_shop_print"

func cabinet() -> Dictionary:
	return g.rubbing.saved(g.world,SHOP)

func bag() -> Dictionary:
	return g.rubbing.saved(g.world,BOOK)

func reopen_shop_save(path:String)->void:
	g.persist();g.writer.poll(true);g.hush()
	await create_timer(.3).timeout
	cleanup();chapter_file=path;spawn();tap(KEY_ENTER)

func make_print(level:int,strokes:Array,expected:Dictionary)->void:
	approach("gauge");tap(KEY_E)
	pick("贴纸拓下水尺")
	check(g.screen=="rubbing" and g.rubbing.phase=="align","water gauge opens the paper alignment view")
	for i in level:tap(KEY_S)
	tap(KEY_E)
	for code in strokes:tap(code)
	tap(KEY_E)
	check(g.rubbing.phase=="lift" and g.rubbing.mask==expected.mask,"inspect the actual rubbed bands before keeping the sheet")
	tap(KEY_E)
	check(g.screen=="walk" and bag()==expected and g.notes.count(BOOK)==1,"one notebook entry and exact handmade print")

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tide-shop-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	use("exit");use("south_w")
	check(g.room=="market" and cabinet().is_empty() and bag().is_empty(),"legacy world starts with no stored prints")
	g.persist();g.writer.poll(true)
	var old:=ConfigFile.new()
	check(old.load(chapter_file)==OK,"read a version-one save")
	var snapshot:Dictionary=old.get_value("episode","data")
	check(snapshot.version==1 and not snapshot.world.has(BOOK) and not snapshot.world.has(SHOP),"legacy save omits both print fields")
	await reopen_shop_save(chapter_file)
	var first:={"slot":1,"mask":28}
	var second:={"slot":2,"mask":56}
	make_print(1,[KEY_A,KEY_D,KEY_D],first)
	use("north_e");use("tea")
	approach("teaman");tap(KEY_E)
	check(g.menu_items().has("摊开水尺拓片") and not g.menu_items().has("把拓片夹在茶柜边"),"tea keeper first needs to see the actual print")
	pick("摊开水尺拓片")
	check(g.told.has("saw_tide_print") and bag()==first and cabinet().is_empty(),"showing a print changes no ownership")
	choose_at("teaman","把拓片夹在茶柜边")
	check(bag().is_empty() and cabinet()==first and g.local_spots.has("tea_paper"),"only the hanging sheet remains")
	g.persist();g.writer.poll(true)
	var pinned_only:=dest.path_join("tide-on-counter-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(chapter_file,pinned_only)==OK,"preserve the genuine single-print counter save")
	use("exit")
	select_note(BOOK);tap(KEY_E)
	check(g.guide_note==BOOK and g.guide_target=="tea" and g.route_name()=="茶柜木夹" and g.guided_spot().id=="tea","notebook guides from the street to the displayed print")
	use("tea")
	check(g.guided_spot().get("id","")=="tea_paper","inside the room the exact wooden clip is the destination")
	await reopen_shop_save(chapter_file)
	check(g.told.has("saw_tide_print") and bag().is_empty() and cabinet()==first and g.guide_note==BOOK and g.local_spots.has("tea_paper"),"reload preserves the one print and exact revisit")
	approach("tea_paper");tap(KEY_E)
	check(g.menu_items()[0]=="看柜边这张拓片","inspect action appears on the physical clip")
	check(not g.menu_items().has("把两张拓片并排看"),"a single sheet cannot be compared")
	tap(KEY_E)
	check(g.screen=="talk" and not g.lines.is_empty() and g.lines[0]==g.rubbing.describe(1,28),"inspecting the mounted sheet describes the original ink marks")
	finish_talk()
	choose_at("tea_paper","把拓片收回手记")
	check(bag()==first and cabinet().is_empty() and not g.local_spots.has("tea_paper"),"taking the sheet removes the displayed copy")
	choose_at("teaman","把拓片夹在茶柜边")
	use("exit");use("south_e")
	make_print(2,[KEY_D,KEY_D],second)
	check(cabinet()==first and bag()==second,"making a second distinct sheet leaves the first on the counter")
	use("north_e");use("tea")
	choose_at("tea_paper","把两张拓片并排看")
	check(g.screen=="compare_rubbings" and cabinet()==first and bag()==second,"comparison opens with the two original sheets")
	await capture("tea-counter-rubbings")
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and cabinet()==first and bag()==second,"putting the two sheets away preserves ownership")
	choose_at("teaman","与柜边那张换一换")
	check(cabinet()==second and bag()==first,"keeper exchanges the exact slot and rubbing bands")
	await reopen_shop_save(chapter_file)
	check(cabinet()==second and bag()==first,"two distinct sheets survive a restart")
	choose_at("tea_paper","把两张拓片并排看")
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.position=g.renderer.get_global_transform_with_canvas()*g.rubbing.Art.CLOSE_COMPARISON.get_center()
	click.pressed=true
	root.push_input(click,true)
	click.pressed=false
	root.push_input(click,true)
	check(g.screen=="walk" and cabinet()==second and bag()==first,"mouse closes the comparison after reloading exchanged sheets")
	choose_at("tea_paper","用手记里的拓片来换")
	check(cabinet()==first and bag()==second,"counter can exchange the two originals back")
	await reopen_shop_save(pinned_only)
	choose_at("teaman","请茶伯到后渠扶绳")
	check(g.board.helping(g.world) and not g.local_spots.teaman.person,"tea keeper has left for the canal")
	await reopen_shop_save(chapter_file)
	choose_at("tea_paper","把拓片收回手记")
	check(bag()==first and cabinet().is_empty() and not g.local_spots.has("tea_paper") and g.notes.count(BOOK)==1,"the unattended counter returns its single sheet")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.25).timeout
	print("TIDE_SHOP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters),"first":first,"second":second}))
	quit(0 if failures.is_empty() else 1)
