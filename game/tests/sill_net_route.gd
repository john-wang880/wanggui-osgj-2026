extends "res://tests/fog_ferry_route.gd"

func point_and_wait(at:Vector2,seconds:float)->void:
	mouse(at,true);flow(seconds);mouse(at,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("remote-net-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("home_window");var h=g.home_window
	tap(KEY_G);check(g.screen=="home_window","no net or ferrier to guide until the two have made contact")
	tap(KEY_LEFT);tap(KEY_E);tap(KEY_R);tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_E)
	check(g.world.get("landing_partner",false) and not g.world.get("landing_in_net",false),"a first-window gesture readies one real net")
	flow(2);click_book(h.place(g,h.Site.WOMAN)+Vector2(93,52))
	check(g.screen=="sill_net","take the actual hoop on the canal as the player entry")
	var n=g.sill_net
	point_and_wait(Vector2(201,305),2);check(not g.world.get("landing_branch_free",false),"lifting out of empty water cannot move the branch")
	mouse(n.FORK,true);flow(.15);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var parked:Vector2=n.net;var stopped:float=n.age;flow(2.);mouse(n.FORK,false)
	check(n.net==parked and n.age==stopped and not g.world.get("landing_branch_free",false),"focus loss releases the hand without making a catch or drifting the water")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(n.FORK,true);flow(2.6);await capture("红帕指着枝叉，沈娘把网送到它底下");mouse(n.FORK,false)
	check(g.world.get("landing_branch_free",false) and not g.world.get("landing_in_net",false),"lifting the fork frees the real branch without awarding a catch")
	point_and_wait(Vector2(230,365),2.5)
	check(n.words.contains("一网水") and not g.notes.has("sill_net_catch"),"a mistimed lift clears the hoop rather than inventing a lamp")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter();use("home_window");tap(KEY_G)
	n=g.sill_net;check(g.world.get("landing_branch_free",false) and n.net.distance_to(Vector2(230,365))<1.1,"after a title reload the cleared branch and resting hoop remain")
	for i in 16:tap(KEY_RIGHT)
	for i in 4:tap(KEY_UP)
	key(KEY_SPACE,true);flow(2.5)
	var seen:=false
	for j in 660:
		flow(1./60.)
		if ((n.tray(g)-n.net)/Vector2(31,13)).length()<1.:seen=true;break
	check(seen,"the marked patch falls on the actual circulating route")
	key(KEY_SPACE,false)
	check(g.world.get("landing_in_net",false) and g.notes.has("sill_net_catch") and not g.world.lamp,"raising the cloth in time captures the actual lamp without handing it to the player")
	await capture("木托已经落进网里，提缆还在西渡")
	click_book(n.BACK.get_center());tap(KEY_ESCAPE);await reenter()
	use("exit");use("scoop_post");tap(KEY_E)
	check(g.screen=="net_haul","walk from home and take up the same caught lamp at the actual dock")
	haul_through_posts();check(g.world.lamp and not g.world.has("landing_in_net") and g.notes.count("sill_net_catch")==1,"recover the sole lamp by hauling it ashore")
	tap(KEY_ESCAPE);use("home");use("home_window");tap(KEY_G)
	check(g.screen=="home_window","the caught lamp cannot respawn from the window")
	g.hush();g.writer.poll(true);await create_timer(.21).timeout;cleanup();await create_timer(.21).timeout
	print("SILL_NET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
