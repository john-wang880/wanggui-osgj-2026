extends "res://tests/mother_walk_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("bell-cat-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	choose_at("basket","把篓搬到门边干地");choose_at("stool","把凳脚对准旧磨痕");walk(Vector2(235,531))
	tap(KEY_B);check(g.bell_cat.room=="","a cat will only follow the actual bell")
	choose_at("perch","捡起布卷旁的铜铃");choose_at("perch","轻摇铜铃，带橘子走走")
	var cat=g.bell_cat
	check(cat.room=="street" and cat.foot==cat.MAT,"wake the cat waiting next to the real basket")
	choose_at("net_pass","穿过网棚小路")
	check(g.room=="market" and cat.room=="street" and not cat.can_ring(g),"a cat still on the mat does not teleport after the player")
	choose_at("dye_pass","穿过网棚小路")
	walk(Vector2(100,500));tap(KEY_B);tap(KEY_B);walk_time(.4)
	check(cat.mode=="shy" and cat.foot.distance_to(cat.MAT)<1,"rattling beside the ears makes the cat sit back")
	walk_time(2);walk(Vector2(78,495));click_book(cat.ACTION.get_center());walk_time(.25)
	var mid:Vector2=cat.foot
	check(mid.distance_to(cat.MAT)>7 and cat.moving,"one soft call draws moving paws toward its source")
	await reenter();cat=g.bell_cat
	check(cat.foot.distance_to(mid)<1 and cat.index<cat.path.size(),"the cat's current step and target survive a title reload")
	walk_time(1.3);await capture("铜铃把橘子引到小门")
	choose_at("net_pass","穿过网棚小路")
	check(g.room=="market" and cat.room=="market","walk through the same west-to-market threshold together")
	walk(Vector2(387,466));tap(KEY_B);walk_time(.65)
	check(cat.moving and cat.foot.distance_to(Vector2(194,473))>20,"the cat crosses the real market paving")
	await capture("橘子竖着尾巴穿过染坊")
	walk_time(2.2);walk(Vector2(401,328));tap(KEY_B);walk_time(2.9)
	check(cat.mode=="peek" and not g.notes.has("bell_kitten"),"it finds ears under the actual hanging cloth, while the kitten stays hidden")
	walk_time(2);check(cat.peek==0,"standing over the cloth gives the kitten no space")
	walk(Vector2(451,384));walk_time(2)
	check(cat.mode=="together" and g.notes.has("bell_kitten"),"stepping back lets the smaller cat come out of its own accord")
	await capture("布底的小灰猫挨着橘子")
	await reenter();cat=g.bell_cat
	check(cat.room=="market" and cat.mode=="together" and g.notes.count("bell_kitten")==1,"both animals remain in their new home after a restart")
	tap(KEY_B);check(g.notice.contains("尾尖") and not g.world.get("met_father",false),"an ordinary visit leaves the family's quest alone")
	check(g.screen=="cat_greeting" and not g.cat_greeting.familiar,"in the dye yard, meet the same cat at eye level beside the gray kitten")
	await capture("染坊布下两只猫")
	tap(KEY_ESCAPE);check(g.screen=="walk" and g.room=="market","stand up at the same dye rack")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("BELL_CAT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
