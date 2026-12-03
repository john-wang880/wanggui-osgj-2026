extends "res://tests/scene_walk_route.gd"

func hover(point:Vector2)->void:
	var event:=InputEventMouseMotion.new()
	event.position=g.renderer.get_global_transform_with_canvas()*((point-g.cam)*g.zoom_factor)
	root.push_input(event,true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("set-bowl-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	var bench:Vector2=g.Map.Supper.BENCH-Vector2(0,31)
	var table:Vector2=g.Map.Supper.TABLE
	hover(bench)
	check(g.scene_walk.hover_id=="rice_bench","the visible blue bowl can be found under the pointer")
	await capture("门边留着一只青碗")
	ground(bench);arrive()
	check(g.Map.Supper.where(g.world)=="hand","walk to the drawn bowl and lift it")
	ground(bench);arrive()
	check(g.Map.Supper.where(g.world)=="bench","the same stool accepts a returned bowl")
	ground(bench);arrive()
	ground(table+Vector2(-26,-80));arrive()
	check(g.Map.Supper.where(g.world)=="hand" and g.notice.contains("菜盘") and not g.notes.has("rice_saved"),"the dishes leave no room on the occupied side")
	ground(table+Vector2(32,-77));arrive()
	check(g.Map.Supper.where(g.world)=="table" and g.notes.count("rice_saved")==1 and not g.local_spots.has("rice_bench"),"set the bowl next to the waiting pair of chopsticks")
	g.scene_walk.hover_id="";await capture("青碗扣在筷子旁")
	tap(KEY_ESCAPE);pick("存档并回标题");tap(KEY_ENTER)
	check(g.Map.Supper.where(g.world)=="table" and g.scene_walk.target_at(g,bench)!="rice_bench","the empty stool no longer offers a bowl after loading")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("SET_BOWL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
