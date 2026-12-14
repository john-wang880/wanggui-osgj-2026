extends Node2D
const Passage := preload("res://ferry_passage.gd")
const Channel=preload("res://float_channel.gd")
const StoneSong:=preload("res://slab_steps.gd")
var ribbon:=preload("res://float_ribbon.gd").new()
var knot_pick:=0
var knot_flipped:=false
var board:=preload("res://hinge_lane.gd").new()
var quay:=preload("res://inner_quay.gd").new()
const Needle=preload("res://netting_needle.gd")
var punt:=preload("res://reed_punt.gd").new()
var sandal:=preload("res://sandal_mend.gd").new()
var heel_walk:=preload("res://heel_walk.gd").new()
var heel_trail:=preload("res://heel_trail.gd").new()
var window_study:=preload("res://window_study.gd").new()
var home_window:=preload("res://home_window.gd").new()
var net_mend:=preload("res://net_mend.gd").new()
var reed_hide:=preload("res://reed_hide.gd").new()
var petal_press:=preload("res://petal_press.gd").new()
var paper_current:=preload("res://paper_current.gd").new()
var paper_boat:=preload("res://paper_boat.gd").new()
var steamer:=preload("res://carp_steamer.gd").new()
var jianzi:=preload("res://shuttlecock.gd").new()
var vat:=preload("res://paper_vat.gd").new()
var ticket_light:=preload("res://ticket_light.gd").new()
var voice_focus:=preload("res://voice_focus.gd").new()
var glance:=preload("res://scene_glance.gd").new()
var rice_split:=preload("res://rice_split.gd").new()
var rice:=preload("res://rice_wrap.gd").new()
var kite:=preload("res://swallow_kite.gd").new()
var skipping:=preload("res://stone_skip.gd").new()
var fish_pen:=preload("res://live_fish_pen.gd").new()
var fishing:=preload("res://quay_fishing.gd").new()
var west_catch:=preload("res://west_catch.gd").new()
var tea_sight:=preload("res://tea_sight.gd").new()
var window_knock:=preload("res://window_knock.gd").new()
var bridge_trial:=preload("res://bridge_trial.gd").new()
var cup_mend:=preload("res://cup_mend.gd").new()
var ring_fit := preload("res://ring_fit.gd").new()
var lamp_bench:=preload("res://lamp_bench.gd").new()
var repair_drawer:=preload("res://repair_drawer.gd").new()
var tray_trace := preload("res://tray_trace.gd").new()
var wick_glass := preload("res://wick_glass.gd").new()
var lamp_marks:=preload("res://lamp_marks.gd").new()
var fieldbook:=preload("res://skiff_fieldbook.gd").new()
var ford:=preload("res://bridge_ford.gd").new()
var cast_off:=preload("res://skiff_cast_off.gd").new()
var skiff:=preload("res://river_skiff.gd").new()
var mooring:=preload("res://ferry_mooring.gd").new()
var ferry_cargo:=preload("res://ferry_cargo.gd").new()
var gangway:=preload("res://mill_gangway.gd").new()
var helm:=preload("res://ferry_helm.gd").new()
var ferry_seats:=preload("res://ferry_seats.gd").new()
var net_haul:=preload("res://net_haul.gd").new()
var landing:=preload("res://landing_lamp.gd").new()
var fit:=preload("res://mill_lamp_fit.gd").new()
var returned_bite:=preload("res://returned_bite.gd").new()
var serving:=preload("res://supper_serving.gd").new()
var whistle:=preload("res://family_whistle.gd").new()
var umbrella:=preload("res://eaves_umbrella.gd").new()
var pocket:=preload("res://pocket_roll.gd").new()
var lattice_gate:=preload("res://lattice_gate.gd").new()
var handoff:=preload("res://hand_to_person.gd").new()
var stub:=preload("res://ferry_ticket.gd").new()
var seed_rain:=preload("res://seed_rain.gd").new()
var seeds:=preload("res://balsam_seeds.gd").new()
var garden:=preload("res://eaves_garden.gd").new()
var lost_scoop:=preload("res://bridge_lost_scoop.gd").new()
var piling_lines:=preload("res://piling_lines.gd").new()
var piling:=preload("res://piling_rubbing.gd").new()
var testimony:=preload("res://witness_chart.gd").new()
var hoop:=preload("res://bridge_hoop.gd").new()
var table_echo:=preload("res://table_echo.gd").new()
var shared_tea:=preload("res://shared_tea.gd").new()
var tea_counter:=preload("res://tea_counter.gd").new()
var egret_run := preload("res://egret_run.gd").new()
var wayslip:=preload("res://wayside_slip.gd").new()
var family_map:=preload("res://family_river_map.gd").new()
var travel_bundle:=preload("res://travel_bundle.gd").new()
var chestnuts:=preload("res://caltrop_yoke.gd").new()
var cat_pounce:=preload("res://cat_pounce.gd").new()
var cat_greeting:=preload("res://cat_greeting.gd").new()
var cat_stool:=preload("res://cat_stool.gd").new()
var threshold:=preload("res://hold_door.gd").new()
var field_guide:=preload("res://field_guide.gd").new()
var fish_jamb:=preload("res://fish_jamb.gd").new()
var door_wedge:=preload("res://door_wedge.gd").new()
var float_sketchbook:=preload("res://float_sketchbook.gd").new()
var rail_sieve:=preload("res://rail_sieve.gd").new()
var bridge_listen:=preload("res://bridge_listen.gd").new()
var duck_duet:=preload("res://duck_duet.gd").new()
var duck_course:=preload("res://duck_course.gd").new()
var bowl_setting:=preload("res://bowl_setting.gd").new()
var fry:=preload("res://tofu_fry.gd").new()
var tofu:=preload("res://tofu_scale.gd").new()
var fog_ferry:=preload("res://fog_ferry.gd").new()
var ferry_knock:=preload("res://ferry_knock.gd").new()
var tide_inquiry:=preload("res://tide_inquiry.gd").new()
var tide_window:=preload("res://tide_window.gd").new()
var rubbing:=preload("res://tide_rubbing.gd").new()
const Loft=preload("res://dye_loft.gd")
var loft_pane:=preload("res://loft_pane.gd").new()
var loft_look:=0
var shed_trace := preload("res://shed_trace.gd").new()
var shed_joint:=1
var shed_zoom:=false
var shed_line:=""
var cart_pull:=preload("res://cart_pull.gd").new()
var roll_time:=0.0
var roll_offset:=Vector2.ZERO
const Dye=preload("res://dye_workshop.gd")
var dye_rails:=preload("res://dye_rails.gd").new()
var cloth_station:=0
var cloth_line:=""
var swatch:=preload("res://swatch_table.gd").new()
var swatch_face:=false
var swatch_lift:=false
const Sketch=preload("res://return_sketch.gd")
var sketch_mode:=""
var sketch_subject:=""
var sketch_pick:=0
var sketch_lift:=-1
var sketch_hint_level:=0
var sketch_reveal:=0.0
var sketch_back:=false
var sketch_line:=""
const Wharf=preload("res://wharf_life.gd")
var cat_jump:=0.0
const Mill=preload("res://paper_mill.gd")
var crossing_time:=0.0
var look_view:=""
var sight:=preload("res://mill_sight.gd").new()
var light_sheet:=preload("res://light_sheet.gd").new()
var follow_path:Array[Vector2]=[]
var follow_foot:=Vector2.ZERO
var last_trail:=Vector2.ZERO
var previous_foot:=Vector2.ZERO
var trail_length:=0.0
var follow_facing:=0
const FOLLOW_GAP:=48.0
const Map=preload("res://places.gd")
const Story=preload("res://episode.gd")
const View=preload("res://view.gd")
const KEYS={"walk_w":[KEY_A,KEY_LEFT],"walk_e":[KEY_D,KEY_RIGHT],"walk_n":[KEY_W,KEY_UP],"walk_s":[KEY_S,KEY_DOWN]}
const Hints=preload("res://hints.gd")
const Notebook=preload("res://notebook.gd")
const Chart=preload("res://town_chart.gd")
const Conversation=preload("res://conversation_panel.gd")
const Guide=preload("res://wayfinding.gd")
const Excursion=preload("res://excursion.gd")
var bell_cat:=preload("res://bell_cat.gd").new()
var family_letter:=preload("res://family_letter.gd").new()
var hearth_cuff:=preload("res://hearth_cuff.gd").new()
var bamboo_inlet:=preload("res://bamboo_inlet.gd").new()
var market_lock:=preload("res://market_lock.gd").new()
var hailing_scarf:=preload("res://hailing_scarf.gd").new()
var mother_walk:=preload("res://mother_walk.gd").new()
var sill_net:=preload("res://sill_net.gd").new()
var mill_rope:=preload("res://mill_rope_match.gd").new()
var lamp_fiber:=preload("res://lamp_fiber.gd").new()
var bank_hook:=preload("res://bank_hook.gd").new()
var greeting:=preload("res://street_greeting.gd").new()
var local_spots:Dictionary={}
var prompts := preload("res://walk_prompt.gd").new()
var scene_walk:=preload("res://scene_walk.gd").new()
var chosen_spot:=""
const Mark=preload("res://map_mark.gd")
var map_mark:Dictionary={}
var guide_target:=""
var guide_note:=""
var chart_index:=0
var chart_thread := preload("res://chart_thread.gd").new()
var bird_time:=0.0
var bird_just_landed:=false
const SPEED=198.0
var room:="home"
var hero:=Vector2(372,575)
var previous_hero:=hero
var drawn_hero:=hero
var facing:=0
var screen:="title"
var world:Dictionary=Story.START.duplicate()
var notes:Array=[]
var told:Dictionary={}
var active:="hands"
var known_save:Dictionary={}
var save_path:="user://short_v3.cfg"
var main_save_path:=""
var sample_index:=-1
var sample_replay:=false
var sample_turns:={}
var sample_backs:={}
var sample_error:=""
var sample_saves: Array[bool] = []
const Samples=preload("res://sample_stories.gd")
var closing:=false
var seen_end:=false
var muted:=false
var focus:=0
var talk_scroll := preload("res://talk_scroll.gd").new()
var again := preload("res://talk_again.gd").new()
var talk_group:=0
var talk_first:=0
var talk_lists:Array=[]
var talk_fold:=""
var last_action:=""
var show_minimap:=true
var warming_first_room:=false
var last_ui_room:=""
var last_ui_screen:=""
var last_ui_hero:=Vector2.INF
var last_ui_cam:=Vector2.INF
var last_ui_anchor:=false
var last_ui_leg:=""
var last_ui_place:=""
var last_ui_cue:=""
var last_ui_hearing:=false
const DEFAULT_DISPLAY_SYNC:=false
const SYNC_LABEL:="帧率　屏幕同步"
const LIMIT_LABEL:="帧率　锁定 60 帧"
var sync_to_display:bool=DEFAULT_DISPLAY_SYNC
var muted_on_disk:=false
var retry_save:=false
var writer:=preload("res://save_writer.gd").new()
var picture := preload("res://scene_resolution.gd").new()
var scene_view:=preload("res://world_view.gd").new()
var minimap:=preload("res://minimap.gd").new()
var source:=""
var options:Array=[]
var lines:Array=[]
var speaker:=""
var after:=""
var note_scroll:=0
var folded_note:=""
var pair_index:=-1
var journal_leaf := preload("res://journal_leaf.gd").new()
var journal_page:=0
var hint_level:=0
var hint_topic:=""
var reading_hint:=false
var came_from:="walk"
var hold:=false
var moving:=false
var running:=false
var walk_time:=0.0
var age:=0.0
var beat:=0.0
var float_left:=0.0
var motion:=""
var motion_time:=0.0
var fade:=0.0
var cam:=Vector2.ZERO
var zoom_factor:=1.0
var hotspots:Array=[]
var notice:=""
var show_first_steps:=false
var notice_time:=0.0
var willow_title:=preload("res://willow_heading.gd").new()
var map_arrival:=""
var step_distance:=0.0
var renderer:=View.new()
var dusk_lamp := preload("res://dusk_lamp.gd").new()
var music:=AudioStreamPlayer.new()
var steps:=AudioStreamPlayer.new()
var sound:=AudioStreamPlayer.new()
var knocking:=preload("res://bridge_sound.gd").new()
func _ready()->void:
	var cmd:=OS.get_cmdline_user_args()
	var bench_out:=""
	if cmd.size()==2 and cmd[0]=="--frame-test" and cmd[1].is_absolute_path():
		bench_out=cmd[1];save_path=bench_out+".scratch.cfg"
	get_window().min_size=Vector2i(800,450)
	get_tree().auto_accept_quit=false
	for action in KEYS:
		if not InputMap.has_action(action):InputMap.add_action(action)
		for code in KEYS[action]:
			var e:=InputEventKey.new();e.physical_keycode=code;InputMap.action_add_event(action,e)
	main_save_path=save_path
	writer.path=ProjectSettings.globalize_path(save_path)
	scene_view.g=self;add_child(scene_view);scene_view.hide()
	picture.start(self)
	glance.z_index=2;add_child(glance)
	renderer.g=self;renderer.z_index=3;add_child(renderer)
	renderer.add_child(dusk_lamp)
	minimap.g=self;minimap.z_index=1;add_child(minimap);minimap.hide()
	for n in [music,steps,sound,knocking,whistle,skipping.bells.sound]:add_child(n)
	music.stream=preload("res://assets/water_night.ogg");music.stream.loop=true;music.volume_db=-18;music.play()
	steps.volume_db=-14;sound.volume_db=-11
	load_slot()
	apply_frame_pacing()
	AudioServer.set_bus_mute(0,muted)
	if bench_out!="":
		var bench=preload("res://frame_test.gd").new()
		bench.output=bench_out;add_child(bench)
	call_deferred("prepare_first_room")

# Warm the actual fonts and canvas primitives at the current window scale, behind the
# opaque title, for one frame. Starting immediately always takes precedence.
func prepare_first_room()->void:
	if DisplayServer.get_name()=="headless":return
	if screen=="title" and not closing:
		RenderingServer.frame_post_draw.connect(warm_title,CONNECT_ONE_SHOT)

func warm_title()->void:
	if screen!="title" or closing or not is_inside_tree():return
	hotspots=Map.objects(room,world)
	zoom_factor=1.08;cam=camera_target()
	warming_first_room=true
	scene_view.sync();minimap.sync();renderer.queue_redraw()
	RenderingServer.frame_post_draw.connect(finish_warming,CONNECT_ONE_SHOT)

func finish_warming()->void:
	warming_first_room=false
	if closing or not is_inside_tree():return
	scene_view.sync();minimap.sync();renderer.queue_redraw()

func play_foley(stream:AudioStream)->void:
	sound.stream=stream;sound.play()

func hush()->void:
	whistle.quiet()
	for n in [music,steps,sound,knocking,skipping.bells.sound]:n.stop()
func shutdown()->void:
	if closing:return
	if screen=="shared_tea":shared_tea.rest(self)
	if screen=="tea_counter":tea_counter.set_down(self)
	if screen=="ford":ford.record(self)
	if screen=="net_haul":net_haul.rest_hand();net_haul.keep(self)
	if screen=="sill_net":sill_net.record(self)
	if screen=="mill_rope_match":mill_rope.remember(self)
	if screen=="lamp_fiber":lamp_fiber.keep(self)
	if screen=="skiff_cast_off":cast_off.keep(self)
	if screen=="river_skiff":skiff.keep(self)
	if screen=="mill_gangway":gangway.keep(self)
	if screen=="family_letter":family_letter.keep(self)
	if screen=="hearth_cuff":hearth_cuff.keep(self)
	if screen=="bamboo_inlet":bamboo_inlet.keep(self)
	if screen=="market_lock":market_lock.keep(self)
	if screen=="ferry_helm":helm.keep(self)
	if screen=="carp_steamer":steamer.keep(self)
	if screen=="ferry_cargo":ferry_cargo.keep(self)
	if screen=="ferry_mooring":mooring.keep(self)
	closing=true;persist();hush();set_process(false);set_physics_process(false)
	await get_tree().create_timer(.20).timeout
	get_tree().quit()
