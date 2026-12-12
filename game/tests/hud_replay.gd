extends SceneTree
var g
var forced:=false
var normal_draws:=0
var samples:=0
var mismatches:=0
var snapshots:Array=[]
var trace:Array=[]
var prefix:String

func _initialize()->void:call_deferred("run")

func key(code:Key,down:bool)->void:
	var e:=InputEventKey.new();e.keycode=code;e.physical_keycode=code;e.pressed=down
	Input.parse_input_event(e);Input.flush_buffered_events()

func segment(room:String,start:Vector2,frames:int,dir:Key)->void:
	g.enter(room,start,2)
	key(dir,true)
	var draw_start:=normal_draws
	for i in frames:
		g._physics_process(1.0/60)
		# Sample the completed simulation step in both renders.
		g.previous_hero=g.hero;g.previous_foot=g.follow_foot
		g._process(1.0/60)
		await RenderingServer.frame_post_draw
		if i%18==6 or i==frames-1:
			var before:=root.get_texture().get_image()
			var hasher:=HashingContext.new();hasher.start(HashingContext.HASH_SHA256)
			hasher.update(before.get_data());snapshots.append(hasher.finish().hex_encode())
			forced=true;g.renderer.queue_redraw()
			await RenderingServer.frame_post_draw
			var after:=root.get_texture().get_image()
			if before.get_data()!=after.get_data():
				mismatches+=1
				if mismatches==1:
					before.save_png(prefix+"-before.png");after.save_png(prefix+"-after.png")
			samples+=1;forced=false
	key(dir,false)
	trace.append({"room":room,"ticks":frames,"draws":normal_draws-draw_start,"x":g.hero.x,"y":g.hero.y})

func count_draw()->void:
	if not forced:normal_draws+=1

func run()->void:
	prefix=OS.get_cmdline_user_args()[0]
	g=load("res://main.tscn").instantiate();g.save_path=prefix+".scratch.cfg";root.add_child(g)
	g.set_process(false);g.set_physics_process(false)
	await RenderingServer.frame_post_draw;g.begin(true);g.renderer.draw.connect(count_draw)
	# Advance gameplay manually but freeze shader TIME between the two
	# renders. Rain rings and reflections otherwise move in the comparison.
	var speed := Engine.time_scale
	Engine.time_scale = 0.0
	await segment("alley",Vector2(175,680),345,KEY_D)
	await segment("loft",Vector2(280,642),252,KEY_D)
	await segment("street",Vector2(554,513),84,KEY_D)
	Engine.time_scale = speed
	var result:={"normal_draws":normal_draws,"compared_frames":samples,"different":mismatches,"trace":trace,"image_hashes":snapshots}
	var file:=FileAccess.open(prefix+".json",FileAccess.WRITE);file.store_string(JSON.stringify(result));file.close()
	print("HUD_REPLAY draws=",normal_draws," samples=",samples," mismatches=",mismatches)
	g.hush();root.remove_child(g);g.free();await create_timer(.3).timeout;quit(0 if mismatches==0 else 1)
