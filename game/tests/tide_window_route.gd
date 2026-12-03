extends "res://tests/tide_shop_route.gd"

func pointer(at:Vector2,button:bool,down:bool) -> void:
	var event:InputEventMouse
	if button:
		var click:=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.pressed=down
		event=click
	else:
		event=InputEventMouseMotion.new()
	event.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(event,true)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tea-window-%d.cfg"%Time.get_ticks_usec())
	var sample:=ProjectSettings.globalize_path("res://").path_join("../release/samples/tea_prints.cfg").simplify_path()
	check(DirAccess.copy_absolute(sample,chapter_file)==OK,"load the public tea counter sample")
	spawn();tap(KEY_ENTER)
	var window=g.tide_window
	choose_at("tea_paper","把两张拓片并排看")
	click_book(window.ENTER.get_center())
	check(g.screen=="tide_window","open the window from the counter by mouse")
	tap(KEY_E)
	check(not window.pinned and g.rubbing.tide_letter(g.world).is_empty(),"offset sheets do not create a copy")
	await capture("窗前尚有两道泥线")
	var goal:Vector2=window.sheet(bag()).get_center()
	var start:Vector2=goal+window.displacement
	pointer(start,true,true);pointer(goal,false,true);pointer(goal,true,false)
	check(not window.dragging and window.displacement.length()<2,"drag maintains the point under the finger")
	click_book(window.PIN.get_center())
	check(window.pinned and g.rubbing.matches_letter(g.world),"pin the real overlapping marks and keep a readable letter")
	await capture("临窗叠拓")
	tap(KEY_E);tap(KEY_E)
	await reopen_shop_save(chapter_file)
	check(g.rubbing.matches_letter(g.world) and g.notes.count("tide_letter")==1,"the paired rubbings survive restart")
	choose_at("tea_paper","把两张拓片并排看");tap(KEY_F)
	for i in 11:tap(KEY_LEFT)
	for i in 4:tap(KEY_DOWN)
	tap(KEY_ENTER)
	check(window!=g.tide_window and g.tide_window.pinned,"align and pin with keyboard on a new game instance")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	g.world["tide_print"]={"slot":0,"mask":1}
	choose_at("tea_paper","把两张拓片并排看");tap(KEY_F)
	window=g.tide_window
	for i in 11:tap(KEY_LEFT)
	tap(KEY_E)
	check(not window.pinned and window.feedback.contains("没有共用") and not g.rubbing.matches_letter(g.world),"unrelated paper cannot replace an earlier letter")
	check(window.shared_trace({"slot":0,"mask":24},{"slot":1,"mask":24})=="钉帽","a complete shared nail is another route")
	check(window.shared_trace({"slot":0,"mask":24},{"slot":2,"mask":24})=="","distant heights cannot share a nail or mud")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup()
	print("TIDE_WINDOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
