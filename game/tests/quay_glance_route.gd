extends "res://tests/voice_pair_route.gd"

func point_quay(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(e,true)

func on_quay(world:Vector2)->Vector2:
	return (world-g.cam)*g.zoom_factor

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for post in [false,true]:
		await statement("speech"+str(int(post)))
		var v=g.renderer
		var board:=on_quay(g.landing.float_box(g).get_center())
		var stake:=on_quay(g.testimony.PROP.get_center())
		var spot:=stake if post else board
		var action:=KEY_R if post else KEY_F
		var card:Rect2=v.speech_rect()
		check(not card.has_point(spot) and Rect2(0,0,960,540).has_point(spot),"the object is visible below Shen")
		tap(KEY_LEFT)
		if not post:tap(KEY_LEFT)
		check(g.voice_focus.hot(action),"select the line with the arrow keys")
		await frame("arrow"+str(int(post)))
		point_quay((stake+board)*.5)
		click_book((stake+board)*.5)
		check(g.screen=="talk" and not g.voice_focus.hot(action),"the gap between objects is quiet")
		var object_box:Rect2=v.Voice.quay_prop(g,card,action)
		var mark:=Vector2(spot.x,object_box.position.y-11.)
		check(v.Voice.quay_key(g,card,mark)==action,"the entire ink drop is a touch target")
		check(v.Voice.quay_key(g,object_box,spot)==KEY_NONE,"the conversation always wins over a covered object")
		g.world.lamp=true
		check(v.Voice.quay_key(g,card,spot)==KEY_NONE,"no phantom destination when the lamp is gone")
		g.world.lamp=false
		point_quay(spot)
		check(g.voice_focus.hot(action),"point at a real object to underline its name")
		await frame("post" if post else "board")
		click_book(mark if post else spot)
		if post:
			check(g.screen=="journal" and g.journal_leaf.link.available(g),"point at the empty post to open the paired pages")
			check(not g.notes.has("two_empty_places") and not g.notes.has("bare_piling"),"looking cannot solve or inspect the post")
		else:
			arrive();walk_time(.4)
			check(g.screen=="landing_lamp" and not g.world.lamp,"reach the lamp before touching it")
		await frame("pages" if post else "water")
		g.hush();g.writer.poll(true);await create_timer(.22).timeout
		cleanup();await create_timer(.22).timeout
	print("QUAY_GLANCE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
