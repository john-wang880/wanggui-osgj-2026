extends "res://tests/slab_steps_route.gd"

class Petals:
	var invalid:=0
	var drawn:=0
	func draw_texture_rect(_texture,_area,_tile,_color):pass
	func draw_circle(_p,_size,_c,_f,_w,_aa):pass
	func draw_colored_polygon(points:PackedVector2Array,_color:Color):
		drawn+=1
		if Geometry2D.triangulate_polygon(points).size()!=3*(points.size()-2):invalid+=1

func run()->void:
	var petals:=Petals.new()
	for j in 121:
		for i in 5:
			var side:=-1. if i%2==0 else 1.
			var at:Vector2=Song.Seams.JOINTS[i]+Vector2(side*24,-3)
			Song.bloom(petals,at,1.-smoothstep(0.,120.,float(j)))
	check(petals.drawn>2000 and petals.invalid==0,"petals stay valid down to the last visible pixel")
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("beat-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");approach("inlet");walk_time(.4)
	tap(KEY_E);pick("取木片，系一条红布");tap(KEY_E);tap(KEY_E)
	var keycap:Vector2=g.prompts.song_button(g.renderer).box.get_center()
	walk_time(.21)
	check(Song.cue(g)==Song.WAIT and g.prompts.hit(g.renderer,g,keycap)==KEY_NONE,"before the first glint")
	tap(KEY_SPACE);check(not g.scene_walk.destination.is_finite(),"early press cannot start a chase")
	await frame("waiting")
	for i in 5:
		var when:=Song.Seams.time_at(i)
		until(when-.29)
		check(Song.cue(g)==i and g.prompts.hit(g.renderer,g,keycap)==KEY_SPACE,"step available "+str(i))
		if i==0:await frame("step")
		if i%2==0:tap(KEY_SPACE)
		else:click_book(keycap)
		if i==1:
			key(KEY_RIGHT,true);walk_time(.06);key(KEY_RIGHT,false)
			check(not g.scene_walk.destination.is_finite(),"steer away")
			click_book(keycap)
		until(when+.41)
		check(Song.count(int(g.world.get(Song.STEPS,0)))==i+1,"one stride per bright joint")
		if i==2:await frame("middle")
		if not failures.is_empty():break
	until(g.Channel.MOUTH_TIME+.19)
	check(Song.cue(g)==Song.OFF and g.world.get(Song.SONG,0)==31 and g.notes.has("float_mouth"),"resume normal actions at the mouth")
	await frame("return")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("SLAB_BEAT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
