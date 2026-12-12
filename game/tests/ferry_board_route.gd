extends "res://tests/route.gd"

func save_sample(name:String)->void:
	g.persist()
	g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,dest.path_join(name+".cfg"))==OK,"saved actual walking position "+name)

func close_game()->void:
	g.hush()
	await create_timer(.12).timeout
	cleanup()
	await create_timer(.12).timeout

func wait_at_dock()->void:
	for frame in 30:
		g._process(.2)
		if g.told.has("ferry_answer"):return

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ferry-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");save_sample("出门望西渡")
	# The flat skipping stones are now closer to the old approach point.
	approach("ferry_board")
	check(g.closest().get("id","")=="ferry_board","the sign is reachable from the street door")
	tap(KEY_R)
	check(g.screen=="talk" and g.lines[0].contains("南阶"),"read the landing direction on the sign")
	tap(KEY_ESCAPE)
	await capture("01_柳桥西口的招船板")
	tap(KEY_E)
	check(g.screen=="walk" and g.world.get("ferry_board_up",false),"raise the paddle without leaving the street")
	await capture("02_把白布面竖过石栏")
	check(not g.told.has("ferry_answer"),"the boatwoman waits for the player to reach the landing")
	tap(KEY_E);check(not g.world.has("ferry_board_up"),"paddle can be lowered immediately")
	walk(Vector2(497,557))
	g._process(.2)
	check(not g.told.has("ferry_answer"),"an ordinary visit does not claim a response to the paddle")
	approach("ferry_board");tap(KEY_E)
	walk(Vector2(747,516))
	for frame in 23:g._process(.2)
	check(not g.told.has("ferry_answer") and not g.world.lamp,"crossing instead leaves the signal unanswered")
	save_sample("桥头已竖牌")
	await close_game();spawn();tap(KEY_ENTER)
	check(g.world.get("ferry_board_up",false) and not g.told.has("ferry_answer"),"raised paddle survives a detour and reload")
	walk(Vector2(498,552));wait_at_dock()
	check(g.greeting.speaker=="boatwoman" and g.greeting.words.contains("白牌") and g.screen=="walk","arriving at the lower turn gets a reply in the scene")
	check(g.told.has("ferry_answer") and not g.world.lamp and not g.world.identified and not g.notes.has("report"),"reply points to a place without solving the mystery")
	await capture("03_沈娘在南阶招呼")
	g.writer.poll(true);await close_game();spawn();tap(KEY_ENTER)
	g._process(.3)
	check(g.told.has("ferry_answer") and not g.greeting.words.contains("白牌"),"acknowledgement is remembered after reloading")
	approach("ferry_board");tap(KEY_E)
	check(not g.world.has("ferry_board_up") and g.told.has("ferry_answer"),"lower the physical signal while retaining the conversation")
	chapter_file=dest.path_join("unused-%d.cfg"%Time.get_ticks_usec())
	await close_game();spawn();tap(KEY_ENTER);use("exit");approach("lamp");tap(KEY_R)
	check(g.landing.method=="look" and g.screen=="landing_lamp" and not g.told.has("ferry_answer"),"walk directly to the lamp and inspect it without raising a sign")
	await close_game()
	print("FERRY_BOARD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters)}))
	quit(0 if failures.is_empty() else 1)
