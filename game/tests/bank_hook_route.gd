extends "res://tests/fog_ferry_route.gd"

func move_tip(p:Vector2)->void:
	lift_at(g.bank_hook.canvas(g,p))

func take_grip()->void:
	mouse(g.bank_hook.canvas(g,g.bank_hook.hand(g)),true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("bank-hook-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");walk(Vector2(506,716));drift(.5)
	tap(KEY_N);check(g.screen=="walk","bare hands cannot reach the lamp with a borrowed hook")
	choose_at("rack","拿起借用台上的长钩");finish_talk();tap(KEY_N)
	check(g.screen=="walk" and g.world.hook,"the hook does not reach the water from the lending rack")
	walk(Vector2(506,716));drift(.8);var hook=g.bank_hook
	click_book(hook.canvas(g,hook.hand(g)));drift(.8)
	check(g.screen=="bank_hook" and g.zoom_factor>2.1,"click the actual hand on the step to lean over the water")
	if g.screen=="bank_hook":
		take_grip();move_tip(hook.ring(g));check(hook.latch=="" and not g.world.lamp,"the tray is still held against the twig")
		move_tip(g.landing.float_box(g).get_center());check(hook.message.contains("玻璃"),"the metal against glass gives distinct feedback")
		move_tip(hook.TWIG);move_tip(hook.TWIG+hook.LEVER*.42)
		check(hook.latch=="twig" and hook.pull>.25 and not g.world.get("landing_branch_free",false),"the twig follows the actual pull before it clears")
		mouse(hook.canvas(g,hook.tip),false);drift(.7)
		check(hook.pull==0 and not g.world.get("landing_branch_free",false),"a released twig springs back")
		take_grip();move_tip(hook.TWIG);move_tip(hook.TWIG+hook.LEVER)
		check(g.world.get("landing_branch_free",false) and not g.world.lamp,"only the freed twig has been recorded")
		mouse(hook.canvas(g,hook.rest(g)),false);tap(KEY_ESCAPE);await reenter();hook=g.bank_hook
		check(g.screen=="walk" and g.world.get("landing_branch_free",false) and not g.world.lamp,"return to the same partly cleared water after a reload")
		walk(Vector2(506,716));drift(.7);tap(KEY_N);drift(.7)
		take_grip();move_tip(hook.ring(g));move_tip(hook.ring(g).lerp(hook.SHORE,.48))
		check(hook.latch=="ring" and hook.tray_shift(g).length()>18 and not g.world.lamp,"the real tray shifts toward shore before any item is gained")
		await capture("钩住铁环，半盏灯已经拖回岸边")
		g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);drift(.8);mouse(hook.canvas(g,hook.SHORE),false)
		check(not g.world.lamp and hook.tray_shift(g).is_zero_approx(),"a lost grip lets the current return the lamp")
		g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		for i in 32:
			if hook.latch=="ring":break
			var gap:Vector2=hook.ring(g)-hook.tip
			tap((KEY_RIGHT if gap.x>0 else KEY_LEFT) if absf(gap.x)>absf(gap.y) else (KEY_DOWN if gap.y>0 else KEY_UP))
		check(hook.latch=="ring","the keyboard steers the same hook through the ring")
		for i in 28:
			if g.screen!="bank_hook":break
			tap(KEY_LEFT)
		check(g.screen=="interact" and g.source=="lamp_detail" and g.world.lamp and g.notes.count("dock_hook")==1 and not g.world.identified,"land the lamp into the main investigation exactly once")
		if g.screen=="interact":
			pick("翻看灯底的补片");check(g.screen=="lamp_marks","the recovered object can be turned over and identified normally")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.25).timeout
	print("BANK_HOOK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
