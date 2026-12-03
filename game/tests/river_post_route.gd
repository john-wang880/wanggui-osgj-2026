extends "res://tests/river_skiff_route.gd"

func resume_boat()->void:
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.22).timeout;cleanup();spawn();tap(KEY_ENTER)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("river-post-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("boatwoman","替小满接河邮的染样")
	var skiff=g.skiff
	var post=skiff.post
	check(g.screen=="river_skiff" and post.stage(g)=="sailing","a new player can take the job at the west quay")
	tap(KEY_H);check(post.waiting==0,"too far away for the courier to hear")
	var departure:Vector2=post.frame().origin
	glide(1.25);check(departure.distance_to(post.frame().origin)>10,"the postal boat rows through the fork")
	await capture("三岔水上找绿篷黄旗")
	click_book(Vector2(395,288));glide(2.8);tap(KEY_R)
	check(skiff.pos.distance_to(post.frame().origin)<post.HAIL_DISTANCE,"the girl has rowed within earshot")
	click_book(post.frame()*post.FLAG);check(post.waiting>0,"click the pennant of the real moving boat")
	key(KEY_H,true);glide(.95);key(KEY_H,false)
	check(post.stage(g)=="sailing","the packet cannot be taken across a stretch of open water")
	var meet:Transform2D=post.frame()
	paddle_to(meet*post.ALONGSIDE);tap(KEY_R);glide(.5)
	check(post.ready(skiff),"the stationary girl drew alongside the hanging pouch")
	await resume_boat();skiff=g.skiff;post=skiff.post
	glide(.45);check(g.screen=="river_skiff" and meet.origin.distance_to(post.frame().origin)<1 and post.ready(skiff),"resume with both actual boats alongside and the dye sample unclaimed")
	tap(KEY_C);glide(.65)
	var view:Transform2D=skiff.deck.camera(skiff)
	await capture("两船并靠时伸手拉包")
	mouse(view*(post.frame()*post.BAG),true)
	check(post.dragging,"the ochre parcel on the courier's side can be gripped")
	mouse(view*(skiff.pos+Vector2(36,40)),false)
	check(post.stage(g)=="sailing" and not post.dragging,"letting go outside the girl's boat leaves the packet with its sender")
	key(KEY_H,true);glide(.25);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);key(KEY_H,false);glide(1)
	check(post.stage(g)=="sailing" and not post.pulling,"losing focus cancels a partial pull")
	if graphics:
		mouse(view*(post.frame()*post.BAG),true);mouse(view*skiff.pos,false)
	else:
		key(KEY_H,true);glide(.95);key(KEY_H,false)
	check(post.stage(g)=="carrying" and not g.notes.has("river_post_dye"),"the actual bundle is aboard, with delivery still outstanding")
	var last:Vector2=post.frame().origin
	glide(1);check(post.frame().origin.distance_to(last)>2,"the courier rows on after the actual transfer")
	await capture("黄布包落进船头")
	tap(KEY_C);glide(.6);paddle_to(skiff.BERTHS[1],Vector2(168,145));tap(KEY_E);tied_at(1)
	tap(KEY_Q);check("小满的染样" in g.menu_items(),"the boat cargo is carried ashore")
	pick("小满的染样");finish_talk()
	choose_at("xiaoman","把河邮的布包递给小满");finish_talk();g._process(.1)
	check(post.stage(g)=="hung" and g.notes.has("river_post_dye") and g.scene_view.mail_swatch.visible,"Xiaoman actually hangs the received cloth in the south market")
	await capture("小满把白鹭夹上晾布杆")
	choose_at("xiaoman","和小满一起看河邮的染样")
	check(g.screen=="cloth","the delivered pattern can be inspected at the rack")
	await capture("近看河邮带来的白鹭");tap(KEY_ESCAPE)
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.22).timeout;cleanup();spawn();tap(KEY_ENTER);g._process(.1)
	tap(KEY_Q);check(g.room=="market" and not ("小满的染样" in g.menu_items()),"the delivered parcel stays out of the bag after reload");tap(KEY_ESCAPE)
	check(g.scene_view.mail_swatch.visible,"the displayed swatch survives the return to the title")
	check(not g.world.lamp and not g.world.get("met_father",false),"delivery leaves the main mystery playable")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.25).timeout
	print("RIVER_POST ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
