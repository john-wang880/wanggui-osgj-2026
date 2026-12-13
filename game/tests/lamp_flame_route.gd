extends "res://tests/doorstep_lamp_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	to_the_lamp()
	tap(KEY_R);tap(KEY_R);tap(KEY_E);tap(KEY_F);arrive()
	var b=g.lamp_bench
	check(g.screen=="talk" and g.source=="boatwoman" and not b.invited(g),"first listen to Shen")
	tap(KEY_E);flow(.3)
	check(b.invited(g) and g.renderer.Voice.clue(g)==b.PLACE,"Shen points to the tools")
	await capture("fire")
	var v=g.renderer
	var boxes:Array=v.Voice.phrase_boxes(v,v.speech_rect(),g.lines[0],b.PLACE)
	check(boxes.size()==1,"one target on the right word")
	if boxes.size()==1:click_book(boxes[0].get_center())
	check(not g.world.lit and g.active=="lamp","the trip doesn't solve the task")
	arrive();flow(.3)
	check(g.screen=="lamp_bench" and g.source=="rack" and g.lines.is_empty(),"lay the lantern on the workbench")
	await capture("bench")
	tap(KEY_E);tap(KEY_E)
	check(b.dry(g)==1,"a single bead of water")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	# Shen and the bench are within reach of the same paving stone.
	check(walk(g.local_spots.boatwoman.p,"boatwoman"),"step away from the tools")
	for i in g.hotspots.size():
		if g.closest().get("id","")=="boatwoman":break
		tap(KEY_F)
	tap(KEY_E);tap(KEY_R)
	check(g.screen=="talk" and g.source=="boatwoman","offer the lamp again")
	if g.screen=="talk":
		tap(KEY_E);tap(KEY_F);arrive()
	check(g.screen=="lamp_bench" and b.dry(g)==1,"return by key to an unfinished lantern")
	for i in 5:tap(KEY_E)
	check(g.world.lit and not b.available(g),"a lit lamp cannot start a second trip")
	await capture("lit")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("LAMP_FLAME ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