func apply_frame_pacing()->void:
	if DisplayServer.get_name()=="headless":return
	Engine.max_fps=0 if sync_to_display else 60
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if sync_to_display else DisplayServer.VSYNC_DISABLED)

func load_slot(source_path:="")->bool:
	if source_path=="":source_path=save_path
	for path in [source_path,source_path+".bak"]:
		var cfg:=ConfigFile.new()
		if cfg.load(path)!=OK:continue
		var v=cfg.get_value("episode","data",{})
		if not v is Dictionary or v.get("id")!=Story.ID or v.get("room","") not in Map.NAMES:continue
		if not v.get("pos") is Vector2 or not v.get("world") is Dictionary:continue
		known_save=v;muted=cfg.get_value("episode","muted",false)==true
		sync_to_display=v.get("display_sync",DEFAULT_DISPLAY_SYNC)==true
		muted_on_disk=muted;writer.preserve_backup=path.ends_with(".bak");return true
	return false

func return_to_title()->void:
	persist()
	if writer.poll(true)!=OK:
		retry_save=true;screen="walk";alert("存档写入失败，稍后再回标题。");return
	if save_path!=main_save_path:
		sample_index=-1;sample_replay=false
		save_path=main_save_path;writer.path=ProjectSettings.globalize_path(save_path)
		known_save={};writer.preserve_backup=false
		muted=false;muted_on_disk=false;sync_to_display=DEFAULT_DISPLAY_SYNC
		load_slot()
		AudioServer.set_bus_mute(0,muted);apply_frame_pacing()
	screen="title";focus=0

func persist()->void:
	if screen=="roll_cart":return
	if screen in ["title","overwrite","samples"]:return
	if screen=="door_wedge":door_wedge.save(self)
	if screen=="bridge_listen":world["bridge_rail_ear"]=bridge_listen.ear
	if screen=="stone_skip" and skipping.boat.active:skipping.boat.save(self,skipping)
	if screen=="duck_duet":duck_duet.snapshot(self)
	if screen=="duck_course":duck_course.snapshot(self)
	if screen=="repair_fit":repair_drawer.snapshot(self)
	if screen=="bowl_setting":bowl_setting.snapshot(self)
	if screen=="tofu_fry":fry.snapshot(self)
	hoop.keep(self);kite.keep(self)
	bell_cat.capture(self)
	mother_walk.capture_state(self)
	var data:={"id":Story.ID,"version":1,"room":room,"pos":hero,"dir":facing,"world":world.duplicate(true),"notes":notes.duplicate(),"told":told.duplicate(),"active":active,"float_left":float_left,"seen_end":seen_end,"show_minimap":show_minimap,"guide_target":guide_target,"guide_note":guide_note,"map_mark":map_mark.duplicate()}
	if folded_note!="":data["folded_note"]=folded_note
	if sync_to_display!=DEFAULT_DISPLAY_SYNC:data["display_sync"]=sync_to_display
	if walking_with_father():data["companion"]={"foot":follow_foot,"trail":PackedVector2Array(follow_path),"facing":follow_facing}
	if not retry_save and known_save==data and muted_on_disk==muted:return
	retry_save=false
	known_save=data;muted_on_disk=muted
	# Replays keep their in-memory state for room changes, but queue
	# no disk writes. This also protects the backup on focus loss or exit.
	if not sample_replay:writer.submit({"data":data,"muted":muted})

func _exit_tree()->void:
	if writer.poll(true)!=OK:push_error("未能完成写档")
func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready():
		bridge_trial.paused=false
		if screen=="seed_rain":seed_rain.pause=false
		wayslip.prints.pear.paused=false
		returned_bite.frozen=false;rice_split.frozen=false;hearth_cuff.frozen=false;hailing_scarf.paused=false;rail_sieve.paused=false;bridge_listen.paused=false;duck_duet.paused=false;sill_net.paused=false;door_wedge.paused=false;duck_course.frozen=false;fry.still=false;umbrella.unfocused=false;seeds.paused=false;skipping.paused=false;kite.unfocused=false;vat.paused=false;jianzi.unfocused=false;window_knock.paused=false;tea_sight.asleep=false;cat_pounce.frozen=false
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		journal_leaf.cup.held=false
		journal_leaf.link.reset()
		if journal_leaf.link.available(self):renderer.queue_redraw()
		journal_leaf.echo.stop(self)
		journal_leaf.music.stop(self)
		journal_leaf.wind.stop(self)
		dusk_lamp.tow.release()
		dusk_lamp.notes.release()
		cart_pull.let_go(self,true)
		if screen=="swatch":swatch.thread.held=false;renderer.queue_redraw()
		if screen=="cloth":dye_rails.clear();renderer.queue_redraw()
		if screen=="loft_window":loft_pane.settle(self,loft_look)
		cat_pounce.rest_input();cat_pounce.frozen=true
		if screen=="sandal_mend":sandal.rest();sandal.remember(self)
		tea_sight.release();tea_sight.asleep=true
		window_knock.taps.clear();window_knock.paused=true
		if screen=="bridge_trial":bridge_trial.paused=true;sound.stop()
		jianzi.unfocused=true;jianzi.rest()
		if screen=="shuttlecock":persist()
		vat.paused=true;vat.drag=""
		if screen=="paper_vat":persist()
		if screen=="float_sketchbook":float_sketchbook.grip=-1
		if screen=="rail_sieve":rail_sieve.rest(self);rail_sieve.paused=true
		if screen=="bridge_listen":
			bridge_listen.song.stop(self,bridge_listen)
			bridge_listen.release();bridge_listen.paused=true;knocking.stop();sound.stop();persist()
		if screen=="duck_duet":duck_duet.rest();duck_duet.paused=true;persist()
		if screen=="sill_net":sill_net.cancel();sill_net.paused=true;sill_net.record(self);persist()
		if screen=="sightline":sight.carry.cancel();renderer.queue_redraw()
		if screen=="lamp_fit":fit.let_go()
		if screen=="mill_rope_match":mill_rope.grip="";mill_rope.remember(self)
		if screen=="lamp_fiber":lamp_fiber.release();lamp_fiber.keep(self)
		if screen=="bank_hook":bank_hook.loosen(self)
		if scene_walk.lamp_trip.origin.is_finite(): scene_walk.lamp_trip.reset()
		voice_focus.clear()
		if screen=="scene_glance":glance.close(self)
		kite.release();kite.unfocused=true
		umbrella.dragging=false;umbrella.unfocused=true
		scene_walk.stop();scene_walk.hover_id="";handoff.cancel();pocket.edge.close();greeting.reply.close()
		whistle.quiet();renderer.queue_redraw()
		if screen=="bag":pocket.cancel()
		if screen=="witness_chart":
			testimony.dragging=-1
			testimony.pair.cancel()
		if screen=="scoop_seam":lost_scoop.keep(self)
		if screen=="piling_lines":piling_lines.rest(self)
		if screen=="piling_rubbing":piling.rest(self)
		if screen=="eaves_garden":garden.rest(self)
		if screen=="balsam_pod":seeds.focus_lost(self)
		if screen=="ticket_light":ticket_light.grip="";ticket_light.remember(self)
		if screen=="supper_serving":serving.stop_drag()
		if screen=="returned_bite":returned_bite.freeze()
		if screen=="rice_split":rice_split.frozen=true;rice_split.cancel();persist()
		if screen=="rice_wrap":rice.cancel();persist()
		if screen=="ferry_tickets":stub.dragging=false;stub.remember(self)
		if screen=="seed_rain":seed_rain.release();seed_rain.pause=true
		if screen=="balsam_sow":seeds.picked=false
		if screen=="lattice_gate":lattice_gate.cancel(self)
		if screen=="table_echo":table_echo.rest(self)
		if screen=="shared_tea":shared_tea.rest(self)
		if screen=="tea_counter":tea_counter.focus_lost(self)
		if screen=="family_map":family_map.cancel()
		if screen=="travel_bundle":travel_bundle.cancel()
		if screen=="caltrop_yoke":chestnuts.drag_side=-1
		if screen=="ford":ford.charge=-1
		if screen=="cat_greeting":cat_greeting.focus_lost()
		if screen=="cat_stool":cat_stool.dragging=false;cat_stool.restore(self)
		if screen=="paper_boat":paper_boat.drop_grip(self);renderer.queue_redraw()
		if screen=="petal_press":petal_press.cancel();renderer.queue_redraw()
		if screen=="paper_current":paper_current.rest(self);renderer.queue_redraw()
		if screen=="mill_gangway":gangway.rest(self)
		if screen=="family_letter":family_letter.cancel_press();family_letter.keep(self)
		if screen=="hearth_cuff":hearth_cuff.frozen=true;hearth_cuff.release();hearth_cuff.keep(self)
		if screen=="bamboo_inlet":bamboo_inlet.rest(self);renderer.queue_redraw()
		if screen=="market_lock":market_lock.rest(self);renderer.queue_redraw()
		if screen=="ferry_helm":helm.rest(self)
		if screen=="carp_steamer":steamer.rest(self)
		if screen=="hold_door":threshold.release();threshold.paused=true;persist()
		if screen=="fish_jamb":fish_jamb.tracing=false
		if screen=="door_wedge":door_wedge.silk.tug.stop();door_wedge.hand="";door_wedge.paused=true;persist()
		if screen=="duck_course":duck_course.rest(self)
		bowl_setting.drag_from_room=false;bowl_setting.cancel(self)
		talk_scroll.cancel()
		wayslip.matching.cancel()
		wayslip.canopy.reset()
		if wayslip.prints.fish.active:wayslip.prints.fish.rest();renderer.queue_redraw()
		if wayslip.prints.bridge.active:wayslip.prints.bridge.rest()
		if wayslip.prints.pear.active:wayslip.prints.pear.release();wayslip.prints.pear.paused=true
		wayslip.carp.dragging=false
		wayslip.moon.release()
		if egret_run.active() and egret_run.mode!=egret_run.SCORE:
			egret_run.drop_hold()
			egret_run.frozen=true
			renderer.queue_redraw()
		stub.corner.release()
		if screen=="tofu_fry":fry.rest(self)
		if screen=="tofu_scale":tofu.cancel();tofu.save(self)
		if screen=="fog_ferry":fog_ferry.pause(self)
		if screen=="live_fish_pen":fish_pen.rest_hand()
		if screen=="quay_fishing":fishing.rest()
		if screen=="stone_skip":skipping.rest();skipping.paused=true;persist()
		heel_trail.drag="";heel_walk.rubbing=false
		home_window.grip=false;window_study.dragging=false
		net_mend.hand.release()
		shed_trace.release()
		west_catch.held=west_catch.ObjectAt.NONE
		ribbon.dragging=false
		bridge_trial.clear_grip()
		if screen=="cup_mend":cup_mend.dragging=false;renderer.queue_redraw()
		if screen=="ring_fit":ring_fit.release();renderer.queue_redraw()
		if screen=="lamp_bench":
			lamp_bench.cancel()
			renderer.queue_redraw()
		if screen=="hail_scarf":hailing_scarf.paused=true;hailing_scarf.rest()
		repair_drawer.cancel(self)
		if screen=="paper":light_sheet.cancel();renderer.queue_redraw()
		lamp_marks.release_grip()
		wick_glass.release()
		tray_trace.reset()
		chart_thread.cancel(self)
		if screen=="skiff_fieldbook":fieldbook.rest(self);renderer.queue_redraw()
		if screen=="skiff_cast_off":cast_off.rest(self)
		if screen=="river_skiff":skiff.brake(self);skiff.bird.quiet_inputs()
		if screen=="ferry_seats":ferry_seats.switch.cancel();renderer.queue_redraw()
		if screen=="ferry_cargo":ferry_cargo.dragging=false;ferry_cargo.keep(self)
		if screen=="ferry_mooring":mooring.cancel_grip(self)
		if screen=="net_haul" and (net_haul.gripping or net_haul.hauling):
			net_haul.rest_hand();net_haul.keep(self)
		landing.release_pull()
		tide_window.dragging=false
		rubbing.release_pad()
		prompts.reset()
		release_plank();running=false;minimap.cancel_map_key()
func begin(fresh:bool,by_window:=false)->void:
	umbrella.pulse=0;umbrella.checked_zone=-1;umbrella.dragging=false;umbrella.unfocused=false
	board.reset_motion()
	greeting.clear();greeting.heard.clear()
	greeting.fresh_doorstep=fresh
	var v:Dictionary={} if fresh else known_save
	if fresh and by_window:v={"pos":Vector2(341,478),"dir":3}
	world=Story.START.duplicate()
	world.merge(v.get("world",{}).duplicate(true),true)
	garden.restore(self)
	notes=v.get("notes",["night"]).duplicate();told=v.get("told",{}).duplicate()
	var fold = v.get("folded_note","")
	folded_note=fold if fold is String and notes.has(fold) and Notebook.ENTRIES.has(fold) else ""
	active=v.get("active","hands");float_left=float(v.get("float_left",0));seen_end=v.get("seen_end",false)
	show_minimap=v.get("show_minimap",true)
	map_mark=Mark.restore(self,v.get("map_mark",{}))
	guide_target=v.get("guide_target","")
	guide_note=v.get("guide_note","")
	if guide_target=="street" and notes.has(guide_note) and guide_note in ["gate_fish","caught_mothers_hoop","rolled_bridge","old_ford","cat_hand"]:
		guide_target=Notebook.entry(self,guide_note)[2]
	if not Guide.choices(self).has(guide_target):guide_target=""
	if testimony.visit_index(self) < 0 and not testimony.Walk.guiding(self):
		if not notes.has(guide_note) or not Notebook.ENTRIES.has(guide_note) or Notebook.entry(self,guide_note)[2]!=guide_target:guide_note=""
	hint_level=0;hint_topic="";motion_time=0;beat=0;hold=false;running=false
	room=v.get("room","home")
	var at:Vector2=v.get("pos",Map.SPAWN[room])
	punt.reset()
	chestnuts.reset_swing()
	if world.get("punt_aboard",false) and (room!="marsh" or not punt.floatable(at)):
		world.erase("punt_aboard")
		if room=="marsh":at=punt.POSTS[punt.dock(world)]
	if room=="home" and not Map.on_floor(room,at,world):at=Map.Supper.clear_foot(self,at)
	enter(room,at if punt.aboard(self) or Map.on_floor(room,at,world) else Map.SPAWN[room],int(v.get("dir",0)),v.get("companion",{}))
	if room=="street" and world.get("ford_crossing") is Dictionary:ford.restore(self);return
	if room=="street" and world.get("bamboo_passage") is Dictionary:bamboo_inlet.open(self);return
	if room=="street" and world.has("market_passage"):market_lock.open(self);return
	if world.get("boarding",false):
		if world.has("ferry_at_helm"):helm.open(self);return
		if world.get("own_mooring",false):mooring.open(self,true)
		else:Mill.land(self)
		return
	if world.has("skiff_afloat"):
		if room==skiff.ROOMS[skiff.dock(world)]:skiff.open(self);return
		world.erase("skiff_afloat");persist()
	show_first_steps=fresh
