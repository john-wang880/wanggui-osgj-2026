extends "res://tests/seed_butterfly_route.gd"

func rain_to(i:int)->void:
	var rain=g.seed_rain
	click_book(rain.at(rain.BEADS[rain.site][i]))
	for j in 144:
		g._process(1./60.)
		if rain.bits&(1<<i):break
	check(rain.bits&(1<<i)!=0,"pick up rain bead "+str(i))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("rain-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod()
	var p=g.seeds
	hover(Vector2(605,355));flow(.35);click_book(p.POD_RECT.get_center());flow(2.8)
	for i in 5:
		if p.marks[i]==p.STONE:click_book(p.ground(i))
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);flow(.45)
	check(not g.seed_rain.offered(g,p.PLACES[0]),"plain earth has no seed to water")
	follow_wing(0);tap(KEY_E);tap(KEY_E);flow(.25)
	var rain=g.seed_rain
	check(g.closest().get("id","")==p.PLACES[0] and rain.offered(g,p.PLACES[0]),"the new patch offers R")
	await capture("garden")
	tap(KEY_R)
	check(g.screen=="seed_rain" and g.scene_view.covered() and rain.bits==0,"lift the first leaf")
	if not failures.is_empty():quit(1);return
	await capture("start")
	key(KEY_RIGHT,true);flow(.27);key(KEY_RIGHT,false)
	check(rain.pos.x>24 and rain.speed.x>120.,"a tilt accelerates the drop")
	var before:float=rain.pos.x;flow(.22)
	check(rain.pos.x>before+4. and rain.pos.x<before+34.,"a small coast after lifting a key")
	key(KEY_RIGHT,true);flow(1.7)
	check(rain.pos.length()<=rain.LIMIT+.1 and rain.falling<0.,"the dry edge holds rain")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var still:Vector2=rain.pos
	flow(.8);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);flow(.6)
	check(rain.pos==still and rain.held.is_empty(),"pause without stale tilt")
	key(KEY_RIGHT,false)
	rain_to(1)
	tap(KEY_ESCAPE);await reenter();rain=g.seed_rain;p=g.seeds
	approach(p.PLACES[0]);tap(KEY_R)
	check(rain.bits&2 and rain.site==0,"the drop is saved before watering")
	rain_to(0);rain_to(2)
	await capture("full")
	click_book(rain.STONE);flow(.58)
	await capture("tip")
	flow(1.32)
	check(rain.falling>=1. and g.notes.has(rain.PAGES[0]),"pour into the west crack")
	await capture("dark")
	tap(KEY_E);tap(KEY_TAB)
	await capture("page")
	tap(KEY_TAB)
	check(not rain.offered(g,p.PLACES[0]),"one note per watering")
	approach(p.PLACES[1]);tap(KEY_E);tap(KEY_E);tap(KEY_E)
	tap(KEY_R);check(rain.bits==0 and rain.site==1 and g.screen=="seed_rain","a different arrangement across the bridge")
	await capture("east")
	if g.screen=="seed_rain":
		rain_to(0);rain_to(1);rain_to(2)
		tap(KEY_E);flow(2.)
		tap(KEY_E)
	check(g.notes.has(rain.PAGES[1]) and p.stock(g.world)==3,"both patches watered without spending another seed")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("SEED_RAIN ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
