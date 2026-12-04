extends "res://tests/mill_rope_route.gd"

func grasp()->Vector2:
	var at:Vector2=g.renderer.fit_carrier(g.fit.placed,g.fit.comparing)+g.fit.LOOP
	mouse(at,true);check(g.fit.lifting,"the handle visible on this lamp can be taken")
	return at

func lower(seat:Vector2,steady:bool)->void:
	var at:Vector2=seat+g.fit.LOOP
	lift_at(at)
	if steady:flow(.8)
	mouse(at,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("mill-lift-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1);tap(KEY_ESCAPE)
	equip("长钩");use("gate");lift_alley_bar();choose_at("gate","穿过格门");choose_at("landing","沿脚印走到检修道口")
	choose_at("frame","把空框立到墙根干印处");choose_at("iron","把木托放回去试试")
	var fit=g.fit;var v=g.renderer
	var high:Vector2=v.fit_carrier(fit.HIGH,false);var low:Vector2=v.LOW_SEAT
	grasp();lower(Vector2(490,250),true)
	check(fit.placed==fit.HAND and not g.notes.has("lamp_imprint"),"one cannot leave the lamp in midair")
	grasp();lower(high,false);check(fit.placed==fit.HIGH and not g.notes.has("lamp_imprint"),"only the handle must catch the upper iron")
	grasp();lower(low,false)
	check(fit.placed==fit.HAND and not g.notes.has("lamp_imprint") and fit.feedback.contains("槽沿"),"a rushed sideways sweep hits the sill")
	grasp();lower(low+Vector2(45,0),true)
	check(fit.placed==fit.HAND and not g.notes.has("lamp_imprint"),"resting sideways on the lip is not a fit")
	grasp();lower(low,true)
	check(fit.placed==fit.LOW and g.notes.has("lamp_imprint") and not g.world.get("mill_fit_lit",false),"both dark wooden feet register without creating a light witness")
	grasp();lift_at(high+fit.LOOP);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(high+fit.LOOP,false)
	check(not fit.lifting and fit.placed==fit.LOW,"alt-tab keeps the last stable seat")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	tap(KEY_SPACE);tap(KEY_RIGHT);tap(KEY_ESCAPE)
	check(g.screen=="lamp_fit" and fit.placed==fit.LOW and not fit.lifting,"keyboard grip cancels back to the original seat")
	click_book(fit.BACK.get_center());check(g.screen=="walk" and fit.carried(g.world),"getting up takes the single lamp along")
	choose_at("father","问起那盏旧灯");choose_at("mill_exit","沿窄阶回后巷");use("gateback");choose_at("boatwoman","请沈娘从外河接人")
	choose_at("iron","把木托放回去试试");check(g.world.lit,"approached from the landing with a real lit lamp")
	grasp();lower(high,true);await capture("点亮的木托挂上梁头的铁钩")
	grasp();var midway:=Vector2(405,218)
	lift_at(midway+fit.LOOP);await capture("亲手提起灯，从梁上向门槽挪")
	lower(low,true);await capture("灯托两头坐进门槽，照出木板下沿")
	check(fit.placed==fit.LOW and g.world.get("mill_fit_lit",false) and not g.notes.has("hemp_fitted"),"light under the sill is independent of matching the torn hemp")
	tap(KEY_SPACE)
	for n in 39:tap(KEY_RIGHT)
	for n in 10:tap(KEY_UP)
	tap(KEY_E);check(fit.placed==fit.HIGH,"the same handle and both targets can be worked entirely by keyboard")
	tap(KEY_ESCAPE);await reenter()
	check(g.fit.carried(g.world) and g.notes.count("lamp_imprint")==1 and g.world.get("mill_fit_lit",false),"save restores exactly one carried lamp and its witnessed light")
	g.hush();g.writer.poll(true);await create_timer(.21).timeout;cleanup();await create_timer(.21).timeout
	print("MILL_LIFT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
