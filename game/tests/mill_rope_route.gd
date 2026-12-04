extends "res://tests/fog_ferry_route.gd"

func enter_fit()->void:
	choose_at("iron","把木托放回去试试")
	click_book(g.renderer.rope_tag().get_center())
	check(g.screen=="mill_rope_match","point directly at the broken hook to draw the actual lamp cord alongside")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("mill-rope-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("rack","拿起借用台上的长钩");approach("lamp")
	tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1);read_lamp_rope()
	equip("长钩");use("gate");lift_alley_bar();choose_at("gate","穿过格门");choose_at("landing","沿脚印走到检修道口")
	choose_at("frame","把空框立到墙根干印处");enter_fit()
	await capture("捏住绳腰，把灯绳挪到纸坊断钩旁")
	var m=g.mill_rope;check(m.polished,"the same side last touched at the landing is facing the player")
	click_book(m.TEST.get_center());check(m.words.contains("搁空") and not g.notes.has("mill_iron"),"pressing the cord on bare timber yields no iron evidence")
	drag_piece(m.center,m.GROOVE-m.SCAR.rotated(m.angle))
	tap(KEY_E);check(m.words.contains("横过") and not g.notes.has("hemp_fitted"),"mere physical proximity is insufficient while the rope crosses the groove")
	var aimed:Vector2=m.center+Vector2.RIGHT.rotated(m.SLOPE)*m.FIBERS.length()
	drag_piece(m.tip(),aimed);drag_piece(m.center,m.GROOVE-m.SCAR.rotated(m.angle))
	click_book(m.FLIP.get_center());tap(KEY_E)
	check(m.words.contains("毛刺") and not g.notes.has("mill_iron"),"the furry face leaves a gap even at the correct angle and location")
	mouse(m.center,true);lift_at(m.center+Vector2(5,0));g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var pos:Vector2=m.center
	mouse(pos+Vector2(80,70),false);check(m.center==pos and m.grip=="","dropping focus lets go without shifting the rope")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter()
	enter_fit();m=g.mill_rope
	check(m.center.distance_to(pos)<.1 and absf(angle_difference(m.angle,m.SLOPE))<.04 and not m.polished,"save and resume the actual unfinished alignment")
	tap(KEY_F);await capture("把灯绳的亮面贴回断钩内弯")
	click_book(m.TEST.get_center())
	check(g.screen=="lamp_fit" and g.fit.comparing and g.notes.has("mill_iron") and g.notes.has("hemp_fitted") and not g.notes.has("lamp_account"),"the matching wear marks independently explain the cord without granting the father's account")
	tap(KEY_ESCAPE);await reenter()
	check(g.notes.count("hemp_fitted")==1 and g.fit.carried(g.world),"the matched lamp remains in the child's bag after returning to the title")
	g.hush();g.writer.poll(true);await create_timer(.21).timeout;cleanup();await create_timer(.21).timeout
	print("MILL_ROPE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