func enter(target:String,p:Vector2,dir:int,companion:Variant={})->void:
	if egret_run.active():egret_run.close(self)
	whistle.quiet()
	if target!=room and room=="street" and screen not in ["title","overwrite","samples"]:
		hoop.volley.end(self);hoop.keep(self,true);world.erase("kite_flight")
	show_first_steps=false
	chestnuts.leaving(self,target)
	if target!=room and screen not in ["title","overwrite","samples"] and mother_walk.mode in ["hand","waiting"]:mother_walk.capture_state(self)
	var put_bowl_down:bool=room=="home" and target!="home" and Map.Supper.where(world)=="hand"
	if put_bowl_down:world.erase("rice_place")
	scene_walk.stop();scene_walk.hover_id="";handoff.cancel();pocket.edge.close();prompts.reset()
	greeting.clear();chosen_spot=""
	testimony.pending = -1
	ticket_light.pending = false
	release_plank();knocking.end_listening();knocking.stop()
	var family_enters:bool=target=="home" and world.get("rescued",false) and not world.get("father_home",false)
	if target=="home" and world.get("rescued",false):world["father_home"]=true
	scene_view.scene_room=""
	if room!=target:board.reset_motion()
	if target!="hinge":world.erase("board_from")
	if target!="marsh":world.erase("punt_aboard")
	room=target;hero=p;previous_hero=p;drawn_hero=p;facing=dir;moving=false;screen="walk";focus=0
	source="";after="";lines.clear();fade=.22;notice_time=0;step_distance=0
	hoop.enter(self);kite.restore(self)
	bell_cat.enter(self)
	mother_walk.enter(self)
	hotspots=Map.objects(room,world);local_spots.clear()
	for b in hotspots:local_spots[b.id]=b
	if walking_with_father():
		reset_companion(p)
		if companion is Dictionary and not companion.is_empty():restore_companion(companion)
	if punt.aboard(self):punt.seat_companion(self)
	bird_time=0;bird_just_landed=false;cat_jump=0
	zoom_factor=.94 if room in Map.OUTDOORS else 1.08
	steps.stream=preload("res://assets/step_stone.wav") if room in Map.OUTDOORS and room!="shed" else preload("res://assets/step_wood.wav")
	cam=camera_target();persist()
	if put_bowl_down:alert("临出门，阿澄把饭碗搁回门边的矮凳。")
	var gap_waiting:bool=family_enters and world.get("door_wedge_gap",0.)>0. and notes.has("door_left_ajar")
	if gap_waiting:
		fact("door_came_home");play_foley(door_wedge.TAP)
	if family_enters and door_wedge.silk.tied(self):
		fact("swallow_welcome")
		var both:=notes.has("paired_thread")
		alert("爹拨了拨布燕。「你跟娘一边一只，把我盼回来了。」" if both else "爹用指尖托住布燕。「你先到家，替我认了门啊。」",4.5)
		persist()
	elif gap_waiting:
		var welcome:String=door_wedge.breadth(world.door_wedge_gap)
		alert("爹扶住门框：「这线光一直给我留着呀。」" if welcome=="一线光" else ("爹伸手试了试门缝：「一掌宽，正好握住门边。」" if welcome=="一掌宽" else "爹慢慢跨过门槛：「留得好，脚不用侧着挤了。」"),4.2);persist()
func refresh_sketch_spots()->void:
	# The companion's foot can be halfway around a corner when the chart changes.
	hotspots=Map.objects(room,world);local_spots.clear()
	for b in hotspots:local_spots[b.id]=b
	if walking_with_father():local_spots.father.p=follow_foot
	if room=="street":local_spots[hoop.ID].p=hoop.foot
	if mother_walk.location==room and local_spots.has("mother"):local_spots.mother.p=mother_walk.foot
	scene_view.scene_room=""
	renderer.queue_redraw()

func camera_target(foot:Vector2=drawn_hero)->Vector2:
	var visible:=Vector2(960,540)/zoom_factor
	var size:Vector2=Map.SIZE[room];var p:=foot-visible*.5-Vector2(0,54)
	if room=="tea" or room=="street":p=scene_walk.Front.frame(self,p)
	if screen=="bank_hook":p=bank_hook.CENTRE-visible*.5
	if screen=="ford":p+=Vector2(70*ford.direction,52)
	for i in 2:p[i]=(size[i]-visible[i])*.5 if visible[i]>=size[i] else clampf(p[i],0,size[i]-visible[i])
	return p
func can_stand(p:Vector2)->bool:
	if not Map.on_floor(room,p,world):return false
	for b in hotspots:
		if b.id=="father" and walking_with_father():continue
		if b.id=="mother" and mother_walk.location==room and (mother_walk.hand.lets_pass(self) or p.distance_squared_to(b.p)>hero.distance_squared_to(b.p)):continue
		if b.person and p.distance_squared_to(b.p)<21*21:return false
	return true
const REACH_SQUARED:=78.0*78.0

func closest()->Dictionary:
	if not chosen_spot.is_empty():
		var selected:Dictionary=local_spots.get(chosen_spot,{})
		if not selected.is_empty() and hero.distance_squared_to(selected.p)<REACH_SQUARED:return selected
		chosen_spot=""
	return nearest_spot()

func nearest_spot()->Dictionary:
	var near:Dictionary={};var distance:=REACH_SQUARED
	for b in hotspots:
		if b.id=="father" and walking_with_father():continue
		var d:=hero.distance_squared_to(b.p)
		if d<distance:near=b;distance=d
	if near.is_empty() and walking_with_father() and hero.distance_squared_to(follow_foot)<78*78:return local_spots.father
	return near
func has_neighbor(b:Dictionary)->bool:
	for spot in hotspots:
		if spot.id!=b.id and hero.distance_squared_to(spot.p)<REACH_SQUARED:return true
	return false

func next_spot(current:Dictionary)->Dictionary:
	if current.is_empty():return {}
	# Walk the stable map order; changing distance by one step will not reorder the options.
	var index:=hotspots.find(current)
	for offset in range(1,hotspots.size()):
		var next:Dictionary=hotspots[(index+offset)%hotspots.size()]
		if hero.distance_squared_to(next.p)<REACH_SQUARED:
			return next
	return {}

func cycle_spot()->void:
	if hold:return
	var next:=next_spot(closest())
	if not next.is_empty():chosen_spot=next.id

func walking_with_father()->bool:
	return world.get("walking_home",false) and not world.get("father_home",false) and local_spots.has("father")

func reset_companion(at:Vector2)->void:
	follow_path.clear();follow_foot=at;previous_foot=at;last_trail=hero
	trail_length=at.distance_to(hero);follow_facing=facing;local_spots.father.p=at
	if trail_length>.001:follow_path.append(hero)

func restore_companion(saved:Dictionary)->void:
	var foot=saved.get("foot")
	var trail=saved.get("trail")
	if not foot is Vector2 or not trail is PackedVector2Array or trail.size()>128:return
	if not Map.on_floor(room,foot,world):return
	var last:Vector2=foot
	var length:=0.0
	for p in trail:
		if not Map.on_floor(room,p,world):return
		length+=last.distance_to(p);last=p
	if length>140 or last.distance_squared_to(hero)>1:return
	follow_foot=foot;previous_foot=foot;follow_path.assign(trail);trail_length=length
	local_spots.father.p=foot;follow_facing=clampi(int(saved.get("facing",facing)),0,3)

func follow_step()->void:
	if not walking_with_father():return
	var step:=last_trail.distance_to(hero)
	if step<=.001:return
	# A corner stays in the trail until both walkers have passed it.
	if follow_path.size()>=2 and (last_trail-follow_path[-2]).normalized().dot((hero-last_trail)/step)>.99999:
		follow_path[-1]=hero
	else:follow_path.append(hero)
	last_trail=hero;trail_length+=step
	var remaining:=minf(step,maxf(0,trail_length-FOLLOW_GAP))
	while remaining>.001 and not follow_path.is_empty():
		var next:Vector2=follow_path[0]
		var distance:=follow_foot.distance_to(next)
		var used:=minf(remaining,distance)
		follow_foot=follow_foot.move_toward(next,used)
		remaining-=used;trail_length-=used
		if distance-used<.001:follow_path.pop_front()
	var delta:=follow_foot-previous_foot
	if delta.length_squared()>.001:
		follow_facing=(2 if delta.x>0 else 1) if absf(delta.x)>absf(delta.y) else (0 if delta.y>0 else 3)
	local_spots.father.p=follow_foot

func _physics_process(dt:float)->void:
	if fish_pen.trail.time>=0.:fish_pen.trail.step(self,dt)
	previous_hero=hero;previous_foot=follow_foot
	moving=false
	if screen!="walk" or hold or minimap.aiming or scene_walk.hem.net:
		kite.release()
		if scene_walk.destination.is_finite():scene_walk.stop()
		return
	if egret_run.active() and (egret_run.frozen or egret_run.mode==egret_run.SCORE):return
	hoop.tick(self,dt)
	umbrella.step(self,dt)
	bell_cat.step(self,dt)
	mother_walk.step(self,dt)
	var v:=greeting.reply.movement(Input.get_vector("walk_w","walk_e","walk_n","walk_s"))
	if kite.steering():v=kite.steer(self,v)
	if punt.aboard(self):punt.move(self,dt,v);return
	var travel:=SPEED*(1.6 if running else 1.0)*dt
	if egret_run.active():travel=egret_run.speed()*dt
	if mother_walk.hand.joined(self):travel=mother_walk.hand.SPEED*dt
	if chestnuts.carrying(self):travel*=.83
	var step:=v*travel
	if v.length_squared()<.01:
		step=scene_walk.step(self,travel)
		if step.is_zero_approx():
			if egret_run.active():egret_run.tick(self,dt)
			kite.step(self,Vector2.ZERO,dt)
			chestnuts.motion(self,Vector2.ZERO,dt)
			if room=="hinge":board.pressing=false
			return
		v=step.normalized()
	elif scene_walk.destination.is_finite():scene_walk.stop()
	facing=(2 if v.x>0 else 1) if absf(v.x)>absf(v.y) else (0 if v.y>0 else 3)
	var before:=hero
	if can_stand(hero+Vector2(step.x,0)):hero.x+=step.x
	if can_stand(hero+Vector2(0,step.y)):hero.y+=step.y
	if room=="hinge":board.move(self,before,v)
	if room=="court":Map.Court.after_move(self)
	if room=="alley" and Map.Stair.after_step(self,before):return
	if show_first_steps and hero.distance_squared_to(Map.SPAWN.home)>24*24:
		show_first_steps=false;renderer.queue_redraw()
	kite.step(self,hero-before,dt)
	chestnuts.motion(self,hero-before,dt)
	var d:=before.distance_to(hero)
	if scene_walk.destination.is_finite() and d<.001:
		scene_walk.stop();alert("前头挡住了。",1.2)
	moving=d>.01;walk_time+=d/135.0;step_distance+=d
	if egret_run.active():egret_run.tick(self,dt)
	if step_distance>48:
		step_distance=0
		if room=="street":seeds.Bloom.across(self)
		if room=="hinge":
			steps.stream=preload("res://assets/step_wood.wav") if board.DECK.has_point(hero) else preload("res://assets/step_stone.wav")
		if room=="quay":
			var surface:=preload("res://assets/step_wood.wav") if hero.y>=633 else preload("res://assets/step_stone.wav")
			if steps.stream!=surface:steps.stream=surface
		steps.play()
	if moving:
		Wharf.step_away(self)
		follow_step()
		# A guided walk ends at a threshold. Only direct movement may cross it.
		if egret_run.active() or not scene_walk.pin_id.is_empty(): return
		var exit_id:=Excursion.crossed(room,hero,v)
		if exit_id!="":travel(exit_id);return
	if egret_run.active():return
	if room=="street":
		if absf(hero.x-1454)<24 and hero.y<=407 and world.gate_open:Story.run(self,"enteralley")
		elif v.y<-.7 and hero.y<404 and absf(hero.x-317)<42:enter("home",Vector2(383,862),3)
		elif v.y<-.7 and hero.y<404 and absf(hero.x-1233)<42:enter("tea",Vector2(383,862),3)
	elif room in ["home","tea"] and hero.y>974 and v.y>.7:door("exit")
