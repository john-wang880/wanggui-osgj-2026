extends "res://tests/west_pointer_route.gd"

func wait_water(seconds:float)->void:
	for i in ceili(seconds*40):g._process(.025)

func fish_from_rod()->void:
	approach("fishing_rod");tap(KEY_E)
	check(g.screen=="quay_fishing","enter beside the west ferry on foot")

func wait_for_bite()->void:
	var f=g.fishing
	for i in 160:
		if f.phase==f.Phase.BITE:break
		g._process(.025)
	check(f.phase==f.Phase.BITE,"read the fully submerged float")

func play_fish()->void:
	var f=g.fishing
	mouse(f.HAND.get_center(),true)
	var down:=true
	for i in 550:
		if f.phase!=f.Phase.PLAYING:break
		var want:bool=not f.running()
		if want!=down:mouse(f.HAND.get_center(),want);down=want
		g._process(.025)
	mouse(f.HAND.get_center(),false)
	check(f.phase==f.Phase.LANDED and g.world.get("quay_carp_landed",false),"give slack through runs, draw in a live fish")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("west-fish-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit")
	approach("fishing_rod");wait_water(.6);point_world(g.fishing.FOOT+Vector2(14,-4))
	check(g.screen=="quay_fishing","click the painted rod on the promenade to sit on the steps")
	var f=g.fishing
	await capture("在西渡找鱼星")
	click_book(Vector2(110,225));wait_water(4.5)
	check(f.phase==f.Phase.READY and not g.notes.has("quay_carp"),"a cast away from the bubbles finds no fish")
	click_book(f.school());wait_water(1.85);tap(KEY_E)
	check(f.phase==f.Phase.READY and f.words.contains("红尖"),"pulling on the first nibble misses")
	tap(KEY_E);wait_for_bite();key(KEY_E,true);wait_water(2.4);key(KEY_E,false)
	check(f.phase==f.Phase.READY and f.words.contains("脱"),"pulling continually through the run loses the carp")
	click_book(f.school());wait_for_bite()
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var at:float=f.age;wait_water(2)
	check(f.resting and f.age==at,"tabbing away pauses a live bite")
	tap(KEY_E);check(not f.resting and f.phase==f.Phase.BITE,"regain focus before taking the fish")
	play_fish();await capture("一尾银鲫到了脚边")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.3).timeout
	cleanup();spawn();tap(KEY_ENTER);fish_from_rod();f=g.fishing
	check(f.phase==f.Phase.LANDED,"the landed fish awaits a decision after loading")
	click_book(f.RELEASE.get_center());check(not g.world.has("quay_carp_basket") and not g.world.has("quay_carp_landed"),"release the live fish")
	click_book(f.school());wait_for_bite();play_fish();tap(KEY_E)
	check(g.world.get("quay_carp_basket",false) and g.notes.count("quay_carp")==1,"keep one in the creel and record one account")
	click_book(f.school());wait_for_bite();play_fish();tap(KEY_E)
	check(f.phase==f.Phase.LANDED and f.words.contains("已经"),"a second fish will not fit")
	tap(KEY_R);tap(KEY_ESCAPE);tap(KEY_Q);pick("盛银鲫的鱼篓")
	check(g.active=="carp","equip the kept fish basket from the ordinary inventory")
	approach("lamp");check(g.closest().id=="lamp","the neighboring main-story landing still works")
	g.hush();g.writer.poll(true);await create_timer(.30).timeout;cleanup();await create_timer(.3).timeout
	print("QUAY_FISHING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
