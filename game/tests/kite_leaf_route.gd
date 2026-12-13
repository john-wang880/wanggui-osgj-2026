extends "res://tests/kite_drag_route.gd"

func fly(seconds:float)->void:
	for i in roundi(seconds*60.):
		g._physics_process(1./60.);g._process(1./60.)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("leaf-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("放飞纸燕");settle();fly(.75)
	var k=g.kite
	mouse(k.PAY.get_center(),true);fly(1.4);mouse(k.PAY.get_center(),false)
	check(not g.notes.has("kite_willow") and k.willow.ribbon==0,"length alone cannot catch a leaf")
	key(KEY_Z,true);fly(1.6);key(KEY_Z,false)
	var p:Vector2=k.on_screen(g)
	mouse(p,true);lead(p+Vector2(130,-100))
	fly(.8);await frame("wind")
	fly(.48);await frame("high")
	fly(.38);await frame("crest")
	check(k.willow.ribbon!=0 and not g.notes.has("kite_willow"),"touch a real ribbon before the page changes")
	fly(.22);await frame("shore")
	lead(p+Vector2(124,110));fly(.3);await frame("return")
	check(k.willow.ribbon!=0 and not g.notes.has("kite_willow"),"a short tug cannot bring the leaf home")
	fly(.98);mouse(p,false);fly(.14);await frame("back")
	tap(KEY_TAB);fly(.25);await frame("paper")
	check(g.notes.has("kite_span"),"the first flight still belongs to Ma")
	check(g.notes.has("kite_willow"),"bring a willow leaf back on the kite")
	check(g.current_note()=="kite_willow" and g.notes.count("kite_willow")==1,"a single leaf at the front of the journal")
	tap(KEY_TAB);fly(.3);tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.26).timeout;cleanup();spawn();g.set_process(false)
	pick("水街片段");pick("放飞纸燕");settle()
	check(g.notes.has("kite_span") and g.notes.has("kite_willow") and g.kite.willow.ribbon==0,"keep the pressed leaf, not the gust")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("KITE_LEAF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