func _process(dt:float)->void:
	if journal_leaf.music.age>=0. or journal_leaf.music.lit>=0:journal_leaf.music.tick(self,dt)
	if journal_leaf.wind.age>=0.:journal_leaf.wind.tick(self,dt)
	if journal_leaf.echo.age>=0.:journal_leaf.echo.tick(self,dt)
	if net_mend.sheet:net_mend.sync(self)
	if screen=="shed_bench" and shed_trace.held:shed_trace.tick(self,dt)
	if wayslip.canopy.beat>0:wayslip.canopy.tick(self,wayslip,dt)
	if wayslip.prints.fish.active:wayslip.prints.fish.tick(self,dt)
	if wayslip.prints.bridge.active:wayslip.prints.bridge.tick(self,dt)
	if wayslip.prints.pear.active:wayslip.prints.pear.tick(self,dt)
	if wayslip.impression.id>=0:wayslip.impression.tick(self,wayslip,dt)
	if screen=="tea_moon":wayslip.moon.tick(self,dt)
	dusk_lamp.advance(self,dt)
	if screen=="bowl_setting":
		bowl_setting.touch.tick(bowl_setting,self,dt)
		bowl_setting.sun.advance(bowl_setting,self,dt)
	cat_pounce.advance(self,dt)
	sandal.advance(self,dt)
	tea_sight.advance(self,dt)
	window_knock.advance(self,dt)
	jianzi.advance(self,dt)
	vat.advance(self,dt)
	age+=dt
	if screen=="rail_sieve" and not rail_sieve.paused:rail_sieve.age+=minf(dt,.25);renderer.queue_redraw()
	if screen=="bridge_listen":bridge_listen.tick(self,dt);renderer.queue_redraw()
	if screen=="sill_net":sill_net.tick(self,dt);renderer.queue_redraw()
	if screen=="lamp_fit" and fit.lifting:fit.settle(dt);renderer.queue_redraw()
	if screen=="bank_hook":bank_hook.tick(self,dt);renderer.queue_redraw()
	if tray_trace.busy():tray_trace.tick(self,dt)
	if screen=="wick_glass" and (wick_glass.key_held or wick_glass.fading>0):
		wick_glass.tick(self,dt)
		renderer.queue_redraw()
	if screen=="lamp_bench" and lamp_bench.busy(self):
		lamp_bench.tick(self,dt)
		renderer.queue_redraw()
	if screen=="lamp_marks":lamp_marks.tick(self,dt)
	if screen=="lamp_fiber" and lamp_fiber.motion!=0:lamp_fiber.tick(self,dt);renderer.queue_redraw()
	whistle.tick(self,dt)
	if screen=="seed_rain":seed_rain.tick(self,dt)
	if screen=="balsam_pod" and seeds.animating():
		seeds.tick(self,dt)
		renderer.queue_redraw()
	if screen in ["eaves_garden","balsam_pod"] or (screen=="walk" and room=="street" and world.get("tried_eaves",false) and not notes.has("balsam_eaves")):
		garden.tick(self,dt)
		if screen=="eaves_garden":renderer.queue_redraw()
	if screen=="piling_lines":piling_lines.tick(self,dt)
	if screen=="piling_rubbing" and (piling.direction!=0 or piling.thread.held):piling.tick(self,dt);renderer.queue_redraw()
	if screen=="table_echo" and (table_echo.playing>=0 or table_echo.phase>0.):
		table_echo.tick(self,dt)
		renderer.queue_redraw()
	if screen=="shared_tea":shared_tea.tick(self,dt);renderer.queue_redraw()
	if screen=="tea_counter":tea_counter.tick(self,dt);renderer.queue_redraw()
	if screen=="walk" and punt.aboard(self):renderer.queue_redraw()
	if screen=="home_window":home_window.tick(self,dt)
	elif screen=="sill_frame":home_window.age+=dt;renderer.queue_redraw()
	if screen=="reed_hide":reed_hide.advance(dt);renderer.queue_redraw()
	if screen=="mill_gangway":gangway.step(self,dt);renderer.queue_redraw()
	if screen=="carp_steamer":steamer.tick(self,dt);renderer.queue_redraw()
	if screen=="stone_skip":skipping.advance(self,dt)
	if screen=="hold_door":threshold.tick(self,dt);renderer.queue_redraw()
	if screen=="door_wedge" and not door_wedge.paused:
		if door_wedge.silk.tug.tilting():
			door_wedge.silk.tug.tick(self,dt)
			renderer.queue_redraw()
		if door_wedge.wind:
			door_wedge.tick(self,dt)
			renderer.queue_redraw()
		elif door_wedge.slip.moving(door_wedge):
			door_wedge.slip.animate(dt)
			renderer.queue_redraw()
	if screen=="duck_duet":duck_duet.tick(self,dt);renderer.queue_redraw()
	if screen=="duck_course":duck_course.tick(self,dt);renderer.queue_redraw()
	if screen=="tofu_fry":fry.tick(self,dt);renderer.queue_redraw()
	if screen=="tofu_scale":tofu.tick(self,dt);renderer.queue_redraw()
	if screen=="fog_ferry":fog_ferry.tick(self,dt);renderer.queue_redraw()
	if screen=="live_fish_pen":fish_pen.tick(self,dt);renderer.queue_redraw()
	if screen=="quay_fishing" and not fishing.print_page.active:fishing.tick(self,dt);renderer.queue_redraw()
	if screen=="west_catch":renderer.queue_redraw()
	if screen=="bridge_trial":
		bridge_trial.tick(self,dt);renderer.queue_redraw()
	if screen=="ferry_knock":ferry_knock.advance(self,dt)
	if screen=="rubbing":rubbing.tick(self,dt)
	if screen=="board_pin":board.pin_tick(self,dt)
	if screen=="caltrop_yoke":
		chestnuts.advance(world,dt);renderer.queue_redraw()
	if screen=="ford":
		var remaining:=minf(dt,.4)
		while remaining>.00001 and screen=="ford":
			var step:=minf(remaining,.035);ford.tick(self,step);remaining-=step
		renderer.queue_redraw()
	if screen=="cat_greeting":cat_greeting.tick(self,dt);renderer.queue_redraw()
	if screen=="family_letter":family_letter.tick(dt);renderer.queue_redraw()
	if screen=="returned_bite" and not returned_bite.finished and not returned_bite.frozen:
		returned_bite.step(self,dt)
		renderer.queue_redraw()
	if screen=="rice_split":rice_split.step(self,dt);renderer.queue_redraw()
	if screen=="hearth_cuff":hearth_cuff.step(self,dt);renderer.queue_redraw()
	if screen=="bamboo_inlet" and not bamboo_inlet.paused:
		bamboo_inlet.step(self,dt)
		renderer.queue_redraw()
	if screen=="market_lock" and not market_lock.paused:
		market_lock.step(self,dt)
		renderer.queue_redraw()
	if screen=="ferry_helm":helm.tick(self,dt);renderer.queue_redraw()
	if screen=="skiff_fieldbook" and fieldbook.animating():
		fieldbook.tick(self,dt)
		renderer.queue_redraw()
	if screen=="skiff_cast_off":cast_off.tick(dt);renderer.queue_redraw()
	if screen=="river_skiff" and not skiff.sight.reading:
		skiff.update(self,dt);renderer.queue_redraw()
	if screen=="petal_press":petal_press.tick(self,dt)
	if screen=="paper_current" and paper_current.moving():
		paper_current.tick(self,dt)
		renderer.queue_redraw()
	if screen=="ferry_cargo":ferry_cargo.tick(dt);renderer.queue_redraw()
	if screen=="ferry_mooring":mooring.update(self,dt);renderer.queue_redraw()
	if screen=="ferry_seats" and ferry_seats.switch.settle(ferry_seats,dt):renderer.queue_redraw()
	if screen=="ferry_seats" and ferry_seats.progress<1:
		ferry_seats.progress=minf(1,ferry_seats.progress+dt/.48);renderer.queue_redraw()
	if screen=="net_haul" and net_haul.tick(dt):renderer.queue_redraw()
	if screen=="hail_scarf":hailing_scarf.step(self,dt)
	if screen=="landing_lamp":
		landing.advance(self,dt);renderer.queue_redraw()
	if screen=="sketch" and sketch_mode=="look" and not sketch_line.is_empty() and sketch_reveal<1.0:
		sketch_reveal=minf(1,sketch_reveal+dt/.42);renderer.queue_redraw()
	if screen=="roll_cart":
		if cart_pull.held:cart_pull.guide(self,dt)
		elif cart_pull.rolling_back:cart_pull.rewind(self,dt)
		else:Loft.advance(self,dt)
	if cat_jump>0 and screen=="walk":cat_jump=maxf(0,cat_jump-dt)
	if screen=="crossing":
		crossing_time+=dt
		if crossing_time>=6.5:
			if world.get("own_mooring",false):mooring.open(self,true)
			else:Mill.land(self,true)
		renderer.queue_redraw()
	elif screen=="arriving":
		crossing_time+=dt
		if crossing_time>=3.8:Mill.finish_arrival(self)
		renderer.queue_redraw()
	drawn_hero=previous_hero.lerp(hero,clampf(Engine.get_physics_interpolation_fraction(),0,1)) if screen=="walk" else hero
	if screen=="ford":drawn_hero.y-=ford.rise + (0.0 if ford.charge<0 else -3.0*minf(1,ford.charge/.35))
	var previous_notice:=notice_time
	var previous_fade:=fade
	if writer.task_id!=-1 and writer.poll()!=OK:
		retry_save=true;alert("存档写入失败",4)
	if screen not in ["title","pause","overwrite","ending","samples"]:
		fade=maxf(0,fade-dt);notice_time=maxf(0,notice_time-dt);motion_time=maxf(0,motion_time-dt)
		bird_just_landed=false
		if bird_time>0:
			bird_time=maxf(0,bird_time-dt)
			if bird_time<=0:
				bird_just_landed=true
		if screen=="walk" and not egret_run.active() and not punt.aboard(self) and guide_target!="" and Guide.room_for(self,guide_target)==room:
			var point:Dictionary=guided_spot()
			var guest := testimony.visit_index(self)
			if guest >= 0 and (point.is_empty() or not testimony.can_visit(self, guest)):
				if not testimony.heard(self, guest): alert("这会儿找不到" + testimony.NAMES[guest] + "，改日再问。")
				guide_target = ""
				guide_note = ""
				refresh_open_hint()
				persist()
			elif not point.is_empty() and (guide_target != Mark.ID or point.id == Mark.ID) and scene_walk.at_pin(self, point.id):
				if guide_target==Mark.ID:Mark.focus_on_arrival(self)
				if guest >= 0 and point.id == testimony.PEOPLE[guest]:
					testimony.pending = guest
					testimony.ask.hover=false
					greeting.clear()
					alert("",0.)
				elif guide_note=="ticket_fibre" and point.id=="boatwoman" and ticket_light.may_ask(self):
					ticket_light.pending = true
					alert("E　问沈娘渡条里的鱼尾纹",3)
				else:
					alert("已到 · "+route_name(),3)
					if guide_target==Mark.ID:map_arrival=map_mark.get("landmark","")
				guide_target="";guide_note="";refresh_open_hint();persist()
		if screen!="journal" and (screen!="rail_sieve" or not rail_sieve.paused):
			Channel.advance(self,dt)
			if room=="street" and world.drift=="moving":StoneSong.tick(self)
		if room=="hinge" and screen!="board_pin":board.advance(self,dt)
		if knocking.listening:
			if screen!="walk" or not knocking.can_hear(hero):knocking.end_listening()
			elif knocking.pulse>0:
				knocking.pulse=maxf(0,knocking.pulse-dt)
				if knocking.pulse==0:renderer.queue_redraw()
		if room=="street" and not hold and screen not in ["bridge_trial","bridge_listen","journal"]:
			var past:=beat;beat=fmod(beat+dt,2.1)
			if beat<past or (past<.40 and beat>=.40):
				knocking.strike(self,beat<past)
		if not cart_pull.held:cam=cam.lerp(camera_target(),1-exp(-dt*10))
	greeting.update(self,dt)
	if room=="street" or willow_title.showing():willow_title.tick(self,dt)
	if screen!="walk" and pocket.edge.opened():pocket.edge.close()
	scene_view.sync(dt)
	var old_route:int=minimap.walking_route.revision
	var was_expanded:bool=minimap.cached_expanded
	var visiting:bool=screen=="walk" and not scene_walk.folded_visit.is_empty()
	if visiting or (kite.tending() and screen=="walk"):
		minimap.visible=false
	else:
		minimap.sync(dt)
	if wayslip.stride>0. or wayslip.tucked or (moving and room=="street"):wayslip.travel(self,dt)
	if visiting or egret_run.active() or greeting.reply.opened or kite.tending():
		minimap.visible=false
		scene_view.pin_steps.visible=false
	else:
		scene_view.pin_steps.sync(self)
	prompts.sync_song(self)
	var leg:=fixed_heading_leg()
	var same_leg:=leg!="" and last_ui_leg==leg
	var change_screen:bool=screen!=last_ui_screen or room!=last_ui_room
	var redraw:=change_screen or egret_run.active() or kite.changed_grip()
	if leg!=last_ui_leg or was_expanded!=minimap.expanded or (old_route!=minimap.walking_route.revision and not same_leg):redraw=true
	last_ui_leg=leg
	if screen=="walk":
		if change_screen or hero!=last_ui_hero or cam.distance_squared_to(last_ui_cam)>.04:
			if not same_leg and not kite.tending():redraw=motion_changes_hud() or redraw
			last_ui_hero=hero;last_ui_cam=cam
		if (previous_notice>0 and notice_time<=0) or previous_fade>0:redraw=true
	if redraw:renderer.queue_redraw()
	last_ui_screen=screen;last_ui_room=room

# CanvasItem retains previous draw commands. Only prompts attached to the world
# move with the camera. The position arrow has its own node on the minimap.
# During a guided crossing the footsteps, swallow, and minimap have
# their own layers. The stationary title only changes at a new leg.
func fixed_heading_leg()->String:
	if screen!="walk" or room!="loft" or guide_target=="" or scene_walk.pin_id=="":return ""
	if scene_walk.points.is_empty() or minimap.expanded or not glance.available(self):return ""
	if active!="hands" or greeting.speaker!="" or wayslip.available(self) or pocket.edge.opened():return ""
	return scene_walk.pin_id

func motion_changes_hud()->bool:
	var anchored:bool=scene_walk.destination.is_finite() or not closest().is_empty() or greeting.speaker!=""
	var place:String=renderer.place_title()
	var cue:String=Guide.cue(self) if guide_target.is_empty() else ""
	var hearing:bool=room=="street" and knocking.can_hear(hero)
	var changed:=anchored or last_ui_anchor or not guide_target.is_empty() or knocking.listening or place!=last_ui_place or cue!=last_ui_cue or hearing!=last_ui_hearing
	last_ui_anchor=anchored;last_ui_place=place;last_ui_cue=cue;last_ui_hearing=hearing
	return changed or (not wayslip.tucked and wayslip.available(self) and wayslip.drawn_offset!=wayslip.paper_offset(self))
func alert(msg:String,t:=3.2)->void:
	map_arrival=""
	notice=msg;notice_time=t;renderer.queue_redraw()
func refresh_open_hint()->void:
	if screen=="journal" and journal_page==0 and reading_hint:
		show_hint(false);renderer.queue_redraw()

func fact(id:String)->void:
	if not notes.has(id):notes.append(id)
func say(who:String,first:String,second:="",next:="")->void:
	voice_focus.clear()
	landing.trip = ""
	again.person=""
	speaker=who;lines=[first];after=next
	if second!="":lines.append(second)
	screen="talk";focus=0;moving=false
func dialogue_key(k: Key) -> void:
	voice_focus.clear()
	if k==KEY_TAB and again.available(self):again.more(self);return
	if k==KEY_P and wayslip.Match.invitation(self):
		lines.clear();after=""
		wayslip.take(self,"west")
		return
	if k==KEY_O and skiff.can_fetch_shen(self):
		lines.clear()
		screen="walk"
		scene_walk.fetch_shen(self)
		return
	if renderer.Narration.follow(self,k):return
	if whistle.learning(self) and k in [KEY_ESCAPE,KEY_E,KEY_ENTER,KEY_SPACE]:whistle.quiet()
	if k==KEY_T and fry.invited(self):fry.open(self);return
	if k==KEY_T and tofu.at_vendor(self):tofu.open(self);return
	if k==KEY_F and lamp_fiber.invited(self):lamp_fiber.follow(self);return
	if k==KEY_F and paper_current.invited(self):paper_current.follow(self);return
	if k==KEY_F and repair_drawer.invited(self):repair_drawer.visit(self);return
	if k==KEY_F and not landing.phrase(self).is_empty():landing.follow(self);return
	if k==KEY_F and lamp_bench.invited(self):lamp_bench.follow(self);return
	if k==KEY_F and Map.Sill.next_stop(self):Map.Sill.go(self);return
	if k==KEY_F and fish_jamb.invited(self):fish_jamb.follow(self);return
	if k==KEY_F and door_wedge.invited(self):door_wedge.follow(self);return
	if k==KEY_F and window_knock.original(self):window_knock.open(self);return
	if k==KEY_F and not stub.phrase(self).is_empty():
		var asking:=again.person
		stub.ask(self)
		if screen=="talk" and not asking.is_empty() and asking==source:again.person=asking
		return
	if k==KEY_B and testimony.speech(self):testimony.open(self,"talk");return
	if k==KEY_ESCAPE:
		lines.clear();after="";screen="walk";return
	if k==KEY_R and journal_leaf.link.spoken(self):
		journal_leaf.link.compare(self)
		return
	if k==KEY_R and present_to(source):return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:advance()

func advance()->void:
	lines.pop_front()
	if not lines.is_empty():return
	var follow:=after;after="";screen="walk"
	if follow=="caltrop_leaf":greeting.after_gift(self);return
	if follow=="hearth_cuff":hearth_cuff.open(self);return
	if follow!="":choices(follow)
	if follow=="lamp_detail" and last_action=="ring:ask" and renderer.inspecting_hand_lamp():focus=1
