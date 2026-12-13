extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("double-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);g._process(.1)
	var book=g.Samples
	pick("水街片段")
	g._process(.05);check(not g.dusk_lamp.visible,"title art leaves with the menu")
	tap(KEY_RIGHT);tap(KEY_RIGHT)
	for i in 3:tap(KEY_DOWN)
	var id:int=g.focus
	var main:String=book.slot(chapter_file,id)
	var extra:String=book.slot(chapter_file,id,true)
	check(book.SEEDS[id]=="carp_knot" and main!=extra and book.switch_label(g)=="漏网的鱼","one leaf, two saves")
	await frame("knot")
	click_book(book.EARLIER.get_center())
	check(book.title(g,id)=="漏网的鱼" and not book.can_replay(g),"a fresh cover")
	await frame("swimmer")
	click_book(book.IMAGE.get_center());walk_time(.3)
	var s=g.wayslip
	var fish=s.prints.fish
	check(fish.active and g.screen=="wayside_look" and g.save_path==extra and s.stage(g,"west")==1,"enter without awarding the other stamps")
	await frame("pool")
	for i in 3:
		click_book(fish.gap(i));walk_time(1.6)
	check(fish.done() and s.carp.remembers(g),"earn the string in the album")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);settle()
	check(s.carp.thread_visible(g,s) and not s.carp.found(g),"return to the correct rack")
	await frame("rack")
	tap(KEY_ESCAPE);pick(book.ALBUM)
	check(book.can_replay(g) and book.other(g,id) and g.focus==id,"come back to the swimmer")
	tap(KEY_F)
	check(not book.can_replay(g) and not book.other(g,id) and not book.has_slot(main),"knot save untouched")
	tap(KEY_F);tap(KEY_ENTER);settle()
	check(g.screen=="walk" and s.carp.remembers(g) and not fish.active,"resume the walk")
	tap(KEY_ESCAPE);pick(book.ALBUM);tap(KEY_R);walk_time(.25)
	check(g.sample_replay and fish.active and not s.carp.remembers(g),"replay from clean water")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick(book.CLOSE_REPLAY)
	tap(KEY_ENTER);settle()
	check(not g.sample_replay and g.screen=="walk" and s.carp.remembers(g),"replay did not change the sample")
	check(not book.has_slot(main) and not book.has_slot(chapter_file),"no main save created")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("SWIM_ALBUM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
