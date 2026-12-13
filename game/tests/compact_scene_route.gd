extends "res://tests/kite_drag_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("small-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");pick("放飞纸燕");settle()
	var base:Vector2=g.hero
	tap(KEY_ESCAPE);tap(KEY_F)
	var picture=g.picture
	check(g.screen=="pause" and not picture.compact,"no global F shortcut")
	tap(KEY_W)
	check(picture.selected(g),"last row in a sample")
	await frame("choice")
	click_book(picture.button(g).get_center());g._process(.05)
	check(picture.compact and root.content_scale_size==picture.SMALL and root.content_scale_mode==Window.CONTENT_SCALE_MODE_VIEWPORT,"soften only by request")
	check(g.hero==base and g.scale.is_equal_approx(Vector2(704.,396.)/Vector2(960.,540.)),"world position is independent of scale")
	await frame("chosen")
	tap(KEY_ESCAPE);walk_time(.2)
	await frame("small")
	var map=g.minimap
	click_book(map.position+Vector2(55,34));walk_time(.2)
	check(map.expanded,"small map still opens under the finger")
	await frame("map")
	tap(KEY_ESCAPE);walk_time(.15)
	var k=g.kite
	var p:Vector2=k.on_screen(g)
	mouse(p,true);lead(p+Vector2(135,-100));walk_time(1.14)
	mouse(p,false)
	check(g.hero.x>base.x+150 and k.height>105 and not k.steering(),"drag over the scaled bridge")
	await frame("fly")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	spawn();g.set_process(false)
	check(g.picture.compact and root.content_scale_size==picture.SMALL,"remember a per-player choice")
	tap(KEY_ENTER);settle();tap(KEY_ESCAPE);tap(KEY_W);tap(KEY_F)
	check(g.picture.selected(g) and g.picture.label()==picture.FULL and root.content_scale_size==picture.CANVAS and g.scale==Vector2.ONE,"F restores the full canvas")
	click_book(g.picture.primary_button(g).get_center())
	check(g.picture.label()==picture.LIGHT,"left button selects 960 directly")
	tap(KEY_F)
	check(g.picture.compact,"light to compact")
	tap(KEY_E)
	check(not g.picture.lighter and not g.picture.compact and g.scale==Vector2.ONE,"E returns directly to native")
	await frame("again")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("COMPACT_SCENE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
