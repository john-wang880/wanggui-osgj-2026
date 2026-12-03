extends "res://tests/netting_needle_route.gd"

func seat(caption:String)->void:
	approach("net");g._process(.4);point_world(Vector2(287,682));row(caption)

func run()->void:
	await recover_shuttle()
	seat("用朱线补一眼网")
	check(g.screen=="net_mend","return to the physical rack after hanging the recovered needle")
	if g.screen=="net_mend":
		var m=g.net_mend
		click_book(m.node(m.CELLS[2]))
		check(m.stitches.is_empty(),"an old middle knot cannot start a repair")
		await capture("两处断头和相邻的旧网眼")
		for i in [4,3,0]:click_book(m.node(m.CELLS[i]))
		click_book(m.TIE.get_center());check(not g.notes.has("mended_net") and m.hint.contains("压过"),"an oversized mesh cannot hold")
		tap(KEY_R);click_book(m.UNDO.get_center());check(m.stitches==[4],"back out to the first right-hand knot")
		click_book(m.node(m.CELLS[2]))
		tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		seat("用朱线补一眼网");m=g.net_mend
		check(m.stitches==[4,2],"a partly mended eye reopens with both knots")
		tap(KEY_E);tap(KEY_E)
		check(m.stitches==[4,2,0] and m.hint.contains("垂") and not g.notes.has("mended_net"),"a sagging stitch still needs tightening")
		var hand:Vector2=m.shuttle_box().get_center()
		mouse(hand,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(hand+Vector2.RIGHT*55,false)
		check(m.tension==0,"focus loss lets go of the needle")
		mouse(hand,true);mouse(hand+Vector2.RIGHT*103,false)
		tap(KEY_E);check(m.tension==6 and m.hint.contains("歪"),"a hard pull deforms the old mesh")
		tap(KEY_LEFT);tap(KEY_LEFT)
		await capture("一弯朱线和木梭")
		tap(KEY_E);check(g.notes.count("mended_net")==1 and not g.world.has("net_stitches"),"even mesh holds and removes the unfinished draft")
		tap(KEY_E);tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn();row("续上次的脚步")
		seat("摸摸补过的网眼");check(g.screen=="net_mend" and g.notes.count("mended_net")==1,"the permanent patch can be revisited")
		await capture("南堤补好的一眼朱线")
		click_book(g.net_mend.EXIT.get_center())
	g.writer.poll(true);g.hush();await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("NET_MEND ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
