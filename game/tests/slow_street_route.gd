extends "res://tests/cover_replay.gd"

func paint(tag:String)->int:
	if not graphics:return 0
	var calls:=await render()
	root.get_texture().get_image().save_png(dest.path_join(tag+".png"))
	return calls

var graphics:=false
func exercise(tag:String,spot:Vector2,lag:float)->void:
	var view=g.scene_view
	var sheet=view.street_print
	g.enter("street",spot,1)
	g._process(.016)
	g.cam=g.camera_target();view.sync()
	var before:=await paint(tag+"-start")
	for i in 6:
		view.sync(lag);view.sync(.016)
	check(not sheet.page,"isolated stalls should not allocate a sheet")
	for i in 3:view.sync(lag)
	check(not sheet.page,"give three very slow frames a chance to recover")
	view.sync(lag);g.minimap.sync()
	await paint(tag+"-first")
	var after:=await paint(tag+"-cached")
	trace.append([tag,before,after])
	check(sheet.page!=null and g.minimap.printout.page!=null,"repeated heavy frames should engage both caches in the fourth frame")
	if graphics:check(after+120<before,"fewer live commands after the switch")
	if sheet.page:
		var retained=sheet.page
		for i in 22:view.sync(.016)
		check(sheet.page==retained,"do not oscillate when frame rate improves")
	g.enter("tea",g.Map.SPAWN.tea,0)
	g._process(.016)
	check(not sheet.page and not g.minimap.printout.page,"leave no cache inside the tea house")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("slow-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	for i in 3:await process_frame
	var speed:=Engine.time_scale
	if graphics:Engine.time_scale=0.
	g.begin(true)
	await exercise("bridge",Vector2(685,518),.116)
	await exercise("door",Vector2(327,436),.26)
	Engine.time_scale=speed
	g.hush();g.writer.poll(true);g.queue_free();await create_timer(.2).timeout
	print("SLOW_STREET ",JSON.stringify({"calls":trace,"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
