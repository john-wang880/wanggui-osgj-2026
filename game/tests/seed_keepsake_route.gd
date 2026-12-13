extends "res://tests/seed_rain_route.gd"

func take_note(i:int)->void:
	var who:="mother" if i==0 else "teaman"
	var note:String=g.seed_rain.PAGES[i]
	var gift=g.seeds.Gift
	select_note(note)
	check(g.journal_leaf.can_ask(g,note),"show the folded watering page")
	if not failures.is_empty():return
	await capture("note"+str(i))
	tap(KEY_T)
	for frame in 1300:
		if not g.scene_walk.destination.is_finite():break
		g._physics_process(.016);g._process(.016)
	check(g.source==who and g.screen=="interact" and g.talk_fold==gift.ASK[i],"walk to the right reader "+who)
	await capture("offer"+str(i))
	if not failures.is_empty():return
	tap(KEY_F)
	check(g.screen=="talk" and g.carried_items().count(gift.GIFTS[i])==1,"one gift "+who)
	await capture("gift"+str(i))
	finish_talk()
	if g.screen=="interact":tap(KEY_ESCAPE)
	tap(KEY_Q)
	var index:int=g.carried_items().find(gift.GIFTS[i])
	g.focus=index;g.renderer.queue_redraw()
	await capture("bag"+str(i))
	tap(KEY_ESCAPE)
	if i==0:await reenter()
	check(gift.carried(g,i) and not g.journal_leaf.can_ask(g,note),"keepsake remains after saving")
	use("exit")
	approach(g.seeds.PLACES[i])
	check(gift.ready(g,g.seeds.PLACES[i]) and not gift.ready(g,g.seeds.PLACES[1-i]),"each gift has one patch")
	tap(KEY_R);flow(.4)
	check(g.notes.count(gift.PAGES[i])==1 and not g.carried_items().has(gift.GIFTS[i]),"leave the gift in the world")
	await capture("place"+str(i))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("markers-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod()
	var p=g.seeds
	hover(Vector2(605,355));flow(.35);click_book(p.POD_RECT.get_center());flow(2.8)
	for i in 5:
		if p.marks[i]==p.STONE:click_book(p.ground(i))
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);flow(.4)
	for i in 2:
		approach(g.seeds.PLACES[i])
		tap(KEY_E);tap(KEY_E);tap(KEY_E);tap(KEY_R)
		check(g.screen=="seed_rain","lift a leaf")
		if not failures.is_empty():break
		for n in 3:rain_to(n)
		tap(KEY_E);flow(2.2);tap(KEY_E)
		await take_note(i)
		if not failures.is_empty():break
	if failures.is_empty():
		await reenter()
		select_note("lid_by_tea");tap(KEY_R)
		check(g.pair_index>=0 and g.notes.has("knot_by_home"),"read both keepsakes together even after reloading")
		await capture("pair")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.22).timeout;cleanup();await create_timer(.23).timeout
	print("SEED_KEEPSAKE ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
