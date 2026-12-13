extends "res://tests/fish_height_route.gd"

func doorway()->void:
	await bring_home()
	var v=g.renderer
	var j=g.fish_jamb
	check(j.invited(g) and v.Voice.clue(g)==j.PHRASE,"a live phrase at the end of the story")
	var targets:Array=v.Voice.phrase_boxes(v,v.speech_rect(),g.lines[0],j.PHRASE)
	if targets.size()==1:tap_mark(targets[0].get_center())
	else:check(false,"one unbroken phrase")
	check(g.screen=="walk" and g.scene_walk.reply_action=="jamb","walk towards the jamb")
	for n in 240:
		if g.screen!="walk":break
		walk_time(.025)
	check(g.screen=="fish_jamb" and g.room=="home","stop before stepping through the door")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("jamb-%d.cfg"%Time.get_ticks_usec())
	await doorway()
	if not failures.is_empty():quit(1);return
	var j=g.fish_jamb
	await frame("post")
	tap_mark(j.EYES[2])
	check(j.step==0,"start below")
	hold(j.EYES[0],true);drag_hand(j.EYES[1])
	check(j.step==2 and g.world.fish_eyes==2,"follow a pair with one gesture")
	await frame("half")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	hold(j.EYES[2],false)
	check(j.step==2 and not j.tracing,"no touch after losing focus")
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and g.room=="home","back into the house")
	await reenter();g.set_process(false);walk_time(.42)
	approach("exit");tap(KEY_R)
	j=g.fish_jamb
	await frame("wedge")
	var ring:Vector2=g.door_wedge.ring()
	hold(ring,true);drag_hand(ring+Vector2(0,87));hold(ring+Vector2(0,87),false)
	var gap:float=g.door_wedge.angle
	check(g.screen=="door_wedge" and gap>.10,"the brass ring still swings the door")
	tap_mark(j.BUTTON.get_center())
	check(g.screen=="fish_jamb" and j.step==2,"the door remembers after a reload")
	tap(KEY_E)
	await frame("gap")
	tap_mark(j.EYES[3])
	check(j.step==4 and g.Notebook.text_for(g,"quay_carp").contains("四尾鱼"),"the high mark")
	tap_mark(j.EYES[1])
	check(j.step==4 and j.focus==1 and is_equal_approx(g.skipping.bells.sound.pitch_scale,j.SONG[1]),"play a favourite note")
	await frame("four")
	tap_mark(j.EXIT.get_center())
	check(g.screen=="door_wedge" and is_equal_approx(g.door_wedge.angle,gap),"return to the original angle and door controls")
	tap(KEY_F);tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	use("exit")
	check(g.room=="street" and g.world.fish_eyes==4,"no change to the actual door")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("FISH_JAMB ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
