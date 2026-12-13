extends "res://tests/egret_bank_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("scroll-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("借一帆风到芦湾")
	tap(KEY_V)
	tap(KEY_F)
	click_book(Vector2(480,225))
	var pad=g.fieldbook
	check(pad.mode=="draw","the nearby egret can be framed from the sail chapter")
	if pad.mode!="draw":
		quit(1)
		return
	tap(KEY_P)
	check(pad.mode=="draw","a draft cannot be mounted")
	for i in 3:click_book(pencil_point(i))
	for z in [Vector2(162,167),Vector2(206,149),Vector2(256,261),Vector2(292,196),Vector2(315,299)]:
		sketch(Vector2(235,350),z)
	sketch(Vector2(227,353),Vector2(318,353))
	sketch(Vector2(450,351),Vector2(507,354))
	sketch(Vector2(682,342),Vector2(635,212))
	sketch(Vector2(682,342),Vector2(726,236))
	click_book(Vector2(668,343))
	tap(KEY_E)
	await capture("page")
	var pages:Dictionary=pad.pages(g).duplicate(true)
	click_book(pad.Mount.OPEN.get_center())
	check(pad.mode=="scroll" and pad.bank.strokes(pad).size()==10,"mount the page with its actual strokes")
	await capture("scroll")
	tap(KEY_LEFT)
	click_book(Vector2(220,175))
	check(pad.mode=="album" and pad.pages(g)==pages,"touching the picture rolls it back up without changing it")
	tap(KEY_P)
	tap(KEY_ESCAPE)
	check(pad.mode=="album" and g.screen=="skiff_fieldbook","Esc returns to the page first")
	tap(KEY_ESCAPE)
	check(g.screen=="river_skiff","then to the boat")
	g.hush()
	g.writer.poll(true)
	cleanup()
	await create_timer(.4).timeout
	print("EGRET_SCROLL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
