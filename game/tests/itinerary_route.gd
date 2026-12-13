extends "res://tests/chart_route.gd"

func onward(id:String)->Array:
	return g.Chart.onward(g,id,g.Chart.first_road(g,id),g.Guide.choices(g))

func preview(id:String)->void:
	var p:Vector2=g.hero
	var goal:String=g.guide_target
	click_at(g.Guide.CHART[id])
	check(selected()==id and g.hero==p and g.guide_target==goal,"no walk on preview "+id)
	await capture(id)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("roads-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);tap(KEY_G)
	await preview("loft")
	check(onward("loft")==["west","market","loft"],"keep the market between west bank and loft")
	check(onward("home")==[] and onward("west")==[],"no extra leg at home or just outside")
	check(onward("mill")==[],"no undiscovered mill")
	g.world["gate_open"]=true
	check(onward("alley")==["west","bridge","east","alley"],"east gate")
	g.world["gate_open"]=false;g.world["towpath"]=true
	check(onward("alley")==["west","market","marsh","hide","alley"],"closed east gate, open towpath")
	g.world["towpath"]=false
	await preview("tea")
	check(onward("tea")==["west","bridge","east","tea"],"tea by the bridge")
	await preview("hide")
	check(onward("hide")==["west","market","marsh","hide"],"the blind is on the far bank")
	tap(KEY_G);use("exit");use("south_w");tap(KEY_G)
	await preview("quay")
	check(onward("quay")==["east","quay"],"continue past market bridge")
	check(g.Chart.first_road(g,"loft")==["market","loft"] and onward("loft")==[],"second leg becomes live at the front steps")
	tap(KEY_G);use("up_front");tap(KEY_G)
	await preview("home")
	check(onward("home")==["market","west","home"],"all the way home")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("ITINERARY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
