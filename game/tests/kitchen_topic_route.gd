extends "res://tests/quay_creel_route.gd"

func ask()->void:
	approach("mother")
	walk_time(.39)
	tap(KEY_E)
	if g.screen=="interact":walk_time(.24)
	check(g.screen=="interact" and g.focus==0 and g.options[0][1]=="asktime","Ma's first question stays in place")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("kitchen-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	ask()
	check(not g.menu_items().has("把西渡的鲫鱼带到灶边"),"do not offer the pot without a catch")
	tap(KEY_ESCAPE);use("exit");use("fishing_rod")
	await bring_in()
	tap(KEY_E);tap(KEY_ESCAPE);use("home")
	ask()
	check(g.options[1][1]=="steam_carp" and g.talk_lists[2][0]==1 and g.talk_lists[1].find(1)<0,"second on the page, first under tasks")
	await frame("basket")
	var c=g.Conversation
	var panel:Rect2=c.box(g,c.partner(g))
	tap_mark(c.row_box(panel,1).get_center())
	check(g.screen=="carp_steamer","one click from the first page")
	var s=g.steamer
	for i in 8:tap(KEY_RIGHT)
	key(KEY_E,true);walk_time(2.1);key(KEY_E,false)
	var fraction:float=s.cover
	var fire:float=s.heat
	var progress:float=s.cooked
	check(progress>0. and progress<1.,"some time on the fire")
	tap(KEY_ESCAPE)
	await reenter()
	g.set_process(false)
	g.picture.switch(g,true)
	ask()
	check(g.options[1][0]=="接着照看灶上的鱼" and not g.world.has("quay_carp_basket"),"come back to the draft")
	tap(KEY_DOWN)
	await frame("pot")
	tap(KEY_E)
	check(g.screen=="carp_steamer" and is_equal_approx(g.steamer.heat,fire) and is_equal_approx(g.steamer.cover,fraction) and is_equal_approx(g.steamer.cooked,progress),"resume the same heat and lid position")
	walk_time(.1)
	await frame("resume")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("KITCHEN_TOPIC ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
