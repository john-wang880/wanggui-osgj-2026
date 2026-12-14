extends "res://tests/map_stitches_route.gd"

func approach_pin(id:String)->void:
	var m=g.minimap
	for i in 1300:
		if not m.fold.on_trip(g):break
		g._physics_process(.016);g._process(.016)
	check(g.screen=="walk" and g.room=="market" and g.closest().get("id","")==id,"stop at "+id)
	await capture("at_"+id)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("threadmap");use("exit");use("south_w");g._process(.4)
	var m=g.minimap
	var start:Vector2=g.hero
	press_map(m.SIZE/2)
	await capture("market")
	for id in ["swatch_table","dyer"]:
		var at:Vector2=m.map_point(g.local_spots[id].p)
		aim_at(m,at)
		check(m.fold.preview(m)==id and not m.pencil.visible,"each thread seal keeps its own name "+id)
	sight(m,"swatch_table")
	check(m.preview_route.visible and not m.preview_route.blocked and g.guide_target=="","inspect a walk to the cloth without committing")
	await capture("sample")
	press_map(m.map_point(g.local_spots.swatch_table.p));settle()
	check(m.fold.confirmed(m)=="swatch_table" and start==g.hero,"needle only marks the sample")
	check(g.Mark.restore(g,g.map_mark)==g.map_mark,"the sample pin survives a save")
	press_map(name_at(m,"swatch_table"))
	await approach_pin("swatch_table")
	tap(KEY_E);check(g.screen=="swatch","confirm at the table")
	await capture("cloth")
	tap(KEY_ESCAPE);g._process(.35)
	press_map(m.SIZE/2)
	tap(KEY_TAB)
	for i in m.legends.size()+1:
		if m.fold.focused=="dyer":break
		tap(KEY_K)
	check(m.fold.focused=="dyer","find the rack on the keyboard")
	await capture("rack")
	tap(KEY_E);settle()
	check(m.fold.confirmed(m)=="dyer","pick the second embroidery")
	tap(KEY_ESCAPE)
	approach("north_e")
	g.persist();g.writer.poll(true);cleanup();spawn();tap(KEY_ENTER);g._process(.5)
	check(g.room=="market" and g.map_mark.get("landmark","")=="dyer" and g.guide_target==g.Mark.ID,"remember the rack after a detour and reload")
	tap(KEY_O)
	await approach_pin("dyer")
	tap(KEY_E);check(g.screen=="interact" and g.source=="dyer","look at the rack after returning")
	await capture("gauze")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("THREAD_MAP ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
