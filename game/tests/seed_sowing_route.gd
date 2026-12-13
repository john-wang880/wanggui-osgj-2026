extends "res://tests/seed_butterfly_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sowing-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod()
	var p=g.seeds
	hover(Vector2(605,355));flow(.35);click_book(p.POD_RECT.get_center());flow(2.8)
	for i in 5:
		if p.marks[i]==p.STONE:click_book(p.ground(i))
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);flow(.45)
	follow_wing(0)
	var hand=p.planting
	var ground_:Vector2=p.plant_pos(g)
	for count in range(1,6):
		for i in count:
			var site:Vector2=hand.slot(p,i,count)
			check(p.SOW_CLOTH.has_point(site) and hand.closest(p,site,count)==i,"each seed can be picked")
	var from:Vector2=hand.slot(p,1,5)
	hover(from);await capture("cloth")
	click_book(from)
	check(p.picked and hand.held==1,"pick the second seed")
	hover(Vector2(333,375))
	await capture("held")
	click_book(p.SOW_CLOTH.get_center())
	check(not p.picked and p.stock(g.world)==5,"put the same seed back without leaving")
	mouse(from,true);hover(ground_+Vector2(34,0));mouse(ground_+Vector2(34,0),false)
	check(p.picked and not hand.over_soil(p,g,p.finger),"gold rim is outside")
	hover(ground_+Vector2(14,0))
	check(hand.over_soil(p,g,p.finger),"green rim matches the action")
	await capture("close")
	click_book(ground_)
	check(g.screen=="walk" and p.stock(g.world)==4,"place only one seed")
	approach(p.PLACES[1]);tap(KEY_E)
	hover(hand.ACTION.get_center());click_book(hand.ACTION.get_center())
	hover(hand.ACTION.get_center())
	check(hand.over_soil(p,g,p.finger) and not hand.dragging,"the seed stays clear of the E label")
	check(p.picked and hand.held==3,"tap the E prompt on the far bank")
	await capture("tea")
	click_book(hand.ACTION.get_center())
	check(g.screen=="walk" and p.stock(g.world)==3 and g.notes.has(p.PLACES[1]),"confirm from the prompt")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SEED_SOWING ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
