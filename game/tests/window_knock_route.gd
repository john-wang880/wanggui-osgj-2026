extends "res://tests/hand_to_person_route.gd"

func time_taps(key_:Key,near:float,far:float)->void:
	tap(key_);flow(near);tap(key_);flow(far);tap(key_)

func go_to_pile()->void:
	approach("plank");tap(KEY_R);check(g.screen=="bridge_trial","walk up to the east post and look under the bridge")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("tea-knock-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("tea");question_at("teaman","问桥东的响声")
	g._process(.5)
	var n=g.window_knock
	var phrases:Array[Rect2]=n.boxes(g.renderer,g)
	check(phrases.size()>0 and n.original(g),"the tea witness can be asked about the exact sentence he just spoke")
	if phrases.is_empty():quit(1);return
	click_book(phrases[0].get_center());check(g.screen=="window_knock","click the original words and sit at the tea counter")
	click_book(Vector2(55,340));tap(KEY_SPACE);tap(KEY_SPACE)
	check(n.taps.size()==1 and not n.agreed(g),"off-target clicks and keyboard bounce do not form a signal")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);flow(2.);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(n.taps.is_empty() and not n.agreed(g),"losing focus cancels a partly played phrase")
	click_book(n.WOOD.get_center());flow(.25);click_book(n.WOOD.get_center());flow(.78);click_book(n.WOOD.get_center())
	check(n.agreed(g) and g.notes.has("window_pact") and n.state(g).gaps[1]>n.state(g).gaps[0]*2,"the promise uses the intervals the player actually chose")
	await capture("茶柜前约三下敲声")
	flow(1.5);var original:Array=n.state(g).gaps.duplicate()
	tap(KEY_R);tap(KEY_SPACE);flow(.4);tap(KEY_SPACE);tap(KEY_ESCAPE)
	await reenter();n=g.window_knock
	check(n.state(g).gaps==original,"an unfinished replacement leaves the saved agreement intact")
	use("exit");go_to_pile();flow(4.4)
	check(not g.notes.has("window_answer") and not n.state(g).has("last"),"the pre-existing water knocks do not count as the player's taps")
	tap(KEY_Z);flow(.7);tap(KEY_Z);flow(.23);tap(KEY_Z);flow(1.)
	check(n.state(g).has("last") and not n.state(g).heard and not g.notes.has("window_answer"),"three knocks with the pauses reversed produce no reply")
	tap(KEY_ESCAPE);use("tea");question_at("teaman","问茶伯刚才从桥脚听见什么")
	check(g.screen=="talk" and str(g.lines).contains("后两下挨得紧") and not g.notes.has("window_heard"),"at the shop the listener describes the mismatched rhythm he actually heard")
	finish_talk();use("exit");go_to_pile();tap(KEY_C);flow(1.6)
	check(not n.state(g).heard,"replaying a reminder is not a strike on the post")
	var spot:Vector2=n.PILE.get_center()
	click_book(spot);flow(.29);click_book(spot);flow(.88);click_book(spot)
	check(n.state(g).heard and not g.notes.has("window_answer"),"the tea room recognizes a slightly slower performance before answering across the water")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);flow(1.5)
	check(not g.notes.has("window_answer"),"the answer does not play while the window lacks focus")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);flow(.62)
	check(g.notes.has("window_answer") and n.ring>0,"the porcelain reply really arrives after the last knock")
	await capture("茶铺的盏盖从桥那头应了一声")
	tap(KEY_ESCAPE);await reenter();use("tea");question_at("teaman","问茶伯刚才从桥脚听见什么")
	check(g.screen=="talk" and str(g.lines).contains("前两下挨得近") and str(g.lines).contains("没看见") and g.notes.has("window_heard"),"return for a witness report that distinguishes hearing from seeing")
	finish_talk();question_at("teaman","问桥东的响声");tap(KEY_F)
	check(g.screen=="window_knock","the keyboard can follow the same line of testimony")
	tap(KEY_R);time_taps(KEY_SPACE,.78,.27)
	check(g.window_knock.state(g).gaps[0]>g.window_knock.state(g).gaps[1]*2 and not g.window_knock.state(g).get("heard",false),"a genuinely new agreement needs its own matching answer")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("WINDOW_KNOCK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
