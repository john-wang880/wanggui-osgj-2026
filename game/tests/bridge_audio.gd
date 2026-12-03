extends "res://tests/route.gd"

func levels(tap_bus:AudioEffectCapture,at:Vector2)->Vector2:
	g.hero=at
	g.knocking.stop()
	await create_timer(.2).timeout
	tap_bus.clear_buffer()
	g.knocking.strike(g,true)
	await create_timer(.32).timeout
	var frames:=tap_bus.get_buffer(tap_bus.get_frames_available())
	var peak:=Vector2.ZERO
	for sample in frames:
		peak.x=maxf(peak.x,absf(sample.x));peak.y=maxf(peak.y,absf(sample.y))
	return peak

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("listen-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");approach("bridge");g.set_process(false)
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,chapter_file+".before_listen")==OK,"preserve native bridge fixture")
	tap(KEY_R);check(g.screen=="walk" and g.knocking.listening,"R listens on the bridge without taking control")
	g.beat=2.05;g._process(.1);check(not g.notes.has("two_knocks"),"one beat is not a pair")
	var at:Vector2=g.hero
	key(KEY_D,true);ticks(8);key(KEY_D,false);check(g.hero.x>at.x+12,"listen while walking")
	g._process(.36);check(g.notes.has("two_knocks"),"heard the second beat")
	g.cam=g.camera_target();g.renderer.queue_redraw()
	if graphics:
		await process_frame;await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(dest.path_join("桥上循声.png"))==OK,"capture active listening")
	if approach("plank"):
		key(KEY_E,true);g._process(.5)
		check(g.hold and g.knocking.listening and g.knocking.pulse==0 and not g.knocking.playing,"pinning wood stops sound and caption")
		key(KEY_E,false);g._process(.08);check(g.knocking.pulse>0,"wood sounds again on release")
	g.enter("tea",g.Map.SPAWN.tea,0)
	check(not g.knocking.listening and not g.knocking.playing,"indoor transition clears the source")
	g.enter("street",g.Map.SPAWN.street,0)
	var capture_bus:=AudioEffectCapture.new();capture_bus.buffer_length=.75
	var idx:=AudioServer.get_bus_index(g.knocking.bus)
	AudioServer.add_bus_effect(idx,capture_bus)
	var left:=await levels(capture_bus,Vector2(1101,549))
	var right:=await levels(capture_bus,Vector2(781,549))
	var middle:=await levels(capture_bus,Vector2(941,550))
	var far:=await levels(capture_bus,Vector2(220,574))
	check(left.x>.001 and left.x>left.y*1.3,"real left channel is louder to the east of post")
	check(right.y>.001 and right.y>right.x*1.3,"real right channel is louder to the west of post")
	check(absf(middle.x-middle.y)<.02 and middle.x>left.x,"balanced and stronger beside the post")
	check(far==Vector2.ZERO,"outside earshot stays silent")
	AudioServer.remove_bus_effect(idx,1)
	var name_:String=g.knocking.bus
	g.hush();cleanup();await create_timer(.25).timeout
	check(AudioServer.get_bus_index(name_)==-1,"release temporary audio bus")
	print("BRIDGE_SOUND ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"west_listener":str(right),"east_listener":str(left),"beside":str(middle),"out_of_range":str(far)}))
	quit(0 if failures.is_empty() else 1)
