extends "res://tests/ferry_seats_route.gd"

func settle()->void:
	for i in 145:g._process(1.0/60)

func reload_family()->void:
	tap(KEY_ESCAPE);pick("存档并回标题")
	g.hush();await create_timer(.35).timeout
	cleanup();spawn();pick("水街片段");pick("接一家人回西渡")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("cargo-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("接一家人回西渡")
	choose_at("chengsu","把干衣包先吊到船上")
	check(g.screen=="ferry_cargo","walk from Shen to Chengsu to take her parcel")
	var cargo=g.ferry_cargo
	tap(KEY_E)
	check(cargo.words.contains("悬") and not g.world.has("ferry_cargo_side"),"high bundle stays on the line")
	for i in 9:tap(KEY_DOWN)
	settle();tap(KEY_E)
	check(cargo.words.contains("船板") and g.screen=="ferry_cargo","bare boards make a poor landing")
	tap(KEY_LEFT);tap(KEY_LEFT);settle()
	var last:Vector2=cargo.desired
	tap(KEY_ESCAPE);await reload_family()
	choose_at("chengsu","把干衣包先吊到船上");cargo=g.ferry_cargo
	check(cargo.desired.is_equal_approx(last),"return to the same pulley position after reload")
	click_serving(Vector2(202,331))
	check(cargo.desired.x==202 and cargo.foot.x>270,"rope can be dragged, bundle has inertia")
	settle()
	await capture("草垫荡到衣包下方")
	click_serving(cargo.UNTIE.get_center());finish_talk()
	check(g.world.get("ferry_cargo_side","")=="bow" and g.notes.has("ferry_clothes"),"load the fore mat and earn the account")
	board();swap_seats(0,1);swap_seats(2,3)
	check(g.ferry_seats.moment()==-7 and not g.ferry_seats.snag().is_empty(),"parcel in the bow increases the bow-heavy moment")
	tap(KEY_ESCAPE);choose_at("chengsu","换一处搁衣包")
	for i in 8:tap(KEY_RIGHT)
	for i in 9:tap(KEY_DOWN)
	settle();tap(KEY_E);finish_talk();await reload_family()
	check(g.world.get("ferry_cargo_side","")=="canopy" and g.notes.count("ferry_clothes")==1,"re-stow at the canopy with keys and reload")
	board();check(g.ferry_seats.moment()==-3 and g.ferry_seats.snag().is_empty(),"canopy parcel balances this same seated group")
	await capture("篷边的衣包装平了船")
	tap(KEY_F);check(g.screen=="crossing","launch with this previously unbalanced seating")
	g._process(2);g._process(4);finish_talk()
	check(g.room=="street" and g.world.get("rescued",false),"the full family returns to the west landing")
	g.writer.poll(true);g.hush();await create_timer(.4).timeout
	cleanup();await create_timer(.3).timeout
	print("FERRY_CARGO ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
