extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("thread-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);choose_at("mother","请娘画一张去西渡的路笺")
	use("exit");settle()
	var s=g.wayslip
	var c=s.carp
	var fish=s.prints.fish
	drop_on(0);tap(KEY_COMMA);tap(KEY_F)
	click_book(fish.gap(0));walk_time(1.5)
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	check(not c.remembers(g) and not c.thread_visible(g,s),"partial memory leaves the rack alone")
	tap(KEY_COMMA);tap(KEY_F)
	for i in 3:
		click_book(fish.gap(i));walk_time(1.5)
	check(fish.done() and c.remembers(g) and not c.found(g),"clue but no free bookmark")
	tap(KEY_ESCAPE)
	await frame("paper")
	tap(KEY_ESCAPE);walk_time(3.)
	check(s.stage(g,"west")==1 and c.thread_visible(g,s),"the thread on the real rack")
	await frame("rack")
	click_book(g.bank_hook.canvas(g,c.THREAD_TIP))
	check(g.scene_walk.to_secret,"the visible fish leads to the net")
	tap(KEY_P)
	check(not g.scene_walk.to_secret and not c.thread_visible(g,s),"folding cancels and hides the fish")
	await reenter();g.set_process(false)
	s=g.wayslip;c=s.carp
	tap(KEY_P);settle()
	check(c.thread_visible(g,s) and not c.unlocked(g),"only the clue persists")
	tap(KEY_C);walk_time(3.)
	check(g.screen=="fish_knot" and c.near(g),"take the same path with the keyboard")
	await frame("knot")
	for code in [KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]:tap(code)
	check(g.notes.count(c.NOTE)==1 and not g.notes.has("walked_west_slip"),"earn the bookmark alone")
	await frame("reward")
	tap(KEY_ESCAPE);settle()
	check(g.screen=="walk" and not c.thread_visible(g,s) and s.current(g)==1,"the flower jar is still the next drawing")
	await frame("jar")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("MEMORY_CARP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
