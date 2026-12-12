extends "res://tests/paper_current_route.gd"

func brush(at:Vector2)->void:
	var motion:=InputEventMouseMotion.new()
	motion.position=g.renderer.get_global_transform_with_canvas()*at
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("stroke-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("和豆子折纸船")
	choose_at("douzi","把鱼纹纸角递给他")
	var pool=g.paper_current
	tap(KEY_E)
	check(not pool.invited(g),"no invitation while the fold is still ours")
	tap(KEY_E)
	g._process(.3)
	check(pool.invited(g),"the child's invitation follows the real boat")
	await capture("invite")
	var phrase=g.renderer.Voice.phrase_boxes(g.renderer,g.renderer.dialog_hit_box(),g.lines[0],pool.BANK)
	check(phrase.size()==1,"water's edge is one visible phrase")
	if not phrase.is_empty():click_book(phrase[0].get_center())
	check(g.screen=="paper_current" and pool.phase==pool.Phase.IN_HAND and not pool.moving(),"pond waits without redrawing the steps")
	if not failures.is_empty():
		quit(1)
		return
	await capture("steps")
	click_book(pool.boat)
	glide(.4)
	var at:Vector2=pool.boat
	mouse(at,true)
	brush(at+Vector2(82,54))
	check(pool.down.is_finite() and pool.ripples.is_empty(),"a stroke is a preview until released")
	await capture("aim")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(at+Vector2(82,54),false)
	check(pool.resting and not pool.moving() and pool.ripples.is_empty() and not pool.down.is_finite(),"lose the stroke on focus loss")
	await capture("pause")
	tap(KEY_E)
	mouse(pool.boat,true)
	tap(KEY_ESCAPE)
	mouse(pool.boat+Vector2.RIGHT*126,false)
	check(g.screen=="paper_current" and pool.ripples.is_empty(),"escape cancels only the stroke")
	mouse(pool.boat,true)
	mouse(pool.boat+Vector2.DOWN*116,false)
	check(pool.ripples.size()==1 and pool.ripples[0].center.y<pool.boat.y and pool.speed==Vector2.ZERO,"sparse gesture pushes from the far side, never teleports")
	glide(.24)
	check(pool.speed.y>20,"the hull feels the passing wave")
	click_book(pool.Art.REPEAT.get_center())
	check(pool.boat==pool.START and pool.ripples.is_empty(),"return to the real upstream starting point")
	glide(.4)
	for i in 55:
		if pool.inside_sieve() or pool.phase!=pool.Phase.AFLOAT:break
		var delta:Vector2=pool.BASKET-pool.boat
		var dir:=Vector2(1,clampf(delta.y/68.,-1.8,1.8)).normalized()
		mouse(pool.boat,true)
		brush(pool.boat+dir*80.)
		mouse(pool.boat+dir*80.,false)
		glide(.31)
	check(pool.inside_sieve(),"sail to the basket by strokes alone")
	glide(.7)
	check(pool.inside_sieve(),"the sieve slows the arriving boat long enough to react")
	await capture("now")
	tap(KEY_SPACE)
	glide(1.)
	check(pool.phase==pool.Phase.CAUGHT and not pool.moving() and g.notes.count("caught_paper")==1,"rest after the actual lift")
	await capture("caught")
	g.hush()
	g.writer.poll(true)
	await create_timer(.26).timeout
	cleanup()
	# Let the audio mixer retire the burst of simulated strokes after the scene exits.
	await create_timer(.32).timeout
	print("SIEVE_STROKE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
