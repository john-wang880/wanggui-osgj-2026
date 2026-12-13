extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("string-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");tap(KEY_RIGHT);tap(KEY_RIGHT)
	for i in 3:tap(KEY_DOWN)
	tap(KEY_F);tap(KEY_ENTER);settle()
	var s=g.wayslip
	var fish=s.prints.fish
	for i in 3:
		click_book(fish.gap(i));walk_time(1.6)
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);settle()
	var c=s.carp
	check(c.thread_visible(g,s),"locate the string after swimming")
	var top:Vector2=g.bank_hook.canvas(g,c.STRING)
	var tip:Vector2=g.bank_hook.canvas(g,c.THREAD_TIP)
	check(c.on_thread(g,top) and not c.on_thread(g,top+Vector2(-40,0)),"the knot is a target, the next float is not")
	await frame("string")
	click_book(tip+Vector2(0,30));walk_time(.33)
	check(g.scene_walk.to_secret and s.tucked,"clicking the C label starts a walk")
	await frame("walk")
	click_book(g.bank_hook.canvas(g,c.STRING))
	check(not g.scene_walk.to_secret,"the string still accepts taps with the folded sketch")
	settle()
	click_book(g.bank_hook.canvas(g,c.STRING)-Vector2(2,3));walk_time(2.)
	check(g.screen=="fish_knot","the attachment on the rack leads to the same knot")
	await frame("knot")
	for k in [KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]:tap(k)
	tap(KEY_ESCAPE);settle()
	check(c.found(g) and not c.thread_visible(g,s),"the wooden fish has left the rack")
	await frame("empty")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CARP_STRING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
