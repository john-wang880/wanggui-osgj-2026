extends "res://tests/hand_to_person_route.gd"

func sit()->void:
	choose_at("mother","把爹的碗翻过来");pick("坐下夹一筷菜")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("family-table-%d.cfg"%Time.get_ticks_usec())
	var seed:String
	if args.size()>1 and args[1].ends_with(".cfg"):seed=args[1]
	else:seed=g_seed()
	check(DirAccess.copy_absolute(seed,chapter_file)==OK,"use the shipped real arrival save from the reunion")
	spawn();tap(KEY_ENTER);sit()
	var s=g.serving
	var r=g.returned_bite
	tap(KEY_1);check(g.screen=="supper_serving","there is no returned bite before serving a parent")
	var fish:Vector2=s.screen_point(s.DISH_AT[2])
	var mother:Vector2=s.screen_point(s.BOWL_AT[1])
	drag_piece(fish,Vector2(869,205))
	check(s.held==-1 and s.portion(g.world,1)<0,"a miss returns the fish to the dish")
	mouse(fish,true);lift_at(mother-Vector2(45,36))
	check(s.carried and s.held==2,"the selected fish moves between the plate and mother's bowl")
	await capture("夹起鱼肉，朝娘的碗递过去")
	lift_at(mother);mouse(mother,false)
	check(s.portion(g.world,1)==2 and r.eligible(g,1),"a real bite for mother makes her offer available")
	click_book(s.OFFERS[1].get_center())
	check(g.screen=="returned_bite" and r.dish==2,"mother offers the tender part of the food she received")
	drag_piece(r.bowl,Vector2(301,351))
	check(not r.finished and not g.notes.has("returned_bite"),"a bowl held away from the food has received nothing")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("再沿河走走");await reenter();sit()
	s=g.serving;r=g.returned_bite
	tap(KEY_2);check(g.screen=="returned_bite" and r.eligible(g,1),"mother's unanswered offer is available after restarting")
	mouse(r.bowl,true);lift_at(r.tip()+Vector2(0,47))
	await capture("娘把鱼刺挑了，等我端碗来接")
	mouse(r.bowl,false);flow(.55)
	check(r.finished and r.tasted(g,1)=="鱼肚肉" and g.notes.has("returned_bite"),"receive the real morsel after it lands")
	tap(KEY_E);tap(KEY_2);check(g.screen=="supper_serving" and not r.eligible(g,1),"mother does not duplicate her returned first bite")
	tap(KEY_RIGHT);tap(KEY_E);tap(KEY_E);tap(KEY_1)
	check(g.screen=="returned_bite" and r.dish==1,"father offers the heart of his greens")
	for i in 17:tap(KEY_LEFT)
	for i in 4:tap(KEY_UP)
	tap(KEY_E);flow(.6)
	check(r.finished and r.tasted(g,0)=="青菜心","the bowl can be carried across the table entirely with keys")
	tap(KEY_E);tap(KEY_ESCAPE);pick("再沿河走走");await reenter()
	check(g.Notebook.text_for(g,"returned_bite").contains("爹递来青菜心") and g.Notebook.text_for(g,"returned_bite").contains("娘递来鱼肚肉"),"both actual gifts survive without replacing the family's original first bites")
	check(g.serving.portion(g.world,0)==1 and g.serving.portion(g.world,1)==2 and g.serving.portion(g.world,2)==-1,"receiving a morsel does not claim the girl's separate first serving")
	g.hush();g.writer.poll(true);await create_timer(.28).timeout;cleanup();await create_timer(.28).timeout
	print("RETURNED_BITE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)

func g_seed()->String:
	var samples=preload("res://sample_stories.gd")
	return samples.seed_path(samples.SEEDS.find("first_bites"))
