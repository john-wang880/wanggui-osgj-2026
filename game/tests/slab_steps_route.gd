extends "res://tests/wayside_seal_route.gd"

const Song:=preload("res://slab_steps.gd")
func until(t:float)->void:
	var now:float=g.Channel.duration(g.Channel.NORTH)-g.float_left
	if t>now:walk_time(t-now)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("chimes-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");approach("inlet");walk_time(.4)
	tap(KEY_E);pick("取木片，系一条红布");tap(KEY_D);tap(KEY_E);tap(KEY_E)
	var hit:=0
	for i in 5:
		var at:Vector2=Song.Seams.JOINTS[i]
		var when:=Song.Seams.time_at(i)
		until(when-.5)
		var dest_:Vector2=at+Vector2(10,0)
		check(g.can_stand(dest_),"step "+str(i))
		click_book((dest_-g.cam)*g.zoom_factor)
		until(when+.21)
		hit|=1<<i
		check(g.world.get(Song.STEPS,0)==hit,"ring "+str(i)+" "+str(g.hero))
		check(g.notes.has(Song.NOTE)==(i>=2),"three different notes")
		check(is_equal_approx(g.skipping.bells.sound.pitch_scale,Song.SCALE[i]),"pitch "+str(i))
		if i==0:
			await frame("first")
			walk_time(.12)
			check(g.world.get(Song.STEPS,0)==1,"no repeated strike")
		if i==1:
			await reenter();g.set_process(false)
			check(g.world.get(Song.STEPS,0)==3,"resume with two notes")
		if i==2:
			await frame("third")
			tap(KEY_TAB)
			check(g.current_note()==Song.NOTE and not g.notes.has("water"),"memory is independent from proof")
			var left:float=g.float_left
			walk_time(4.)
			check(is_equal_approx(left,g.float_left),"reading leaves the next stone in time")
			await frame("ink")
			tap(KEY_TAB)
		if i==4:await frame("five")
		if not failures.is_empty():break
	check(g.world.get(Song.SONG,0)==31,"record all five")
	walk_time(1.1)
	check(g.notes.has("float_mouth") and g.notes.count(Song.NOTE)==1,"hear the song and see the ribbon")
	await frame("tail")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("SLAB_STEPS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