func prepare_options(id:String)->void:
	tray_trace.reset()
	# A direct item handoff also rebuilds the menu. Never reuse someone
	# else's old conversation list for it.
	talk_lists=[]
	talk_scroll.cancel()
	source=id;options=Story.entries(self,id)
	stub.menu(self,id);rice.menu(self,id);vat.menu(self,id)
	mother_walk.menu(self)
	family_letter.menu(self,id)
	travel_bundle.menu(self,id)
	family_map.menu(self,id)
	whistle.menu(self,id)
	umbrella.menu(self,id)
	wayslip.menu(self,id)
	tea_counter.menu(self,id)
	shared_tea.menu(self,id)
	if id=="mother" and notes.has("shuttle_ring"):options.append(["告诉娘毽子落进粉圈了","shuttle:mother"])
	if id=="teaman" and room=="tea":
		options.append(["站到茶伯的窗边看水","teasight:open"])
		if notes.has("tea_window_shaving") or notes.has("tea_window_float"):options.append(["说起临桥那扇窗下的漂物","teasight:report"])
	tofu.menu(self,id);fog_ferry.menu(self,id);lost_scoop.menu(self,id);piling_lines.menu(self,id);cat_pounce.menu(self,id);sandal.menu(self,id)
	window_knock.menu(self,id)
	if id=="mother" and not float_sketchbook.sheets(self).is_empty():options.append(["跟娘摊开红布木浮的行水画","float_sketch:home"])
	jianzi.partner.menu(self,id)
	hoop.volley.menu(self,id)
	if id=="douzi" and notes.has("gate_fish"):options.append(["问他格门背后的小鱼","lattice:child"])
	skiff.post.menu(self,id)
	if id=="boatwoman" and chestnuts.at_quay(self):options.push_front(["把菱角送给沈娘","chestnut_give"])
	if id=="mother" and room=="home" and steamer.available(world):
		# Keep the opening question and show the fish on the first page,
		# even if you walked home by hand or left the pot partway through.
		options.insert(mini(1,options.size()),["接着照看灶上的鱼" if world.has("carp_steaming") else "把西渡的鲫鱼带到灶边","steam_carp"])
	if id=="tea_paper":
		options=[["看柜边这张拓片","see_rubbing"],["把拓片收回手记" if rubbing.saved(world).is_empty() else "用手记里的拓片来换","take_rubbing"]]
		if not rubbing.saved(world).is_empty() and not rubbing.saved(world,"tide_shop_print").is_empty():
			options.append(["把两张拓片并排看","compare_rubbings"])
	if id=="mother" and room=="home" and notes.has("kite_span"):options.append(["问娘窗里有没有看见纸燕","kite_window"])
	if id=="boatwoman" and room=="street" and notes.has("ticket_fibre"):
		var question := ["问沈娘渡条里的鱼尾纹","ticket_stock"]
		if ticket_light.pending and ticket_light.may_ask(self): options.push_front(question)
		else: options.append(question)
	if id=="boatwoman" and room=="street" and notes.has("skip_three"):options.append(["问沈娘水上三只铃的来历","skip_chimes"])
	if id=="boatwoman" and room=="street" and notes.has("skipping_arch"):options.append(["问沈娘听得见桥洞里的水漂吗","skip_echo"])
	if id=="boatwoman" and room=="street" and (notes.has("heel_quay") or notes.has("heel_walk_west")):
		options.append(["问沈娘这行鞋印是谁的","heel_witness"])
	if id=="boatwoman" and room=="street":options.append(["借小划子认水路" if not world.get("borrowed_skiff",false) else "问起那条小划子","skiff:borrow"])
	if id=="boatwoman" and room=="street" and not world.get("rescued",false):options.append(["再试一回头缆" if world.get("learned_mooring",false) else "跟沈娘学抛头缆","mooring:practice"])
	if id=="boatwoman" and room=="street" and notes.has("fiber") and fit.carried(world):options.append(["请沈娘摸摸断绳磨亮的那面","fiber:witness"])
	if id=="boatwoman" and room=="street" and window_study.owns(self):options.append(["把窗前画的那一角指给沈娘看","sill:show"])
	if id=="boatwoman" and room=="street" and (notes.has("sill_woman") or notes.has("sill_float")):
		options.append(["问起窗里瞧见的西渡","sill_ferry"])
	if id=="boatwoman" and room=="street" and not world.lamp and not world.get("landing_partner",false):options.append(["和沈娘一起下兜网","landing:invite"])
	if id=="teaman":
		options.append(["从后窗看见的是谁？","quay:witness"])
		if not board.locked(world):options.append(["请茶伯到后渠扶绳","board:invite"])
	if id=="boatwoman":
		if told.get("ferry_knock",false):options.append(["问刚才那三下船声","ferry_reply"])
		if not rubbing.tide_letter(world).is_empty():
			options.append(["把水尺笺摊给沈娘看","read_tide_letter"])
			options.append(["指着笺上的一处问她","point_tide_letter"])
		options.append(["陈家的青边船是谁借的？","quay:lender"])
	if id=="boatwoman" and notes.has("shed_patch"):options.append(["说起网里的两截红线","shed:talk"])

func choices(id:String)->void:
	prepare_options(id)
	if options.is_empty():detail(id);return
	Conversation.prepare(self)
	screen="interact";focus=0
	testimony.focus_topic(self, id)
	if id=="boatwoman": ticket_light.pending=false
func travel(id:String)->void:
	if room=="court" and not str(world.get("yard_load","")).is_empty():
		alert("手上还托着染坊的东西。我得先安顿好。");return
	var to:Array=Excursion.EXITS[id]
	enter(to[0],to[1],to[2])

func door(id:String)->void:
	match id:
		"home","tea":enter(id,Vector2(383,858),3)
		"exit":
			var left_home:=room=="home"
			enter("street",Vector2(317 if left_home else 1233,465),0)
			if left_home:greeting.home_doorstep(self)
		"gateback":
			if world.gate_open:enter("street",Vector2(1444,477),0)
			else:
				world.gate_open=true;fact("insidebar");say("阿澄","原来是根横闩。从里面一抬，格门就往水街开了。");persist()
		"backdoor":
			if world.shortcut:enter("alley",Vector2(510,621),0)
			else:say("阿澄","门扇被外侧的挂钩拉住了，只推得动半寸。")
func detail(id:String)->void:
	if id=="home" and threshold.available(self):threshold.open(self);return
	if id==Map.Sill.ID or (id=="home" and local_spots.has(Map.Sill.ID)):Map.Sill.greet(self);return
	if id==repair_drawer.ID:repair_drawer.open(self);return
	if id=="exit" and room=="home":door_wedge.open(self);return
	if id=="chair" and bowl_setting.may_open(self):bowl_setting.open(self);return
	if id==tofu.HOME:tofu.inspect(self);return
	if id==fog_ferry.ID:fog_ferry.speak(self);return
	if id==fish_pen.ID:fish_pen.open(self);return
	if lost_scoop.use(self,id):return
	if id==jianzi.ID:jianzi.open(self);return
	if id==kite.ID:kite.borrow(self);return
	if id==vat.ID:vat.open(self);return
	if id==rice.ID:rice.open(self);return
	if id==skipping.ID:skipping.open(self);return
	if id==stub.ID:stub.corner.open(self);return
	if id in seeds.PLACES:seeds.visit(self,seeds.PLACES.find(id));return
	if id==wayslip.prints.pear.JAR:wayslip.prints.pear.visit(self);return
	if id=="eaves_flower":garden.open(self);return
	if id=="witness_post":testimony.inspect_post(self);return
	if id==hoop.ID:say("阿澄","铁圈上的红线头都磨白了。桥那头还有一道粉线。");return
	if id=="plank":bridge_trial.open(self);return
	if id=="tea_paper":Story.run(self,"see_rubbing");return
	if id=="ferry_board":
		if world.get("ferry_board_up",false) and local_spots.has("boatwoman"):
			ferry_knock.open(self);return
		say("阿澄","桩上刻着两行字：「候船立牌，南阶上船。」木柄都叫人握光了。");return
	if room=="court" and id.begins_with("yard_"):Map.Court.inspect(self,id);return
	if room=="hinge" and id.begins_with("board_"):board.inspect(self,id);return
	if id=="teaman" and board.helping(world):say("阿澄","茶盏还热着。茶伯已经到后渠扶绳去了。");return
	if id=="inlet" and world.rag:Channel.open_knot(self);return
	if id=="channel_slabs":Channel.slabs(self);return
	if id=="channel_south":say("阿澄","低阶上有一道水留下的白印。下面的浅窝能兜住漂来的东西。");return
	if id=="drift_west":west_catch.open(self);return
	if id=="outlet" and Channel.at_mouth(self):Channel.outlet(self);return
	if id in ["quay_tag","quay_bench","tea_sill"]:quay.open(self,id);return
	if id in ["quay_gate","alley_quay"]:
		say("阿澄","栅条后就是后巷。横木已经抬起来了。" if world.get("quay_unlatched",false) else "横木搭在巷里那侧的墙眼上。");return
	if id=="rice_bench":say("阿澄","门缝里钻进一股风。矮凳就在风口，碗沿摸着已经凉了。" if Map.Supper.where(world)=="bench" else "矮凳上还留着一圈水印。");return
	if id=="lamp" and not world.lamp:landing.open(self,"look");return
	if id=="scoop_post":say("阿澄","下一级木阶拴着个竹圈。网袋沉在水里，提缆一直牵到沈娘脚边。");return
	if id=="shed_table":Map.Shed.open_bench(self);return
	if id=="shed_net":say("阿澄","下纲拴着一串铅坠，挽到池边的桩上，就能腾出晒网的木板。" if not world.get("shed_net_up",false) else "湿网挽在桩边，水一滴滴落回船池。");return
	if id=="shed_boat":Map.Shed.mooring(self);return
	if Sketch.LOOKOUTS.has(id) or Sketch.BOARDS.has(id):Sketch.see(self,id);return
	if id=="measure_cart":say("阿澄","木轮下压着两道磨亮的槽，一道从桌间出来，另一道折向前栏。");return
	if id=="loft_window":Loft.open_window(self);return
	if id in ["dyer","gauze_clip"]:Dye.open(self,1 if id=="gauze_clip" else 0);return
	if id in ["swatch_table","xiaoman"]:Dye.act(self,"swatch" if id=="swatch_table" else "chat");return
	if id in Wharf.LOOK:Wharf.observe(self,id);return
	if id in ["douzi","prow"] and room=="mill":Mill.act(self,"child_view" if id=="douzi" else "boat_view");return
	if id in Mill.LOOK:say("阿澄",Mill.LOOK[id]);return
	if id in ["father","chengsu","douzi"]:choices(id);return
	if id in Excursion.LOOK or id in Excursion.EXITS:Excursion.observe(self,id);return
	if id=="outlet":fact("mouth")
	if id=="bridge":Story.run(self,"bridge");return
	if id=="gate" and world.gate_open:say("阿澄","门闩已经抬起，巷内的石板一直通向右手边。");return
	if id=="bolt" and world.shortcut:say("阿澄","挂钩垂在门边，去茶铺只隔一扇门了。");return
	if id=="backdoor" and world.shortcut:say("阿澄","门缝里的挂钩已经垂下。");return
	if id=="lamp" and world.lamp:choices("lamp_detail");return
	if id in Story.DETAIL:say("阿澄",Story.DETAIL[id][0]);persist()
	elif id in ["home","tea","exit"]:alert("靠近门口按 E，"+str(local_spots[id].label)+"。")
	elif id=="gateback":say("阿澄","门闩就在手边，抬起来就能回水街。" if not world.gate_open else "过了这道门，就是东岸水街。")
func walk_action(k: Key) -> void:
	match k:
		KEY_SPACE:
			if testimony.Walk.ready(self,closest().get("id","")):testimony.Walk.resume(self)
			elif bowl_setting.first_offer(self): bowl_setting.begin_trip(self)
			elif scene_walk.lamp_trip.offered(self) and closest().get("id","")=="rack": scene_walk.lamp_trip.begin(self)
			else:mother_walk.hand.Boards.pace(self)
		KEY_E:
			if prompts.first_question(self):greeting.reply.choose(self,"ask")
			else:interact()
		KEY_F: cycle_spot()
		KEY_N,KEY_L:
			if k==KEY_N and bank_hook.available(self):bank_hook.enter(self)
			elif table_echo.beside(self,closest().get("id","")):
				source="mother"
				Story.run(self,"table_echo")
			elif bridge_listen.available(self): bridge_listen.open(self)
		KEY_R:
			var b:=closest()
			if seeds.Gift.ready(self,b.get("id","")):seeds.Gift.place(self,b.id);return
			if seed_rain.offered(self,b.get("id","")):seed_rain.enter(self,b.id);return
			if not b.is_empty() and (Sketch.LOOKOUTS.has(b.id) or Sketch.BOARDS.has(b.id)):
				source=b.id;Sketch.see(self,b.id)
			elif room=="street" and knocking.can_hear(hero) and (b.is_empty() or b.id=="bridge" or (knocking.listening and b.id not in ["plank","drift_west"])):
				knocking.toggle(self)
			elif not b.is_empty():source=b.id;detail(b.id)

func interact()->void:
	if punt.aboard(self):punt.action(self);return
	var near:=closest()
	if near.is_empty():return
	var id:String=near.id;source=id
	if id==Map.Sill.ID:Map.Sill.greet(self);return
	if id==repair_drawer.ID:repair_drawer.open(self);return
	if id==tofu.HOME:tofu.inspect(self);return
	if id==fog_ferry.ID:fog_ferry.speak(self);return
	if lost_scoop.use(self,id):return
	if id==wayslip.prints.pear.JAR:wayslip.prints.pear.visit(self);return
	if id=="eaves_flower":garden.open(self);return
	if id in seeds.PLACES:seeds.visit(self,seeds.PLACES.find(id));return
	if id==stub.ID:stub.take(self);return
	if id in ford.IDS:ford.begin(self,ford.IDS.find(id));return
	if id=="witness_post":testimony.inspect_post(self);return
	if id==jianzi.ID:jianzi.open(self);return
	if id==hoop.ID:hoop.action(self);return
	if id=="home_umbrella":umbrella.collect(self);return
	if id=="family_whistle":whistle.collect(self);return
	if id=="bundle_chest":travel_bundle.open(self,"home");return
	if id=="chestnut_yoke":chestnuts.unpack(self);return
	if id=="loose_caltrop":chestnuts.pickup(self);return
	if id=="river_skiff":skiff.from_bank(self);return
	if id in punt.IDS:punt.board(self,punt.IDS.find(id));return
	if id=="ferry_board":
		var raised:bool=world.get("ferry_board_up",false)
		if raised:world.erase("ferry_board_up")
		else:world["ferry_board_up"]=true
		play_foley(landing.WOOD)
		scene_view.refresh_fixtures()
		alert("招船板落回桩边，白布面收起来了。" if raised else "木销落进槽里。白布面竖过了石栏。")
		persist()
		return
	if id==kite.ID:kite.borrow(self);return
	if id==vat.ID:vat.open(self);return
	if id==rice.ID:rice.open(self);return
	if id==skipping.ID:skipping.open(self);return
	if id==fish_pen.ID:fish_pen.open(self);return
	if id=="fishing_rod":fishing.open(self);return
	if id in [heel_trail.HOME_ID,heel_trail.WEST_ID]:heel_trail.open(self);return
	if id=="home_window":home_window.open(self);return
	if room=="home" and Map.Supper.handle(self,id):return
	if id=="chair" and notes.has("rice_saved"):say("阿澄","饭碗扣在爹常坐的位置。三双筷子都摆齐了。");return
	if room=="court" and id.begins_with("yard_"):Map.Court.act(self,id);return
	if room=="hinge" and id.begins_with("board_"):board.act(self,id);return
	if id=="teaman" and board.helping(world):detail(id);return
	if id=="drift_west":Channel.west(self);return
	if id=="channel_slabs":Channel.slabs(self);return
	if id=="shed_table":Map.Shed.open_bench(self);return
	if id in ["quay_tag","quay_bench","tea_sill"]:quay.open(self,id);return
	if id in ["quay_gate","alley_quay"]:quay.back_gate(self,id=="alley_quay");return
	if id=="shed_net":Map.Shed.toggle(self);return
	if id=="shed_boat":Map.Shed.mooring(self);return
	if Sketch.LOOKOUTS.has(id) or Sketch.BOARDS.has(id):Sketch.see(self,id);return
	if id=="perch" and active=="hook" and not world.get("cat_home",false):say("阿澄","钩子离它远些。它在看的，是地上那条路。");return
	if id=="swatch_table":Dye.act(self,"swatch");return
	if id=="measure_cart":Loft.move_cart(self);return
	if id=="loft_window":Loft.open_window(self);return
	if id in Excursion.EXITS:
		travel(id);return
	if id in ["home","tea","exit","gateback","backdoor"]:door(id);return
	if id=="plank":
		hold=true;knocking.stop();knocking.first_strike=false;knocking.pulse=0;alert("木片压住了。听……那两下还响吗？",8);return
	if id=="lamp" and active=="hook" and not world.lamp:landing.open(self,"hook");return
	if id=="lamp" and world.lamp:choices("lamp_detail");return
	if id=="scoop_post" and not world.lamp:landing.open(self,"scoop");return
	if id=="upper" and active=="hook":Story.run(self,"high");return
	if id=="gateface" and active=="hook":say("阿澄","这里是实木，钩尖顶着门板。旁边的格孔能透光。");return
	if id=="gate" and active=="hook" and not world.gate_open:Story.run(self,"unlock");return
	if id=="inlet" and active=="float" and world.rag:Story.run(self,"launch");return
	if id=="bridge" and walking_with_father() and notes.has("plank"):
		say("陈和","这木片还响呢。","阿澄笑了。再过一次柳桥，她已经认得这两下声音。");return
	if id=="bridge":Story.run(self,"bridge");return
	choices(id)
