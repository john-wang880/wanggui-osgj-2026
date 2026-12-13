extends "res://tests/seed_keepsake_route.gd"

func drench()->void:
	tap(KEY_R)
	check(g.screen=="seed_rain","the patch still offers a leaf")
	if g.screen!="seed_rain":return
	for n in 3:rain_to(n)
	tap(KEY_E);flow(2.2);tap(KEY_E)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("blossom-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod()
	var p=g.seeds
	tap(KEY_E);flow(2.65);drag_piece(Vector2(180,441),Vector2(930,441))
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	for id in p.PLACES:
		approach(id);tap(KEY_E);tap(KEY_E);tap(KEY_E)
	check(not p.Bloom.open(g,0) and not p.Bloom.open(g,1),"walking past dry seeds does not make them flower")
	drench();flow(5.)
	check(not p.Bloom.open(g,1),"standing still never replaces the trip across the river")
	await capture("sprout")
	approach(p.PLACES[0])
	check(p.Bloom.open(g,1) and not p.Bloom.open(g,0),"the first trip grows only the watered flower")
	drench();flow(.6);await capture("new")
	approach(p.PLACES[1]);flow(1.)
	check(p.Bloom.open(g,0),"walking east grows the western flower")
	var bud:Vector2=p.Bloom.root(p.FEET[1],1)-Vector2(0,35)
	check(g.scene_walk.target_at(g,bud)==p.PLACES[1],"the top of the flower is a real target")
	for j in 64:
		g.age=j/9.
		var at:Vector2=p.Bloom.root(p.FEET[1],1)
		var wing:Vector2=p.Wing.at(at+Vector2(7,-27),g.age*.63,1)
		check(g.scene_walk.target_at(g,wing)==p.PLACES[1],"the returning butterfly still leads to the flower")
	await capture("tea")
	tap(KEY_E);check(g.screen=="talk" and g.lines[0].contains("桥东"),"the child notices the eastern flower");finish_talk()
	await reenter();p=g.seeds
	approach(p.PLACES[0]);flow(.7)
	check(p.Bloom.open(g,0) and p.Bloom.open(g,1) and p.stock(g.world)==3,"both blooms and the unused seeds survive reload")
	await capture("home")
	tap(KEY_E);check(g.screen=="talk" and g.lines[0].contains("第一朵"),"each flower has its own story");finish_talk()
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("SEED_BLOOM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
