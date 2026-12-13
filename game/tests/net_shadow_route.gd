extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("shadow-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);choose_at("mother","请娘画一张去西渡的路笺")
	use("exit");settle()
	var s=g.wayslip
	var p=s.prints
	var f=p.fish
	drop_on(0);tap(KEY_COMMA);settle()
	var steps:Vector2=g.hero
	await frame("paper")
	click_book(Vector2(485,219))
	check(f.active and p.leaf==0,"enter the memory by its picture")
	await frame("start")
	tap(KEY_SPACE);walk_time(1.5)
	check(f.net==0 and f.misses==1 and f.width(0)>f.HALF[0],"the rope gives after a miss")
	await frame("loose")
	tap(KEY_ESCAPE)
	check(not f.active and p.leaf==0,"escape to the same paper")
	tap(KEY_F)
	key(KEY_UP,true);walk_time(.34)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	key(KEY_UP,false)
	var before:Vector2=f.at
	walk_time(1.)
	check(f.paused and not f.north and f.at==before,"focus loss rests both fish and movement")
	tap(KEY_SPACE);walk_time(.4)
	check(not f.paused and not f.dash,"wake without dashing")
	tap(KEY_SPACE);walk_time(.24)
	await frame("push")
	walk_time(1.)
	check(f.net==1 and not f.dash,"keyboard clears first opening")
	await frame("second")
	click_book(Vector2(514,106));walk_time(1.7)
	check(f.net==1 and f.misses==1,"one miss leaves the previous net cleared")
	for i in [1,2]:
		click_book(f.gap(i))
		for j in 7:g._process(.26)
		check(f.net==i+1,"cross a moving opening in long frames")
		await frame("gate%d"%i)
	walk_time(2.)
	check(f.done() and s.stage(g,"west")==1 and steps==g.hero,"fish never moves the hero or claims another seal")
	await frame("meet")
	click_book(f.AGAIN.get_center())
	check(f.net==0 and f.active,"replay")
	click_book(f.BACK.get_center())
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and not f.active,"return to the walk")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("NET_SHADOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
