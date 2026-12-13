extends "res://tests/returned_bite_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("turned-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(g_seed(),chapter_file)==OK,"use the shipped supper save")
	spawn();g.set_process(false);tap(KEY_ENTER);sit()
	var s=g.serving
	var father:Vector2=s.screen_point(Vector2(824,540))
	var fish:Vector2=s.screen_point(s.DISH_AT[2])
	check(s.hit(father,true)==0 and s.hit(s.screen_point(Vector2(823,564)),true)==0,"both the rice and the old drop point deliver to Pa")
	check(s.hit(s.screen_point(Vector2(824,600)),true)==-1,"the foot is not a second target")
	await capture("open")
	mouse(fish,true);lift_at(father)
	await capture("offering")
	mouse(father,false)
	check(s.portion(g.world,0)==2 and s.portion(g.world,1)==-1,"place the fish on the rice")
	await capture("served")
	tap(KEY_1)
	check(g.screen=="returned_bite" and g.returned_bite.dish==2,"father offers the bite back")
	await capture("back")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	check(g.screen=="ending","return to the table")
	await capture("family")
	pick("坐下夹一筷菜");g.picture.switch(g,true)
	click_book(s.screen_point(s.DISH_AT[0]));click_book(s.screen_point(s.BOWL_AT[1]))
	check(s.portion(g.world,1)==0 and s.portion(g.world,0)==2,"other place settings stay separate on compact displays")
	await capture("small")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("SUPPER_BOWL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
