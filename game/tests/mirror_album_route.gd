extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("arch-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);g._process(.12)
	var book=g.Samples
	pick("水街片段");g._process(.08)
	tap(KEY_RIGHT);tap(KEY_RIGHT)
	for i in 3:tap(KEY_DOWN)
	var fish:int=g.focus
	tap(KEY_F);tap(KEY_DOWN)
	var id:int=g.focus
	var main:String=book.slot(chapter_file,id)
	var mirror:String=book.slot(chapter_file,id,true)
	check(book.SEEDS[id]=="tea_moon" and main!=mirror and book.other(g,fish),"fish and bridge keep independent covers")
	await frame("sieve")
	click_book(book.EARLIER.get_center())
	check(book.title(g,id)=="桥上两个人" and book.switch_label(g)=="换到竹筛抱月" and not book.can_replay(g),"the reverse is a new story")
	await frame("bridge")
	click_book(book.IMAGE.get_center());settle()
	var s=g.wayslip
	var b=s.prints.bridge
	check(b.active and g.save_path==mirror and s.stage(g,"east")==1 and not s.prints.fish.active,"the single bridge seal")
	await frame("river")
	for i in [2,0,3,1]:
		click_book(b.mirror(b.STONES[i]));walk_time(.18)
	walk_time(1.25);click_book(b.mirror(b.PAIR));walk_time(1.34)
	check(b.called,"hear the memory")
	await frame("two")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);settle()
	check(g.screen=="walk" and g.room=="street" and s.current(g)==4,"the kettle still needs to be found")
	await frame("street")
	tap(KEY_ESCAPE);pick(book.ALBUM)
	check(g.focus==id and book.other(g,id) and book.can_replay(g),"continue at the bridge")
	tap(KEY_F)
	check(not book.has_slot(main) and not book.can_replay(g),"the sieve did not acquire a save")
	tap(KEY_F);tap(KEY_R);settle()
	check(g.sample_replay and b.active and b.lit==0,"a fresh replay")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick(book.CLOSE_REPLAY)
	tap(KEY_ENTER);settle()
	check(not g.sample_replay and g.screen=="walk" and not b.active and not book.has_slot(chapter_file),"restore only the walking sample")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("MIRROR_ALBUM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