func present_label(id:String)->String:
	if id==Map.Sill.ID:return Map.Sill.offer(self)
	if id=="boatwoman" and screen=="talk" and last_action=="showlamp" and speaker=="沈娘":return ""
	if screen=="talk" and id=="mother" and last_action=="motherlamp" and speaker=="阿芸":return ""
	if world.get("rescued",false) or (room=="mill" and id=="boatwoman"):return ""
	if id=="mother" and world.get("met_father",false):return "" if told.get("firsthand",false) else "给娘报平安"
	if id=="boatwoman" and world.lamp and world.get("lamp_seat","bag")=="bag":return "给沈娘看灯"
	if id=="mother":
		if notes.has("report"):return "" if told.has("mother") else "给娘报信"
		if world.identified:return "给娘看灯"
	if id=="teaman" and notes.has("water") and not told.has("teaman"):return "说起木浮"
	return ""

func present_to(id:String)->bool:
	if id==Map.Sill.ID:return Map.Sill.present(self)
	if present_label(id)=="":return false
	if id=="mother" and world.get("met_father",false):Mill.act(self,"tell_home");return true
	if id=="boatwoman" and world.lamp:Story.run(self,"showlamp");return true
	if id=="mother":
		if notes.has("report"):Story.run(self,"tellmother");return true
		if world.identified:Story.run(self,"motherlamp");return true
	if id=="teaman" and notes.has("water"):Story.run(self,"teafloat");return true
	return false
func release_plank()->void:
	prompts.holding = false
	if not hold:return
	hold=false;beat=2.08;fact("plank");alert("手一松，流水又推着木片拍桩。",4.2);persist()
func carried_items()->Array:
	var a:Array=["空手"]
	if window_study.owns(self):a.append(window_study.ITEM)
	if vat.owns(self):a.append(vat.ITEM)
	if rice.parcel(self):a.append(rice.ITEM)
	if world.get("swallow_kite",false):a.append(kite.ITEM)
	if world.get("oil_umbrella",false):a.append(Story.ITEMS.umbrella)
	if umbrella.stage(self)=="note":a.append(umbrella.NOTE)
	if umbrella.stage(self)=="packet":a.append(umbrella.PACKET)
	if world.hook:a.append("长钩")
	if world.lamp and world.get("lamp_seat","bag")=="bag":a.append("木托旧灯")
	if world.rag:a.append("红布木浮")
	if world.get("bell",false):a.append("小铜铃")
	if world.get("family_whistle",false):a.append(Story.ITEMS.whistle)
	if Needle.state(self)=="carried":a.append("朱线网梭")
	if world.get("quay_carp_basket",false):a.append(Story.ITEMS.carp)
	if world.get("travel_bundle",{}).get("sealed",false):a.append("蓝花包袱")
	if skiff.post.stage(self)=="carrying":a.append("小满的染样")
	if wayslip.has_paper(self):a.append("娘的指路笺")
	if tea_counter.own(self):a.append("扣盖的茶碗")
	if seeds.stock(world)>0:a.append(seeds.POCKET)
	for i in 2:
		if seeds.Gift.carried(self,i):a.append(seeds.Gift.GIFTS[i])
	if tofu.carrying(self):a.append(tofu.ITEM)
	if lost_scoop.carrying(self):a.append(lost_scoop.ITEM)
	if world.get("piling_lines_lent",false):a.append(piling_lines.ITEM)
	if world.get("lamp_pattern",false):a.append(repair_drawer.ITEM)
	if world.get("home_stub",false):a.append(stub.ITEM)
	return a
func use_carried(item:String)->void:
	if item==repair_drawer.ITEM:repair_drawer.compare(self,screen);return
	if item==tofu.ITEM:say("阿澄","棉线捆得紧。八两豆腐平托在荷叶里，回家交给娘。");return
	if item==lost_scoop.ITEM:say("阿澄","老竹子磨得很光。蓝线缠了三圈，竹口缺了一角。桥东茶铺的纸条上就是这么画的。" if world.get("scoop_notice_read",false) else "蓝线缠了三圈。竹子里面还粘着一片干茶叶，闻着有股炒青香。");return
	if item==window_study.ITEM:window_study.open(self,screen);return
	if item==vat.ITEM:vat.inspect(self);return
	if item==rice.ITEM:rice.inspect(self);return
	if item==stub.ITEM:stub.open(self,"bag" if screen=="bag" else "walk");return
	if item in seeds.Gift.GIFTS:say("阿澄",seeds.Gift.NOTES[seeds.Gift.GIFTS.find(item)]);return
	if item==seeds.POCKET:
		say("阿澄","布角里裹了%d粒凤仙籽。家门外和茶铺前各有一道松土的石缝。"%seeds.stock(world));return
	if item in [umbrella.NOTE,umbrella.PACKET]:umbrella.read(self);return
	if item=="扣盖的茶碗":say("阿澄",tea_counter.description(tea_counter.cup(self))+"，碗沿盖得稳稳的。递到人手里再揭盖。");return
	if item=="娘的指路笺":wayslip.take(self,wayslip.route(self));return
	if item=="小满的染样":say("阿澄","绳结扎得紧，口边露出一点靛蓝。小满在南市晾布架旁等它。");return
	if item=="蓝花包袱":
		var from_walk:=screen=="walk"
		travel_bundle.open(self,"bag")
		if from_walk:travel_bundle.return_screen="walk"
		return
	if active=="kite" and item!=kite.ITEM:kite.fold()
	active=Story.ITEMS.find_key(item);screen="walk";alert("手中 · "+item);persist()
func inspect_carried(item:String)->void:
	if item=="朱线网梭":
		say("阿澄","两股朱线绕着梭舌，另一头打了个小绳圈。正好能套在晒网架的木钉上。");return
	if item=="小铜铃":
		play_foley(preload("res://assets/little_bell.wav"));source="perch";say("阿澄","铃舌敲了一下。系着的那截蓝线，已经叫指尖捻软了。");return
	if item=="木托旧灯":choices("lamp_detail");return
func menu_items()->Array:
	match screen:
		"title":return dusk_lamp.notes.menu(known_save.is_empty(),OS.has_feature("web"))
		"skiff_pause":
			return Samples.pause_options(self,["继续划船","存档并回标题","打开声音" if muted else "关闭声音",
				SYNC_LABEL if sync_to_display else LIMIT_LABEL,picture.label()])
		"samples":return Samples.TITLES
		"overwrite":return ["保留存档","从头开始"]
		"pause":
			if world.has("ford_crossing"):return Samples.pause_options(self,["继续过汀步","回到出发的岸边","存档并回标题"])
			return Samples.pause_options(self,["继续行走","翻开手记","打开声音" if muted else "关闭声音","存档并回标题",SYNC_LABEL if sync_to_display else LIMIT_LABEL,picture.label()])
		"ending":return Samples.pause_options(self,["再沿河走走","坐下夹一筷菜","保存并回标题"])
		"interact":return options.map(func(x):return x[0])+["收手"]
		"bag":return carried_items()
	return []
func select()->void:
	var items:=menu_items()
	if focus<0 or focus>=items.size():return
	match screen:
		"title":
			if items[focus]=="退出游戏":shutdown()
			elif items[focus]=="从头开始":screen="overwrite";focus=0
			elif items[focus]=="水街片段":Samples.browse(self)
			elif items[focus]==dusk_lamp.notes.TITLE:dusk_lamp.notes.show(self)
			else:begin(items[focus]=="开始行走")
		"samples":Samples.open(self,focus)
		"overwrite":
			if focus==1:begin(true)
			else:screen="title";focus=0
		"bag":use_carried(items[focus])
		"interact":
			if focus==options.size():screen="walk"
			else:
				if local_spots.get(source,{}).get("person",false):
					var topic:=Conversation.topic_key(self,focus)
					if topic!="":told[topic]=true
				var who:=source
				var choice:=focus
				var action:String=options[focus][1]
				Story.run(self,action)
				again.begin(self,who,action,choice)
		"ending","pause","skiff_pause":
			match items[focus]:
				Samples.ALBUM,Samples.CLOSE_REPLAY:Samples.return_to_album(self)
				"继续过汀步":screen="ford"
				"回到出发的岸边":ford.leave(self,ford.origin)
				"继续划船":screen="river_skiff"
				"坐下夹一筷菜":serving.open(self)
				"继续行走","再沿河走走":screen="walk"
				"翻开手记":open_book()
				"打开声音","关闭声音":muted=not muted;AudioServer.set_bus_mute(0,muted);persist()
				picture.FULL,picture.LIGHT,picture.LOW:picture.switch(self)
				SYNC_LABEL,LIMIT_LABEL:
					sync_to_display=not sync_to_display
					apply_frame_pacing()
					persist()
				_:return_to_title()
func journal_key(k: Key) -> void:
	if k in [KEY_1,KEY_2] and journal_leaf.link.available(self):
		journal_leaf.link.choose(self,0 if k==KEY_1 else 1)
		return
	journal_leaf.link.reset()
	if k==KEY_L and journal_leaf.wind.entry(self):
		journal_leaf.wind.toggle(self)
		return
	journal_leaf.wind.stop(self)
	var music=journal_leaf.music
	if k==KEY_L and music.linked(self):
		music.follow(self)
		return
	if k==KEY_L and music.entry(self):
		music.play(self)
		return
	music.stop(self)
	if k in music.KEYS and music.entry(self):
		music.strike(self,music.KEYS.find(k))
		return
	if k==KEY_B and music.can_return(self):
		music.return_to_page(self)
		return
	music.source=""
	if k==KEY_L and (journal_leaf.echo.entry(self) or journal_leaf.echo.comparison(self)):
		journal_leaf.echo.play(self)
		return
	journal_leaf.echo.stop(self)
	if pair_index>=0:
		if k==KEY_T:
			journal_leaf.link.visit(self)
			return
		if k==KEY_V and journal_leaf.cup.available(self):
			journal_leaf.cup.open(self)
			return
		var linked:=Notebook.related(notes,current_note())
		if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN] and linked.size()>1:pair_index=posmod(pair_index+(-1 if k in [KEY_W,KEY_UP] else 1),linked.size())
		elif k in [KEY_R,KEY_ESCAPE,KEY_E,KEY_ENTER]:pair_index=-1
		elif k==KEY_TAB:screen=came_from;focus=0
		return
	if k in [KEY_TAB,KEY_ESCAPE,KEY_G]:screen=came_from;focus=0
	elif journal_page==1 and k in [KEY_T,KEY_HOME] and swatch.thread.made(self):swatch.thread.preview(self)
	elif journal_page==1 and k==KEY_F:Mark.leave(self)
	elif journal_page==1 and k==KEY_X:Chart.clear_selection(self)
	elif journal_page==1 and k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		var dir:Vector2={KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN}[k]
		Chart.select_in_direction(self,dir)
	elif journal_page==1 and k in [KEY_W,KEY_S]:chart_index=posmod(chart_index+(-1 if k==KEY_W else 1),Guide.choices(self).size())
	elif journal_page==1 and k in [KEY_E,KEY_ENTER]:pin_selection()
	elif journal_page==1 and k==KEY_O:Chart.depart(self)
	elif k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:journal_page=1-journal_page
	elif k==KEY_V and journal_page==0 and not reading_hint and current_note() in [journal_leaf.cup.NOTE,cup_mend.NOTE]:journal_leaf.cup.open(self)
	elif k==KEY_V and petal_press.entry(self):petal_press.open(self)
	elif journal_page==0 and not reading_hint and k==KEY_V and float_sketchbook.journal(self):float_sketchbook.open(self,"journal")
	elif journal_page==0 and not reading_hint and k==KEY_V and family_letter.journal_entry(self):family_letter.open(self,"journal")
	elif journal_page==0 and not reading_hint and k==KEY_V and fishing.print_page.journal_entry(self):fishing.print_page.browse(self)
	elif journal_page==0 and not reading_hint and k==KEY_V and fieldbook.journal_entry(self):fieldbook.album(self,"journal")
	elif reading_hint and k==KEY_O:journal_leaf.HintWalk.begin(self)
	elif reading_hint and k==KEY_R:reading_hint=false
	elif journal_page==0 and not reading_hint and k==KEY_B and piling.entry(self):piling.open(self,"journal")
	elif journal_page==0 and not reading_hint and k==KEY_B and testimony.entry(self):testimony.open(self,"journal")
	elif k==KEY_T:journal_leaf.Fold.begin(self)
	elif journal_page==0 and not reading_hint and k==KEY_F:fold_page()
	elif journal_page==0 and not reading_hint and k==KEY_J:turn_to_fold()
	elif not reading_hint and k==KEY_R and not Notebook.related(notes,current_note()).is_empty():pair_index=0
	elif not reading_hint and k in [KEY_E,KEY_ENTER]:revisit_note()
	elif k in [KEY_W,KEY_UP]:note_scroll=maxi(0,note_scroll-1)
	elif k in [KEY_S,KEY_DOWN]:note_scroll=mini(maxi(0,notes.size()-1),note_scroll+1)
	elif k==KEY_H:show_hint(journal_page==0)
	return

func open_book()->void:
	journal_leaf.link.reset()
	knocking.stop()
	journal_leaf.cup.close()
	journal_leaf.hover=Rect2()
	journal_leaf.music.source=""
	came_from=screen;screen="journal";journal_page=0;note_scroll=0;pair_index=-1;reading_hint=false
func current_note()->String:
	return str(notes[notes.size()-1-note_scroll]) if note_scroll<notes.size() else ""

func fold_page()->void:
	var id:=current_note()
	if not Notebook.ENTRIES.has(id):return
	folded_note="" if folded_note==id else id
	persist()

func turn_to_fold()->void:
	var index:=notes.find(folded_note)
	if index>=0:note_scroll=notes.size()-1-index

func route_name()->String:
	if testimony.Walk.guiding(self):return testimony.Walk.PLACE[guide_target]
	var guest := testimony.visit_index(self)
	if guest >= 0: return testimony.NAMES[guest]
	if guide_target==Mark.ID:
		var place:String=Map.NAMES[map_mark.room]
		if map_mark.get("from_map",false):
			var near:String=map_mark.get("near","")
			return "落脚处 · "+(place if near.is_empty() else near)
		return "记号 · "+place
	if Notebook.ENTRIES.has(guide_note):return Notebook.entry(self,guide_note)[4]
	return Guide.PLACES[guide_target][0] if Guide.PLACES.has(guide_target) else ""

func guided_spot()->Dictionary:
	if room=="street" and testimony.Walk.guiding(self):return local_spots.get(testimony.Walk.SPOT[guide_target],{})
	var guest := testimony.visit_index(self)
	if guest >= 0 and Guide.room_for(self,guide_target) == room:
		return local_spots.get(testimony.PEOPLE[guest], {})
	if guide_target==Mark.ID and map_mark.room==room:
		var exit_id:=Mark.other_bank_exit(self)
		if local_spots.has(exit_id):return local_spots[exit_id]
		return {"id":Mark.ID,"p":map_mark.p,"label":"我的记号"}
	if Notebook.ENTRIES.has(guide_note) and Guide.room_for(self,guide_target)==room:
		var spot:String=Notebook.entry(self,guide_note)[3]
		if local_spots.has(spot):return local_spots[spot]
	return local_spots.get(Guide.next_id(self,guide_target),{})

func revisit_note()->void:
	guide_from_note(current_note())

func guide_from_note(id: String, action := "重访") -> void:
	if not Notebook.ENTRIES.has(id):return
	guide_note=id;guide_target=Notebook.entry(self,id)[2]
	show_minimap=true;screen="walk";focus=0
	alert(action+" · "+route_name(),2.4);persist()

func open_chart()->void:
	chart_thread.hover=""
	open_book();journal_page=1
	var dests:=Guide.choices(self)
	var initial:String=guide_target if guide_target!="" else Mark.chart_node(room,hero)
	chart_index=maxi(0,dests.find(initial))

