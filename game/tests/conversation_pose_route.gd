extends "res://tests/river_dialogue_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("poses-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	g._process(.4)
	tap(KEY_Y)
	tap(KEY_2)
	for i in 180:
		g._physics_process(1./60.)
		g._process(1./60.)
		if g.screen=="talk":break
	var v=g.renderer
	var early:Rect2=v.speech_rect()
	var buttons:Array=v.Voice.buttons(v,g,early)
	check(g.screen=="talk" and buttons.size()==3,"walk up to Ma without skipping her first sentence")
	var action:Vector2=buttons[0].box.get_center()
	var keep:Vector2=buttons[1].box.get_center()
	var camera:Vector2=g.cam
	for i in 60:
		g._process(1./60.)
		check(early==v.speech_rect(),"stable hit targets throughout camera easing")
	check(camera.distance_to(g.cam)>1.,"camera still moving when dialogue opens")
	await capture("answer")
	click_book(keep)
	check(early==v.speech_rect() and g.wayslip.Match.invitation(g),"the short answer stays on the same side")
	await capture("invite")
	check(v.Voice.key_at(v,g,early,action)==KEY_P,"follow-up and invitation share a position")
	tap(KEY_ESCAPE)
	question_at("mother","问爹几时离的家")
	var planted:Vector2=g.hero
	var view=g.scene_view
	var ma:Vector2=g.local_spots.mother.p
	g._process(.025)
	var midway:float=view.stance.offset
	g._process(.25)
	check(absf(view.stance.offset)>absf(midway) and absf(midway)>0.,"step aside gradually")
	check(absf(view.hero_actor.position.x-ma.x)>=42. and g.can_stand(view.hero_actor.position),"separate silhouettes over walkable ground")
	check(view.hero_actor.facing==2 and view.mother_actor.facing==1,"look at each other")
	check(g.hero==planted and view.mother_actor.position==ma,"preserve interaction and save coordinates")
	await capture("pair")
	tap(KEY_ESCAPE)
	g._process(.4)
	check(view.stance.offset==0. and view.hero_actor.position==g.drawn_hero and g.hero==planted,"return to the same floor point")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("CONVERSATION_POSE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
