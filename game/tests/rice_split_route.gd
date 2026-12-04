extends "res://tests/rice_wrap_route.gd"

func pack_mix()->void:
	var rice=g.rice
	approach(rice.ID);point_world(rice.PROP.get_center())
	loaf()
	drag_piece(rice.DISHES[1],rice.center_cell(1))
	drag_piece(rice.DISHES[2],rice.center_cell(10))
	tap(KEY_R);tap(KEY_Q);tap(KEY_E)
	check(g.screen=="walk" and g.world.get("wrapped_rice",-1)==3,"wrap two distinct fillings into the same real parcel")

func to_father()->void:
	use("exit");use("south_w");use("reed_e")
	choose_at("wallgate","解下绳扣，推开堡门");choose_at("wallgate","穿过沿墙小门")
	choose_at("landing","沿脚印走到检修道口");choose_at("frame","把空框立到墙根干印处")
	choose_at("father","我找你好久了")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	if args.has("make-legacy"):
		chapter_file=dest.path_join("old-mixed-rice.cfg");spawn();tap(KEY_ENTER);pack_mix();g.persist();g.writer.poll(true)
		check(not g.world.has("rice_sections"),"older export contains its original flavor-only parcel")
		g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.28).timeout;print("OLD_RICE ",JSON.stringify({"passed":failures.is_empty()}));quit(0 if failures.is_empty() else 1);return
	chapter_file=dest.path_join("rice-halves-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);pack_mix()
	question_at("mother","分一份粢饭给娘")
	var meal=g.rice_split
	check(g.screen=="rice_split" and not meal.cut,"open the actual home-packed parcel in front of mother")
	var pinch:Vector2=meal.BED.get_center()
	drag_piece(pinch,pinch+Vector2(23,0));check(not meal.cut and not g.notes.has("rice_torn"),"releasing the short pull leaves one meal")
	mouse(pinch,true);lift_at(pinch+Vector2(47,0))
	await capture("捏开米团，糯米丝还连着两头")
	lift_at(pinch+Vector2(81,0));mouse(pinch+Vector2(81,0),false)
	check(meal.cut and meal.chosen_flavor(g,0)==1 and meal.chosen_flavor(g,1)==2,"the torn halves contain exactly the fillings placed on their sides")
	tap(KEY_ESCAPE);await reenter();approach("mother");give_to("mother");meal=g.rice_split
	check(g.screen=="rice_split" and meal.cut and is_equal_approx(meal.seam,.5),"offering an already torn parcel restores the split rather than giving it twice")
	var left:Vector2=meal.part(0).get_center()+meal.spread(0)
	drag_piece(left,Vector2(370,415));check(g.rice.parcel(g) and not g.notes.has("rice_torn"),"a piece dropped outside the small leaf stays in the parcel")
	mouse(left,true);lift_at(meal.LEAF);await capture("把咸菜这一份放到娘的小荷叶")
	mouse(meal.LEAF,false);flow(.65)
	check(g.screen=="talk" and g.speaker=="阿芸" and g.lines[0].contains("咸菜") and g.rice.taste(g)=="芝麻糖" and g.notes.has("rice_torn") and not g.notes.has("rice_two_people"),"mother tastes pickle and the same packet still contains the sweet half")
	finish_talk();await reenter();check(g.pocket.ties(g).has(g.rice.ITEM) and g.rice_split.half_left(g),"keep the remaining half on its pocket loop after restart")
	to_father();approach("father");give_to("father")
	check(g.screen=="talk" and g.lines[0].contains("芝麻") and not g.rice.parcel(g) and g.notes.has("rice_two_people") and not g.pocket.ties(g).has(g.rice.ITEM),"the father at the paper mill receives the actual remaining filling")
	check(g.Notebook.text_for(g,"rice_two_people").contains("先把一份分给娘") and g.Notebook.text_for(g,"rice_two_people").ends_with("带给了爹。"),"the notebook recalls the two actual recipients in order")
	finish_talk();g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup()
	if args.size()>1 and args[1].ends_with(".cfg"):
		chapter_file=dest.path_join("restored-old-rice-%d.cfg"%Time.get_ticks_usec())
		check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"copy a flavor-only save from the earlier release")
		spawn();tap(KEY_ENTER);check(not g.world.has("rice_sections"),"legacy save really carries no filling positions")
		question_at("mother","分一份粢饭给娘");meal=g.rice_split
		tap(KEY_LEFT);key(KEY_SPACE,true);flow(.35);key(KEY_SPACE,false)
		check(not meal.cut,"keyboard short press also lets the rice rejoin")
		key(KEY_SPACE,true);flow(1.1);key(KEY_SPACE,false);tap(KEY_RIGHT);tap(KEY_E);flow(.8)
		check(g.screen=="talk" and g.lines[0].contains("芝麻") and g.rice.taste(g)=="咸菜","give the right sweet piece of an older parcel entirely by keyboard")
		g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup()
	await create_timer(.2).timeout;print("RICE_SPLIT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