func pin_selection()->void:
	var on_way_home:=guide_target=="home" and world.has("thread_bank")
	var dests:=Guide.choices(self)
	guide_note="";guide_target=dests[clampi(chart_index,0,dests.size()-1)]
	screen="walk";focus=0
	if guide_target=="home" and not on_way_home:swatch.thread.departing(self)
	if guide_target!="":show_minimap=true
	alert("已收起路签，自由探索" if guide_target=="" else "路签 · "+route_name(),2)
	persist()

func show_hint(advance_hint:bool)->void:
	journal_page=0;pair_index=-1
	var current:String=Hints.topic(self)
	if current!=hint_topic:
		hint_topic=current;hint_level=1
	elif reading_hint and advance_hint:
		hint_level=mini(3,hint_level+1)
	reading_hint=true

func question()->String:
	if world.get("rescued",false):return "爹的饭还温着。" if not world.get("supper",false) else "这一趟，大家都回来了。"
	if world.get("met_father",false):return "爹走不了窄路。能让船靠到纸坊吗？"
	if notes.has("report"):
		if seen_end and told.has("mother"):return "娘已经得了信。这一路，还记下了什么？"
		if told.has("mother"):return "娘备好了干布。阿渡说的窄阶在哪儿？"
		return "见着娘，先告诉她爹在干处。"
	if world.identified:return "灯倒是找着了。爹呢？"
	return "雨都停了，爹怎么还没回来？"

