extends "res://tests/chart_thread_route.gd"

var paints:=0
var draws:={}
func count(which:String,start:Vector2)->void:
	if not graphics:return
	point(start)
	await process_frame
	await RenderingServer.frame_post_draw
	paints=0
	for i in 12:
		point(start+Vector2(i,0))
		g._process(1./60.)
		await process_frame
		await RenderingServer.frame_post_draw
	draws[which]=paints

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("chart-draws-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g.set_process(false)
	g.renderer.draw.connect(func():paints+=1)
	tap(KEY_G);click_at(g.Guide.CHART.tea)
	await capture("tea")
	point(g.Guide.CHART.home,1)
	await count("loose",Vector2(350,273))
	await capture("loose")
	point(g.Guide.CHART.loft)
	check(selected()=="loft","a new landing")
	await count("caught",g.Guide.CHART.loft)
	await capture("caught")
	if graphics:check(draws.loose==0 and draws.caught==0,"only the silk draws between landmarks")
	tap(KEY_ESCAPE)
	check(selected()=="tea" and not g.chart_thread.held and g.screen=="journal","return to previous choice")
	await capture("cancel")
	point(g.Guide.CHART.home,1);point(g.Guide.CHART.shed)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(selected()=="tea" and not g.chart_thread.held,"focus loss")
	point(g.Guide.CHART.home,1);point(g.Guide.CHART.loft);point(g.Guide.CHART.loft,0)
	check(g.guide_target=="loft" and g.screen=="walk","walk on release")
	await capture("out")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("CHART_PAINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"draws":draws}))
	quit(0 if failures.is_empty() else 1)