func _input(e:InputEvent)->void:
	if screen=="walk" and not scene_walk.folded_visit.is_empty() and journal_leaf.Fold.control(self,e):
		get_viewport().set_input_as_handled()
		return
	# The kite has the pointer until release. Don't give its movement
	# or the release over a hidden corner to the bag, map or prompts.
	if screen=="walk" and kite.tending() and e is InputEventMouse:
		if not kite.control(self,e) and e is InputEventMouseButton and e.pressed:
			kite.release()
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if (show_first_steps or room=="street") and screen=="walk" and e is InputEventMouseMotion:
		prompts.point_corner(self,renderer.make_input_local(e).position)
	if screen=="keyboard" and e is InputEventMouse:
		field_guide.pointer(self,e,renderer.make_input_local(e).position)
		get_viewport().set_input_as_handled()
		return
	if screen=="ending" and renderer.supper_ink.control(self,e):
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="title" and dusk_lamp.notes.open:
		dusk_lamp.notes.input(self,e)
		get_viewport().set_input_as_handled()
		return
	if screen=="title" and dusk_lamp.tow.control(self,dusk_lamp,e):
		if screen!="title":renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="title" and Samples.Moon.pick(self,e):
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="talk" and voice_focus.control(self,e):
		get_viewport().set_input_as_handled()
		return
	if screen=="shed_bench" and shed_trace.control(self,e):
		get_viewport().set_input_as_handled()
		return
	if screen=="interact" and renderer.inspecting_hand_lamp() and tray_trace.control(self,e):
		get_viewport().set_input_as_handled()
		return
	if screen=="interact" and talk_scroll.control(self,e):
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen in ["fish_knot","tea_moon"]:
		wayslip.secret(self).control(self,e)
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="swatch" and e is InputEventMouse:
		swatch.input(self,e,renderer.make_input_local(e).position)
		get_viewport().set_input_as_handled()
		return
	if screen=="cloth" and e is InputEventMouse:
		dye_rails.input(self,e,renderer.make_input_local(e).position)
		get_viewport().set_input_as_handled()
		return
	if screen=="loft_window" and e is InputEventMouse:
		loft_pane.input(self,e,renderer.make_input_local(e).position)
		get_viewport().set_input_as_handled()
		return
	if cart_pull.control(self,e) or scene_walk.hem.control(self,e) or scene_walk.clasp.control(self,e) or scene_walk.plank.control(self,e):
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if scene_walk.lamp_trip.drag(self,e):
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if egret_run.active():
		egret_run.control(self,e)
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	# Hidden corners must not steal a tap from an open answer.
	if screen=="walk" and greeting.reply.opened and e is InputEventMouse:
		greeting.reply.input(self,e)
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="walk" and pocket.edge.control(self,e):
		get_viewport().set_input_as_handled()
		return
	if minimap.fold.control(minimap,e):
		get_viewport().set_input_as_handled()
		return
	if screen=="journal" and fishing.print_page.active:
		if e is InputEventMouse:
			fishing.print_page.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			fishing.print_page.key(self,KEY_B if code in [KEY_TAB,KEY_V] else code)
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="journal" and journal_leaf.cup.opened:
		if journal_leaf.cup.input_changed(self,e):renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="journal" and journal_leaf.echo.control(self,e):
		get_viewport().set_input_as_handled()
		return
	if screen=="journal" and journal_page==0 and e is InputEventMouse:
		if journal_leaf.pointer(self,e,renderer.make_input_local(e).position):
			renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="journal" and journal_page==1 and pair_index<0 and chart_thread.handle(self,e):
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="returned_bite":
		if e is InputEventMouse:returned_bite.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:returned_bite.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo,e.pressed)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="supper_serving" and e is InputEventMouse:
		serving.pointer(self,e,renderer.make_input_local(e).position)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="hail_scarf":
		if e is InputEventMouseMotion and not hailing_scarf.held:
			get_viewport().set_input_as_handled()
			return
		if e is InputEventMouse:hailing_scarf.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_A,KEY_S,KEY_D]:hailing_scarf.key(self,code,e.pressed)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="walk" and e is InputEventKey and e.pressed and not e.echo and KEY_J in [e.keycode,e.physical_keycode] and hailing_scarf.available(self):
		hailing_scarf.open(self);get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen in ["repair_drawer","repair_fit","repair_paper"]:
		if e is InputEventMouseMotion and (repair_drawer.grip<0 or repair_drawer.keyboard):
			get_viewport().set_input_as_handled()
			return
		if e is InputEventMouse:repair_drawer.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:repair_drawer.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="float_sketchbook":
		if e is InputEventMouse:float_sketchbook.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:float_sketchbook.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="rail_sieve":
		if e is InputEventMouse:rail_sieve.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:
			var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_A,KEY_S,KEY_D]:rail_sieve.key(self,k)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="bridge_listen":
		if e is InputEventMouse:bridge_listen.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:bridge_listen.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		get_viewport().set_input_as_handled();renderer.queue_redraw();return
	if screen=="duck_duet":
		if e is InputEventMouse:duck_duet.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:duck_duet.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="sill_net":
		if e is InputEventMouse:sill_net.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:
			var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or k in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_A,KEY_W,KEY_D,KEY_S]:sill_net.key(self,k,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="mill_rope_match":
		if e is InputEventMouse:mill_rope.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:
			var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:mill_rope.key(self,k)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="sightline" and e is InputEventMouse:
		sight.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="lamp_fit" and e is InputEventMouse:
		fit.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="lamp_fit" and fit.keyboard_lift and e is InputEventKey and e.echo and e.pressed:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:fit.lifting_key(self,k)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="wick_glass":
		if e is InputEventMouseMotion and not wick_glass.rubbing:return
		if e is InputEventMouse:wick_glass.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:wick_glass.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="lamp_fiber":
		if e is InputEventMouseMotion and (lamp_fiber.held.is_empty() or lamp_fiber.keyboard):return
		if e is InputEventMouse:lamp_fiber.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:lamp_fiber.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen in ["sill_frame","sill_sheet"]:
		if e is InputEventMouse:window_study.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:
			var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or k in [KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_UP,KEY_A,KEY_D,KEY_W,KEY_S]:window_study.key(self,k)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if bank_hook.control(self,e):renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if glance.control(self,e):renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if kite.tending() and (screen!="walk" or (e is InputEventKey and e.pressed and e.keycode in [KEY_Q,KEY_ESCAPE,KEY_TAB,KEY_M,KEY_E])):kite.release()
	if kite.control(self,e):
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="walk" and testimony.pending>=0 and testimony.ask.input(self,e):
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="walk" and greeting.door_input(self,e):
		if not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled();return
	if screen=="walk" and greeting.reply.input(self,e):renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="walk" and e is InputEventMouse and handoff.pointer(self,e,renderer.make_input_local(e).position):
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if handoff.slot>=0 and e is InputEventKey and e.pressed and not e.echo:
		handoff.cancel()
		if e.keycode in [KEY_SPACE,KEY_ENTER] or e.physical_keycode in [KEY_SPACE,KEY_ENTER]:
			renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if bowl_setting.drag_from_room and (screen!="walk" or e is InputEventKey and e.pressed):bowl_setting.drag_from_room=false
	if screen=="walk" and e is InputEventMouse and prompts.pointer(self,e,renderer.make_input_local(e).position):
		if e is InputEventMouseButton: renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="walk" and e is InputEventMouseButton and scene_walk.lamp_trip.press(self,e,renderer.make_input_local(e).position):
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="walk" and e is InputEventMouse and bowl_setting.world_input(self,e,renderer.make_input_local(e).position):
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="hold_door":
		threshold.input(self,e)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="fish_jamb":
		if e is InputEventMouse:fish_jamb.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:fish_jamb.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="door_wedge":
		if e is InputEventMouse:door_wedge.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:door_wedge.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="duck_course":
		if e is InputEventMouse:duck_course.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:duck_course.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="bowl_setting":
		if e is InputEventMouse:
			if bowl_setting.changed(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e is InputEventKey:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.pressed and code==KEY_SPACE:bowl_setting.sun.release(bowl_setting,self,"space")
			elif e.pressed and (not e.echo or code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]):bowl_setting.key(self,code)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="bag" and e is InputEventMouse:
		var previous:=focus
		pocket.pointer(self,e,renderer.make_input_local(e).position)
		if previous!=focus or pocket.held!="" or not e is InputEventMouseMotion:renderer.queue_redraw()
		get_viewport().set_input_as_handled();return
	if screen=="lattice_gate":
		if e is InputEventMouse:lattice_gate.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:lattice_gate.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="stone_skip":
		if e is InputEventMouse:skipping.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:skipping.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="cat_pounce":
		if e is InputEventMouse:cat_pounce.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:cat_pounce.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="sandal_mend":
		if e is InputEventMouse:sandal.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:sandal.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="heel_walk":
		if e is InputEventMouse:heel_walk.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:heel_walk.key(self,code)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="tea_sight":
		if e is InputEventMouse:tea_sight.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:tea_sight.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="window_knock":
		if e is InputEventMouse:window_knock.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo and e.pressed:window_knock.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="shuttlecock":
		if e is InputEventMouse:jianzi.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:jianzi.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="paper_vat":
		if e is InputEventMouse:vat.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:vat.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="ticket_light":
		if e is InputEventMouseMotion and ticket_light.grip=="": return
		if e is InputEventMouse:ticket_light.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:ticket_light.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="rice_split":
		if e is InputEventMouse:rice_split.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:rice_split.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed,e.echo)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen in ["rice_wrap","rice_parcel"]:
		if e is InputEventMouse:rice.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:rice.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen == "ticket_corner":
		if e is InputEventMouse: stub.corner.pointer(self, e, renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:
			stub.corner.key(self, e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode)
		else: return
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="ferry_tickets":
		if e is InputEventMouse:stub.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:stub.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="balsam_pod":
		if e is InputEventMouse:
			if seeds.paint_pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e is InputEventKey and not e.echo:seeds.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="seed_rain":
		seed_rain.input(self,e)
		get_viewport().set_input_as_handled();return
	if screen=="balsam_sow":
		if e is InputEventMouse:
			if seeds.paint_pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif e is InputEventKey and e.pressed and not e.echo:seeds.sow_key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="pear_bank":
		wayslip.prints.pear.input(self,e)
		if screen=="pear_bank" and not wayslip.prints.pear.active:screen="walk"
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="eaves_garden":
		if e is InputEventMouse:garden.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:garden.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen in ["scoop_notice","scoop_seam"]:
		if e is InputEventMouse:lost_scoop.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:lost_scoop.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="piling_lines":
		if e is InputEventMouse:piling_lines.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:piling_lines.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="piling_rubbing":
		if e is InputEventMouse:piling.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:piling.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="witness_chart":
		if e is InputEventMouse:testimony.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:testimony.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="table_echo":
		if e is InputEventMouse:table_echo.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:table_echo.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="shared_tea":
		if e is InputEventMouse:shared_tea.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:shared_tea.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="tea_counter":
		if e is InputEventMouse:tea_counter.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:tea_counter.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if umbrella.control(self,e):renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if wayslip.input(self,e):
		# A new landmark queues its own redraw in select_detail(). Only the
		# drawing in hand follows every motion. Still eat the other events.
		if not e is InputEventMouseMotion or wayslip.matching.dragging:
			renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if whistle.handle(self,e):get_viewport().set_input_as_handled();return
	if screen=="family_map":
		if e is InputEventMouse:family_map.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:family_map.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="ford":
		if e is InputEventMouse:ford.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:ford.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="travel_bundle":
		if e is InputEventMouse:travel_bundle.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:travel_bundle.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.echo)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="caltrop_yoke":
		if e is InputEventMouse:chestnuts.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:chestnuts.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="cat_greeting":
		if e is InputEventMouse:cat_greeting.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:cat_greeting.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="family_letter":
		if e is InputEventMouse:family_letter.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:family_letter.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="hearth_cuff":
		if e is InputEventMouse:hearth_cuff.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:hearth_cuff.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen in ["bamboo_inlet","market_lock"]:
		var boat=bamboo_inlet if screen=="bamboo_inlet" else market_lock
		# The pause has no hover state. Retain its last painted frame,
		# while still handling the buttons and key releases immediately.
		if e is InputEventMouseMotion and boat.paused:
			get_viewport().set_input_as_handled()
			return
		if e is InputEventMouse:boat.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:boat.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="skiff_fieldbook":
		if e is InputEventMouse:fieldbook.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:fieldbook.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="skiff_cast_off":
		if e is InputEventMouse:cast_off.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:cast_off.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="mill_gangway":
		if e is InputEventMouse:gangway.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:gangway.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="carp_steamer":
		if e is InputEventMouse:steamer.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:steamer.key(self,code,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="tofu_fry":
		if e is InputEventMouse:fry.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed and not e.echo:fry.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="tofu_scale":
		if e is InputEventMouse:tofu.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:tofu.key(self,code,e.pressed)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="fog_ferry":
		if e is InputEventMouse:fog_ferry.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:fog_ferry.key(self,code)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="live_fish_pen":
		if e is InputEventMouse:fish_pen.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and e.pressed:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:fish_pen.key(self,code)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="quay_fishing":
		if e is InputEventMouse:fishing.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			if not e.echo or code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:fishing.key(self,code,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="river_skiff":
		if skiff.sight.reading and e is InputEventMouseMotion and skiff.sight.grip<0:
			get_viewport().set_input_as_handled()
			return
		if e is InputEventMouse:skiff.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:skiff.press(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="ferry_helm":
		if e is InputEventMouse:helm.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:helm.key(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="ferry_mooring":
		if e is InputEventMouse:mooring.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:mooring.handle(self,e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="heel_trail" and e is InputEventMouse:
		heel_trail.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="home_window" and e is InputEventMouse:
		home_window.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="net_mend" and e is InputEventMouse:
		net_mend.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="reed_hide" and e is InputEventMouse:
		reed_hide.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="petal_press" and e is InputEventMouse:
		if petal_press.pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled();return
	if screen=="paper_current" and e is InputEventMouse:
		if e is InputEventMouseButton or paper_current.down.is_finite():
			paper_current.pointer(self,e,renderer.make_input_local(e).position)
			renderer.queue_redraw()
		get_viewport().set_input_as_handled();return
	if screen=="paper_boat" and e is InputEventMouse:
		if e is InputEventMouseMotion and paper_boat.side==0 and not paper_boat.held_at.is_finite():return
		paper_boat.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="paper" and e is InputEventMouse:
		if e is InputEventMouseMotion and not light_sheet.down.is_finite():return
		light_sheet.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="west_catch" and e is InputEventMouse:
		if west_catch.pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled();return
	if screen=="float_knot" and e is InputEventMouse:
		if ribbon.input(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="bridge_trial":
		if e is InputEventMouse:bridge_trial.pointer(self,e,renderer.make_input_local(e).position)
		elif e is InputEventKey and not e.echo:
			var code:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
			bridge_trial.key(self,code,e.pressed)
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="cup_mend" and e is InputEventMouse:
		if cup_mend.input_changed(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="ring_fit" and e is InputEventMouse:
		if ring_fit.pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="lamp_bench" and e is InputEventKey and not e.pressed:
		if KEY_E in [e.keycode,e.physical_keycode]:lamp_bench.wiping=false
		if KEY_R in [e.keycode,e.physical_keycode] and lamp_bench.hemp.key_down:
			lamp_bench.hemp.release()
			renderer.queue_redraw()
	if screen=="lamp_bench" and e is InputEventMouse:
		if lamp_bench.pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="lamp_marks" and e is InputEventKey and KEY_Z in [e.physical_keycode,e.keycode]:
		if not e.echo: lamp_marks.trace_key(self,e.pressed)
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="lamp_marks" and e is InputEventMouse:
		if lamp_marks.pointer(self,e,renderer.make_input_local(e).position):renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="cat_stool" and e is InputEventMouse:
		if e is InputEventMouseMotion and not cat_stool.dragging:return
		cat_stool.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled()
		return
	if screen=="ferry_cargo" and e is InputEventMouse:
		ferry_cargo.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="ferry_seats" and e is InputEventMouse:
		ferry_seats.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="net_haul" and net_haul.manual_keys and e is InputEventKey and e.pressed and e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]:net_haul.key(self,k)
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if screen=="net_haul" and e is InputEventMouse:
		if net_haul.pointer(self,e,renderer.make_input_local(e).position):
			renderer.queue_redraw()
		get_viewport().set_input_as_handled();return
	if screen=="landing_lamp" and e is InputEventMouse:
		if landing.pointer(self,e,renderer.make_input_local(e).position):
			renderer.queue_redraw()
			get_viewport().set_input_as_handled()
		return
	if screen=="tide_window" and e is InputEventMouse:
		if e is InputEventMouseMotion and not tide_window.dragging:return
		tide_window.pointer(self,e,renderer.make_input_local(e).position)
		renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if screen=="rubbing" and e is InputEventMouse:
		if e is InputEventMouseMotion and not rubbing.drag:return
		var old_mask:int=rubbing.mask
		var old_pad:int=rubbing.pad
		rubbing.pointer(self,e,renderer.make_input_local(e).position)
		if not e is InputEventMouseMotion or old_mask!=rubbing.mask or old_pad!=rubbing.pad:renderer.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if minimap.route_input(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion and screen=="walk":
		scene_walk.hover(self,renderer.make_input_local(e).position)
		return
	if e is InputEventMouseMotion and screen=="interact":
		if renderer.inspecting_hand_lamp() or renderer.prop_menu():
			var row: int = renderer.front_row(renderer.make_input_local(e).position)
			if row >= 0 and focus != row:
				focus = row
				renderer.queue_redraw()
		elif Conversation.hover(self,renderer.make_input_local(e).position):
			renderer.queue_redraw()
		return
	if e is InputEventMouseMotion and screen in ["title","overwrite","pause","ending","samples","skiff_pause"]:
		var row:int=renderer.front_row(renderer.make_input_local(e).position)
		if row>=0 and row!=focus:
			if screen=="samples":sample_error=""
			focus=row;renderer.queue_redraw()
		return
	if e is InputEventMouseButton and e.pressed:
		var at:Vector2=renderer.make_input_local(e).position
		if screen=="samples" and Samples.flip_click(self,at,e.button_index):get_viewport().set_input_as_handled();return
		if screen in ["title","overwrite","pause","ending","samples","skiff_pause"] and e.button_index==MOUSE_BUTTON_LEFT:
			if picture.choose(self,at):
				renderer.queue_redraw()
				get_viewport().set_input_as_handled()
				return
			var row:int=renderer.front_row(at)
			if row<0:
				if screen=="title":dusk_lamp.splash(self,at)
				return
			focus=row;select()
		elif screen in ["crossing","arriving"] and e.button_index==MOUSE_BUTTON_LEFT and Passage.NEXT.has_point(at):Passage.skip(self)
		elif screen=="walk" and e.button_index==MOUSE_BUTTON_LEFT and Sketch.pocket_kind(self)>=0 and Sketch.POCKET_CARD.has_point(at):Sketch.turn_pocket(self)
		elif screen=="walk" and e.button_index==MOUSE_BUTTON_LEFT:scene_walk.click(self,at)
		elif screen=="ferry_knock" and e.button_index==MOUSE_BUTTON_LEFT:ferry_knock.click(self,at)
		elif screen=="tide_inquiry" and e.button_index==MOUSE_BUTTON_LEFT:tide_inquiry.click(self,at)
		elif screen=="compare_rubbings" and e.button_index==MOUSE_BUTTON_LEFT:
			if tide_window.ENTER.has_point(at):tide_window.open(self)
			elif rubbing.Art.COPY_COMPARISON.has_point(at):rubbing.transcribe(self)
			elif rubbing.Art.CLOSE_COMPARISON.has_point(at):screen="walk"
			else:return
		elif screen=="journal" and journal_page==1 and pair_index<0 and e.button_index==MOUSE_BUTTON_LEFT:Chart.click(self,at)
		elif screen=="interact" and Conversation.click(self,at,e.button_index):pass
		elif renderer.prop_menu() and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			renderer.Props.move(self,-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1,false)
		elif screen=="interact" and Conversation.partner(self).is_empty():
			var row:int=renderer.front_row(at)
			if row<0:return
			match e.button_index:
				MOUSE_BUTTON_LEFT:focus=row;select()
				MOUSE_BUTTON_WHEEL_UP:focus=maxi(focus-1,0)
				MOUSE_BUTTON_WHEEL_DOWN:focus=mini(focus+1,menu_items().size()-1)
				_:return
		elif screen=="talk" and e.button_index==MOUSE_BUTTON_LEFT and testimony.speech(self) and testimony.badge(renderer.dialog_hit_box()).has_point(at):dialogue_key(KEY_B)
		elif screen=="talk" and e.button_index==MOUSE_BUTTON_LEFT and fry.invited(self) and fry.INVITE.has_point(at):fry.open(self)
		elif screen=="talk" and e.button_index==MOUSE_BUTTON_LEFT and tofu.at_vendor(self) and tofu.OFFER.has_point(at):tofu.open(self)
		elif screen=="talk" and e.button_index==MOUSE_BUTTON_LEFT:
			var card: Rect2 = renderer.speech_rect()
			if card.has_area() and card.has_point(at):
				dialogue_key(renderer.Voice.key_at(renderer, self, card, at))
			elif renderer.dialog_hit_box().has_point(at): dialogue_key(renderer.Narration.key_at(self,at))
			elif card.has_area():
				var quay_action:Key=renderer.Voice.quay_key(self,card,at)
				if quay_action==KEY_NONE:return
				dialogue_key(quay_action)
			else: return
		else:return
		renderer.queue_redraw();get_viewport().set_input_as_handled();return
	if not e is InputEventKey:return
	var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
	if e.pressed and prompts.hover != KEY_NONE:
		prompts.hover = KEY_NONE
		renderer.queue_redraw()
	if e.pressed and (scene_walk.hover_id!="" or scene_walk.over_ring):
		scene_walk.hover_id="";scene_walk.over_ring=false;renderer.queue_redraw()
	if k==KEY_SHIFT:running=e.pressed;return
	if k==KEY_M:
		if screen=="walk" and e.pressed:scene_walk.stop()
		if not e.echo:minimap.map_key(e.pressed)
		return
	if not e.pressed:
		if k==KEY_SPACE and screen=="landing_lamp" and landing.wave.keyboard:landing.wave.cast(self)
		if k==KEY_E:release_plank()
		return
	if screen=="cup_mend":
		if not e.echo:cup_mend.key(self,k);renderer.queue_redraw()
		return
	if screen=="ring_fit":
		if not e.echo or k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
			ring_fit.key(self,k)
			renderer.queue_redraw()
		return
	if screen=="cat_stool":
		if not e.echo or k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
			cat_stool.key(self,k);renderer.queue_redraw()
		return
	if screen=="ferry_cargo":
		if not e.echo or k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
			ferry_cargo.key(self,k);renderer.queue_redraw()
		return
	if screen=="tide_window":
		if not e.echo or k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
			tide_window.key(self,k)
			renderer.queue_redraw()
		return
	if e.echo:return
	renderer.queue_redraw()
	if screen=="keyboard":
		field_guide.key(self,k)
		return
	if screen=="board_pin":board.pin_key(self,k);return
	if screen=="float_knot":Channel.knot_key(self,k);return
	if screen=="quay_detail":quay.key(self,k);return
	if screen=="heel_trail":heel_trail.key(self,k);return
	if screen=="home_window":home_window.key(self,k);return
	if screen=="net_mend":net_mend.key(self,k);return
	if screen=="reed_hide":reed_hide.key(self,k);return
	if screen=="petal_press":petal_press.key(self,k);return
	if screen=="paper_current":paper_current.key(self,k);renderer.queue_redraw();return
	if screen=="paper_boat":paper_boat.key(self,k);return
	if screen=="west_catch":west_catch.key(self,k);return
	if screen=="lamp_bench":lamp_bench.key(self,k);return
	if screen=="lamp_marks":lamp_marks.key(self,k);return
	if screen=="ferry_seats":ferry_seats.key(self,k);return
	if screen=="net_haul":net_haul.key(self,k);return
	if screen=="landing_lamp":landing.on_key(self,k);return
	if screen=="lamp_fit":fit.on_key(self,k);return
	if screen=="supper_serving":serving.key(self,k);return
	if screen=="ferry_knock":ferry_knock.key(self,k);return
	if screen=="tide_inquiry":tide_inquiry.key(self,k);return
	if screen=="compare_rubbings":
		if k==KEY_F:tide_window.open(self)
		elif k==KEY_R:rubbing.transcribe(self)
		elif k in [KEY_ESCAPE,KEY_E,KEY_ENTER,KEY_SPACE,KEY_Q]:screen="walk"
		return
	if screen=="rubbing":rubbing.key(self,k);return
	if screen=="shed_bench":Map.Shed.bench_key(self,k);return
	if screen=="sketch":Sketch.on_key(self,k);return
	if screen=="loft_window":loft_pane.key(self,k);return
	if screen=="swatch":swatch.key(self,k);return
	if screen=="cloth":dye_rails.key(self,k);return
	if screen=="paper":
		light_sheet.key(self,k)
		renderer.queue_redraw()
		return
	if screen in ["crossing","arriving"]:
		if k in [KEY_ESCAPE,KEY_E,KEY_ENTER]:
			Passage.skip(self)
		return
	if screen=="sightline":
		sight.key(self,k)
		return
	if screen=="talk":
		dialogue_key(k)
		return
	if screen=="journal":
		journal_leaf.hover = Rect2()
		journal_key(k)
		return
	if screen=="walk":
		if punt.aboard(self) and k not in [KEY_ESCAPE,KEY_TAB,KEY_H,KEY_G,KEY_Q]:
			if k in [KEY_E,KEY_SPACE,KEY_ENTER]:punt.action(self)
			elif k==KEY_R:punt.brake()
			return
		if k==KEY_T or (k==KEY_E and (chestnuts.returning(self) or scene_walk.taking_yoke)):
			if not chestnuts.road_label(self).is_empty():
				chestnuts.road_action(self)
				return
		if k == KEY_O and scene_walk.can_follow(self):
			scene_walk.toggle_pin(self)
			return
		# While following a sign, an early E must not open a different
		# prop (or start fishing) just because we are walking past it.
		if k==KEY_E and not scene_walk.pin_id.is_empty() and not scene_walk.at_pin(self,scene_walk.pin_id):
			alert("还没到"+route_name()+"。按 O 停下。",1.6)
			return
		if k==KEY_SPACE and StoneSong.cue(self)!=StoneSong.OFF:
			if not e.echo:StoneSong.step(self)
			return
		if k in [KEY_SPACE, KEY_ENTER] and handoff.offer(self): return
		if scene_walk.destination.is_finite():scene_walk.stop()
		if k in [KEY_Q,KEY_TAB,KEY_ESCAPE]:release_plank()
		match k:
			KEY_E,KEY_F,KEY_R,KEY_L,KEY_N,KEY_SPACE: walk_action(k)
			KEY_T:
				if fish_pen.trail.swimming(self):scene_walk.visit(self,fish_pen.trail.POST)
				elif bamboo_inlet.offer(self):bamboo_inlet.board(self)
				elif bamboo_inlet.at_quay(self):bamboo_inlet.home(self)
				elif market_lock.offer(self):market_lock.board(self)
				elif market_lock.return_trip(self):market_lock.home(self)
			KEY_U:
				if mother_walk.hand.can_offer(self):mother_walk.hand.take(self)
			KEY_K:hoop.push(self)
			KEY_Z:heel_walk.walk_key(self)
			KEY_J:
				if mother_walk.can_wait(self):mother_walk.wave_on(self)
				else:chestnuts.action(self)
			KEY_B:
				if bell_cat.can_ring(self):bell_cat.ring(self)
				elif door_wedge.silk.nearby(self):door_wedge.silk.lead(self)
			KEY_C:
				if mother_walk.afloat():mother_walk.hailed(self)
			KEY_V:Sketch.turn_pocket(self)
			KEY_F1:field_guide.open(self)
			KEY_G:release_plank();open_chart()
			KEY_H:
				release_plank();open_book();show_hint(false)
			KEY_1,KEY_2:pocket.pull(self,0 if k==KEY_1 else 1)
			KEY_Q:pocket.open(self)
			KEY_TAB:open_book()
			KEY_ESCAPE:screen="pause";focus=0;persist()
		return
	if screen=="interact" and k in [KEY_1,KEY_2] and not Conversation.partner(self).is_empty():handoff.face_slot(self,k-KEY_1);return
	if renderer.inspecting_hand_lamp() and k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		focus = posmod(focus + (-1 if k in [KEY_A,KEY_LEFT] else 1),options.size())
		return
	if screen=="interact" and k==KEY_R and present_to(source):return
	if renderer.prop_menu() and renderer.Props.key(self,k):return
	if screen=="interact" and not Conversation.partner(self).is_empty() and Conversation.key(self,k):renderer.queue_redraw();return
	if screen=="bag":
		pocket.key(self,k)
		renderer.queue_redraw()
		return
	if screen=="samples":
		sample_error=""
		if k==KEY_F and Samples.has_other(self):Samples.change_start(self);return
		if k==KEY_R and Samples.can_replay(self):Samples.open(self,focus,true);return
		if k in [KEY_LEFT,KEY_A,KEY_PAGEUP]:Samples.turn(self,-1);return
		if k in [KEY_RIGHT,KEY_D,KEY_PAGEDOWN]:Samples.turn(self,1);return
		if k in [KEY_ESCAPE,KEY_Q]:screen="title";focus=0;return
	if k==KEY_F and screen=="title":
		if not dusk_lamp.tow.dragging:picture.cycle(self)
		return
	if k==KEY_F and picture.selected(self):
		picture.switch(self,true)
		return
	if screen=="pause" and world.has("ford_crossing") and k in [KEY_ESCAPE,KEY_Q]:screen="ford";return
	if screen=="skiff_pause" and k in [KEY_ESCAPE,KEY_Q]:screen="river_skiff";return
	if screen in ["interact","pause","overwrite"] and k in [KEY_ESCAPE,KEY_Q]:
		screen="title" if screen=="overwrite" else "walk";focus=0;return
	var n:=menu_items().size()
	if n==0:return
	if k in [KEY_S,KEY_DOWN]:focus=posmod(focus+1,n)
	elif k in [KEY_W,KEY_UP]:focus=posmod(focus-1,n)
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:select()


