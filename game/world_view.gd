extends "res://hinge_art.gd"
const Resident=preload("res://resident.gd")
const RiverMotion=preload("res://river_motion.gd")
const RoomLight = preload("res://room_light.gd")
const Fixture := preload("res://street_fixture.gd")
var fixtures := Node2D.new()
var street_print := preload("res://street_print.gd").new()
var effects:=RiverMotion.new()
var approach := Scenery.new()
var painted_plate := Sprite2D.new()
var room_light := RoomLight.new()
var rain_pools := preload("res://rain_pools.gd").new()
var lamp_pool := RoomLight.new()
var bridge_ink:=preload("res://bridge_steps.gd").new()
var egret_stone := preload("res://egret_stone.gd").new()
var pin_steps := preload("res://pin_steps.gd").new()
var destination:=preload("res://map_destination.gd").new()
var crowd:=Node2D.new()
var shed_net:=preload("res://hanging_net.gd").new()
var yard_group:=Node2D.new()
var yard_cloth:=preload("res://drying_props.gd").new()
var yard_baskets:=preload("res://drying_props.gd").new()
var mail_swatch:=Sprite2D.new()
var parcel:=Sprite2D.new()
var bedside_whistle:=Sprite2D.new()
var chestnut_load:=preload("res://caltrop_load_view.gd").new()
var chestnut_loose:=preload("res://caltrop_load_view.gd").new()
var cart_actor:=preload("res://measure_cart_art.gd").new()
const KitchenPiece=preload("res://kitchen_piece.gd")
var kitchen:=Node2D.new()
var dinner_table:=KitchenPiece.new()
var bowl_bench:=KitchenPiece.new()
var carried_bowl:=KitchenPiece.new()
var stand_umbrella:=Sprite2D.new()
var carried_umbrella:=Sprite2D.new()
var hand_lantern:=preload("res://hand_lantern.gd").new()
var travel_tea:=Sprite2D.new()
var kite_winder:=Sprite2D.new()
var joined_sleeves:=Sprite2D.new()
var mother_actor:Node2D
var hero_actor:=Resident.new()
var stance:=preload("res://conversation_pose.gd").new()
var scene_room:=""
var static_state:=-1
var last_screen:=""
var board_in_motion:=false
var last_greeting:=""
var listener_at := Vector2.INF

func _ready()->void:
	painted_plate.centered = false
	painted_plate.region_enabled = true
	painted_plate.region_filter_clip_enabled = true
	painted_plate.show_behind_parent = true
	add_child(painted_plate)
	rain_pools.show_behind_parent = true
	add_child(rain_pools)
	# StreetPrint moves this layer to its own viewport on slower devices.
	# Keep the same texture sampling on both sides of that move.
	fixtures.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(fixtures)
	add_child(street_print)
	room_light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(room_light)
	destination.visible=false
	add_child(destination)
	pin_steps.visible = false
	add_child(pin_steps)
	bridge_ink.visible=false
	bridge_ink.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(bridge_ink)
	egret_stone.visible=false
	add_child(egret_stone)
	lamp_pool.hand_pool = true
	lamp_pool.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lamp_pool.show_behind_parent = true
	lamp_pool.visible = false
	hero_actor.add_child(lamp_pool)
	add_child(effects);shed_net.position=Vector2(766,764);shed_net.visible=false;add_child(shed_net);add_child(crowd)
	crowd.y_sort_enabled=true
	mail_swatch.texture=preload("res://assets/mail_egret.webp");mail_swatch.position=Vector2(403,242);mail_swatch.scale=Vector2.ONE*.121;mail_swatch.visible=false;crowd.add_child(mail_swatch)
	bedside_whistle.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parcel.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	kitchen.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bedside_whistle.texture=g.whistle.WOOD;bedside_whistle.centered=false;bedside_whistle.position=g.whistle.BED.position
	bedside_whistle.scale=g.whistle.BED.size/bedside_whistle.texture.get_size();bedside_whistle.visible=false;crowd.add_child(bedside_whistle)
	parcel.texture=preload("res://assets/bundle_knot.webp");parcel.visible=false;crowd.add_child(parcel)
	joined_sleeves.texture=g.mother_walk.hand.SLEEVES;joined_sleeves.visible=false;joined_sleeves.z_index=1;crowd.add_child(joined_sleeves)
	stand_umbrella.texture=g.umbrella.FOLDED;stand_umbrella.centered=false;stand_umbrella.offset=Vector2(-43,-480)
	stand_umbrella.scale=Vector2(.20,.205);stand_umbrella.rotation=-.15;stand_umbrella.position=g.umbrella.HOME_BASE
	stand_umbrella.visible=false;crowd.add_child(stand_umbrella)
	hero_actor.kind="acheng";crowd.add_child(hero_actor)
	hero_actor.add_child(hand_lantern)
	carried_umbrella.centered=false;carried_umbrella.visible=false;hero_actor.add_child(carried_umbrella)
	kite_winder.texture=g.kite.REEL;kite_winder.scale=Vector2.ONE*(17./g.kite.REEL.get_width());kite_winder.visible=false;hero_actor.add_child(kite_winder)
	travel_tea.texture=g.tea_counter.BOWL;travel_tea.scale=Vector2.ONE*.069;travel_tea.visible=false;hero_actor.add_child(travel_tea)
	var tea_cover:=Sprite2D.new();tea_cover.texture=g.tea_counter.LID;tea_cover.position=Vector2(0,-66);travel_tea.add_child(tea_cover)
	kitchen.y_sort_enabled=true;kitchen.visible=false;crowd.add_child(kitchen)
	dinner_table.piece="table";dinner_table.position=g.Map.Supper.TABLE;kitchen.add_child(dinner_table)
	bowl_bench.piece="bench";bowl_bench.position=g.Map.Supper.BENCH;kitchen.add_child(bowl_bench)
	carried_bowl.piece="carried";carried_bowl.visible=false;hero_actor.add_child(carried_bowl)
	cart_actor.visible=false;crowd.add_child(cart_actor)
	for prop in [chestnut_load,chestnut_loose]:prop.visible=false;crowd.add_child(prop)
	yard_group.y_sort_enabled=true;yard_group.visible=false;crowd.add_child(yard_group)
	yard_cloth.role="cloth";yard_baskets.role="basket";yard_group.add_child(yard_cloth);yard_group.add_child(yard_baskets)

func set_plate() -> void:
	var tex := Scenery.fetch(scene_room)
	var region := Rect2(Vector2.ZERO,tex.get_size())
	if scene_room in ["home","tea"]:
		region.size.x *= 0.5
		if scene_room == "tea":
			region.position.x = region.size.x
	painted_plate.texture = tex
	painted_plate.region_rect = region
	painted_plate.scale = Vector2(g.Map.SIZE[scene_room]) / region.size

func refresh_fixtures() -> void:
	for layer in fixtures.get_children(): layer.queue_redraw()
	street_print.refresh()

func set_room()->void:
	mother_actor=null
	for actor in crowd.get_children():
		if actor is Resident and actor!=hero_actor:
			crowd.remove_child(actor);actor.queue_free()
	scene_room=g.room
	set_plate()
	room_light.switch_to(scene_room)
	if scene_room=="street":room_light.set_gap(g.world.get("door_wedge_gap",0.))
	rain_pools.switch_to(scene_room)
	if scene_room!="street": street_print.release(fixtures)
	fixtures.visible = scene_room=="street"
	if fixtures.visible and fixtures.get_child_count()==0:
		for part in Fixture.Part.values():
			var layer := Fixture.new()
			layer.g = g
			layer.part = part
			fixtures.add_child(layer)
	kitchen.visible=scene_room=="home"
	carried_bowl.visible=false
	yard_group.visible=scene_room=="court"
	cart_actor.visible=scene_room=="loft"
	shed_net.visible=scene_room=="shed"
	shed_net.place(g.world.get("shed_net_up",false),true)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if scene_room in ["mill","market","loft","shed","quay","hinge","court"] else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	effects.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if scene_room=="street" else texture_filter
	var factor:=2.0 if scene_room in g.Map.OUTDOORS else 2.3
	hero_actor.size_factor=factor;hero_actor.queue_redraw()
	for b in g.hotspots:
		if b.person:
			var actor:=Resident.new()
			if b.id in GUEST_REGIONS or b.id=="xiaoman":actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			actor.set_meta("home_pos",b.p);actor.kind="teaman" if b.id=="board_helper" else b.id;actor.size_factor=factor;actor.position=b.p
			if b.id==g.Map.Sill.ID:
				actor.kind="mother";actor.size_factor=1.8;actor.modulate=Color("#efd8bd")
			crowd.add_child(actor);actor.pose(0,0,false);actor.place_on_surface(scene_room)
			if b.id=="mother":mother_actor=actor
	effects.g=g;effects.visible=scene_room in ["street","marsh","mill","market"];effects.queue_redraw()
	static_state=-1

# Only opaque, full-viewport paintings belong here. The notebook, speech
# cards and other partial overlays still need the live world around them.
func covered() -> bool:
	match g.screen:
		"title", "overwrite", "samples", "ending", "supper_serving", "returned_bite", "bag", "keyboard":
			return true
		"fish_knot", "tea_moon", "ticket_corner", "ticket_light", "home_window", "bowl_setting", "repair_drawer", "repair_fit", "repair_paper", "tea_sight":
			return true
		"ferry_tickets", "witness_chart", "piling_rubbing", "stone_skip", "duck_course":
			return true
		"bank_hook", "landing_lamp", "net_haul", "lamp_marks", "lamp_fiber", "wick_glass", "lamp_bench", "ring_fit", "cup_mend":
			return true
		"bridge_listen", "rail_sieve", "scoop_seam", "float_sketchbook", "live_fish_pen", "eaves_garden", "balsam_pod", "seed_rain", "eaves_note":
			return true
		"shuttlecock", "west_catch", "bridge_trial", "lattice_gate", "piling_lines", "duck_duet", "fog_ferry":
			return true
		"window_knock", "sill_net", "tea_counter", "shared_tea", "table_echo", "tofu_scale", "tofu_fry", "rice_wrap", "rice_parcel":
			return true
		"family_map", "travel_bundle", "door_wedge", "hold_door", "mill_rope_match", "paper_vat", "paper":
			return true
		"net_mend", "shed_bench", "reed_hide", "paper_boat", "paper_current", "petal_press":
			return true
		# At either zoom the boat camera is clamped to the water plate.
		# The opaque caption below it covers the remainder of the screen.
		"river_skiff", "skiff_pause", "skiff_fieldbook", "skiff_cast_off":
			return true
		"ferry_helm", "ferry_mooring", "ferry_cargo", "ferry_seats", "mill_gangway", "family_letter":
			return true
		"journal": return true
		# The ink drawing and memory card are translucent. Only swimming
		# replaces the entire view with the water in the memory.
		"heel_walk", "sandal_mend", "hearth_cuff", "hail_scarf":return true
		"heel_trail", "rice_split", "cat_stool", "cat_greeting", "cat_pounce", "bamboo_inlet", "market_lock":
			return true
		"caltrop_yoke", "pear_bank", "quay_fishing", "fish_jamb", "carp_steamer":return true
		"wayside_look": return g.wayslip.prints.playing()
		"interact": return g.renderer.inspecting_hand_lamp()
	return false

func _exit_tree() -> void:
	Scenery.Cache.finish(true)

func sync(dt:=0.0)->void:
	approach.advance(g, dt)
	stance.update(g,dt)
	visible = g.warming_first_room or not covered()
	if not visible: return
	sync_room()
	if scene_room=="street" and g.screen=="walk":
		street_print.observe(fixtures,dt,g.picture.compact)

func place_passengers()->void:
	var out:bool=g.screen=="crossing"
	var time:float=g.crossing_time
	var order:Array=g.Passage.layout(g)
	var shift:=departure_offset(time)
	var boat:=quay_boat(time)
	for actor in crowd.get_children():
		if not actor is Resident:continue
		var id:String=actor.kind
		if id=="adu" and not out:continue
		if id not in ["acheng","father","chengsu","douzi","boatwoman","adu"]:continue
		var shore:Vector2=g.drawn_hero if actor==hero_actor else actor.get_meta("home_pos")
		var seat:Vector2=g.Passage.stand(order,id) if id!="adu" else Vector2.ZERO
		if id in g.Passage.FAMILY:
			actor.visible=not g.Passage.seated(g,id)
			if not actor.visible:
				actor.position=(g.Passage.DEPART+shift if out else boat)+seat
				continue
		var next:Vector2
		if out:
			var deck:Vector2=g.Passage.DEPART+seat
			actor.position=g.Passage.board(shore,id,time,deck)+shift
			next=g.Passage.board(shore,id,time+.04,deck)+shift
		else:
			actor.position=g.Passage.disembark(boat+seat,id,time,shore)
			next=g.Passage.disembark(boat+seat,id,time+.04,shore)
		var d:Vector2=next-actor.position
		var facing:=2 if id=="acheng" else 1
		var step:=0
		if d.length_squared()>.01:
			facing=(2 if d.x>0 else 1) if absf(d.x)>absf(d.y) else (0 if d.y>0 else 3)
			step=floori(time*5.)%4
		actor.place_on_surface(scene_room)
		actor.pose(facing,step,false)

func sync_room() -> void:
	if scene_room!=g.room:set_room()
	var passage:bool=g.screen in ["crossing","arriving"]
	if passage:
		transform=g.Passage.camera(g)
	else:
		var origin:Vector2=-g.cam*g.zoom_factor
		if position!=origin:position=origin
		if scale.x!=g.zoom_factor:scale=Vector2.ONE*g.zoom_factor
	mail_swatch.visible=scene_room=="market" and g.skiff.post.stage(g)=="hung"
	g.umbrella.visuals(self,g)
	bedside_whistle.visible=scene_room=="home" and not g.world.get("family_whistle",false)
	var bundled:bool=g.world.get("travel_bundle",{}).get("sealed",false)
	parcel.visible=(scene_room=="home" or bundled) and g.screen=="walk"
	if parcel.visible:
		parcel.position=g.drawn_hero+Vector2(-14,1) if bundled else Vector2(596,316)
		parcel.offset=Vector2(0,-233) if bundled else Vector2.ZERO
		parcel.scale=Vector2.ONE*(.14 if bundled else .23)
	chestnut_load.sync(g,false);chestnut_loose.sync(g,true)
	var hero_kind:="acheng_yoke" if chestnut_load.on_shoulder else "acheng"
	if hero_actor.kind!=hero_kind:
		hero_actor.kind=hero_kind;hero_actor.queue_redraw();hero_actor.reflected.queue_redraw()
	var state:=int(g.world.hook) | (int(g.world.gate_open)<<1) | (int(g.world.shortcut)<<2) | (int(g.world.get("gangway",false))<<3) | (int(g.world.get("dyeturn",false))<<4) | (int(g.notes.has("egret") and g.bird_time<=0)<<5) | (int(g.notes.has("gauge"))<<6) | (int(g.world.get("towpath",false))<<7)
	if scene_room=="home":
		var gap:float=g.world.get("door_wedge_gap",0.)
		state|=roundi(gap*1000)<<16
		var place:String=g.Map.Supper.where(g.world)
		dinner_table.set_ticket(not g.world.get("home_stub",false))
		dinner_table.set_bowl("served" if g.world.get("supper",false) else place)
		bowl_bench.set_bowl("empty" if g.bowl_setting.dragging_bowl() else place)
		carried_bowl.visible=place=="hand"
		if carried_bowl.visible:
			carried_bowl.position=Vector2(-16 if g.facing==1 else 16,-42)
			carried_bowl.show_behind_parent=g.facing==3
	if scene_room=="court":
		yard_cloth.sync(g);yard_baskets.sync(g)
	if scene_room=="hinge":
		state|=int(g.board.locked(g.world))<<18 | int(g.board.down(g.world))<<19 | int(g.world.get("board_line",false))<<20
		var animating:bool=g.board.swing>0 or g.board.spring>0 or g.board.rattling>0 or g.board.depart>0
		if animating or board_in_motion:queue_redraw()
		board_in_motion=animating
	if scene_room in ["alley","quay"]:state+=int(g.world.get("quay_unlatched",false))<<18 | int(g.Map.Quay.moored(g.world))<<19 | int(g.world.get("quay_tag_reverse",false))<<20
	if scene_room=="loft":
		var table_center:Vector2=g.Loft.roll_center(g) if g.screen=="roll_cart" else g.Loft.cart(g.world).get_center()
		cart_actor.position=table_center+Vector2(0,24)
	if scene_room=="shed":
		var raised:bool=g.world.get("shed_net_up",false)
		if shed_net.target!=float(raised):shed_net.place(raised,false)
		state|=int(g.world.get("rescued",false))<<8
	if scene_room=="market":state+=int(g.Dye.veil(g)=="side")<<8 | int(g.Dye.veil(g)=="table")<<9
	if scene_room=="street":
		state+=int(g.screen=="arriving")<<13 | int(g.egret_run.active())<<14
		state+=int(g.world.get("basket_aside",false))<<8 | int(g.world.get("stool_at","")=="marks")<<9 | int(g.world.get("stool_at","")=="far")<<10 | int(g.world.get("cat_home",false))<<11 | int(g.world.get("bell",false))<<12
	if scene_room=="mill":
		room_light.set_landing(g.world.get("lamp_seat","bag") if g.world.lit else "bag")
		state+=int(g.screen=="crossing")<<15 | int(g.scene_walk.clasp.pulling)<<16
		state+=int(g.world.get("frame_dry",false))<<8 | int(g.world.get("span",true))<<9 | int(g.world.get("slope",true))<<10 | int(g.world.get("clipped",false))<<11 | int(g.world.get("crew",false))<<12 | int(g.world.get("lamp_seat","bag")=="high")<<13 | int(g.world.get("lamp_seat","bag")=="low")<<14
	if passage:
		place_passengers()
	elif g.walking_with_father():
		for actor in crowd.get_children():
			if actor==hero_actor or not actor is Resident or actor.kind!="father":continue
			var walking:bool=g.screen=="walk" and g.previous_foot.distance_squared_to(g.follow_foot)>.001
			actor.position=g.previous_foot.lerp(g.follow_foot,clampf(Engine.get_physics_interpolation_fraction(),0,1)) if walking else g.follow_foot
			actor.place_on_surface(scene_room)
			if g.screen=="walk":actor.pose(g.follow_facing,floori(g.walk_time*6)%4 if walking else 0,false)
	if mother_actor!=null and g.mother_walk.location==scene_room:
		var outing=g.mother_walk
		var pose_kind:="mother_hoop" if g.hoop.volley.ready_pose(g) else "mother"
		if mother_actor.kind!=pose_kind:
			mother_actor.kind=pose_kind;mother_actor.reflected.set_kind(pose_kind)
			mother_actor.queue_redraw();mother_actor.reflected.queue_redraw()
		var walking:bool=outing.moving and g.screen=="walk"
		mother_actor.position=outing.previous.lerp(outing.foot,clampf(Engine.get_physics_interpolation_fraction(),0,1)) if walking else outing.foot
		mother_actor.place_on_surface(scene_room)
		mother_actor.pose(outing.facing,floori(outing.stride/14)%4 if walking else 0,false)
		if g.mother_walk.hand.joined(g) and g.screen in ["walk","talk","interact"]:outing.hand.pose(joined_sleeves,g,mother_actor.position,g.drawn_hero)
		else:joined_sleeves.visible=false
	else:joined_sleeves.visible=false
	if state!=static_state:
		static_state=state;queue_redraw()
		if fixtures.visible: refresh_fixtures()
	bridge_ink.sync(g)
	egret_stone.sync(g)
	destination.visible=g.screen=="walk" and not g.egret_run.active() and g.guide_target==g.Mark.ID and g.map_mark.get("room","")==scene_room
	if destination.visible:destination.position=g.map_mark.p
	var here:Vector2=g.drawn_hero+Vector2(stance.offset,0)
	if not passage and hero_actor.position!=here:hero_actor.position=here
	lamp_pool.visible = g.active=="lamp" and g.world.lit
	kite_winder.visible=g.kite.held(g) and g.screen in ["walk","talk","interact"]
	if kite_winder.visible:kite_winder.position=g.kite.hand_offset(g)
	travel_tea.visible=g.screen in ["walk","talk","interact"] and g.tea_counter.own(g)
	if travel_tea.visible:
		travel_tea.position=Vector2(-14 if g.facing==1 else 14,-43.5)
		travel_tea.show_behind_parent=g.facing==3
	hero_actor.place_on_surface(scene_room)
	var step:int=floori(g.walk_time*8.4)%4 if g.moving or g.screen=="roll_cart" else 0
	if stance.offset!=stance.goal:step=1+int(absf(stance.goal-stance.offset)/19.)%3
	if not passage:hero_actor.pose(stance.facing(g.facing),step,g.active=="lamp" and g.world.lit)
	hand_lantern.sync(g,hero_actor)
	var approached: bool = g.greeting.speaker != "" and g.hero.distance_squared_to(listener_at) > 12 * 12
	if (last_screen!=g.screen or last_greeting!=g.greeting.speaker or approached) and g.screen not in ["crossing","arriving"]:
		listener_at = g.hero
		for actor in crowd.get_children():
			if actor==hero_actor or not actor is Resident:continue
			var d:Vector2=g.hero-actor.position
			var dir:=0
			if actor.position==stance.other and stance.facing(-1)>0:
				dir=2 if stance.facing(-1)==1 else 1
			elif (g.screen=="talk" and d.length_squared()<96*96) or actor.kind==g.greeting.speaker:
				dir = (1 if d.x < 0 else 2) if absf(d.x) > maxf(16, absf(d.y)) else (3 if d.y < -17 else 0)
			if actor.kind=="xiaoman" and (g.screen=="talk" or actor.kind==g.greeting.speaker):actor.scale.x=-1 if d.x<0 else 1
			actor.pose(dir,0,false)
	last_greeting=g.greeting.speaker
	if effects.visible and (g.screen in ["crossing","arriving"] or (scene_room=="street" and g.screen in ["walk","talk","ford","bank_hook"]) or (scene_room=="market" and g.bell_cat.room=="market" and g.screen=="walk") or (scene_room=="marsh" and (g.bird_time>0 or g.bird_just_landed or g.punt.aboard(g))) or last_screen!=g.screen):effects.queue_redraw()
	last_screen=g.screen

func sketch_fixtures()->void:
	if not g.world.get("rescued",false):return
	if scene_room=="mill":
		mooring_post()
		if g.world.get("sketch_started",false):
			for x in [1094,1158]:
				timber(Vector2(x,375),Vector2(x,328),3)
				timber(Vector2(x-8,331),Vector2(x+33,331),3)
				draw_rect(Rect2(x-5,332,31,33),Color("#e0cfab"))
				draw_line(Vector2(x-3,363),Vector2(x+24,363),Color("#aa9677"),1.4)
	if not g.world.get("sketch_ready",false):return
	for id in g.Sketch.BOARDS:
		if not g.local_spots.has(id):continue
		var p:Vector2=g.local_spots[id].p
		var a:=p-Vector2(35,53)
		if id=="board_west":
			for dx in [-24,24]:timber(p+Vector2(dx,0),p+Vector2(dx,-50),4)
		draw_rect(Rect2(a,Vector2(70,40)),Color("#584839"))
		draw_rect(Rect2(a+Vector2(2,2),Vector2(66,36)),Color("#84654a"))
		if g.world.get("sketch_site","")!=id:continue
		for i in 3:
			var corner:=a+Vector2(4+21*i,6)
			draw_rect(Rect2(corner,Vector2(19,25)),Color("#e7d8b7"))
			var card:=Rect2(corner+Vector2(1,1),Vector2(17,16))
			if g.world.get("sketch_style",0)==1:memory_photo(i,card)
			else:route_drawing(i,card)
			draw_line(corner+Vector2(3,19),corner+Vector2(14,19),Color("#8b7460"),1)
		draw_line(a+Vector2(2,4),a+Vector2(68,3),Color("#cfb584"),1.5)

func _draw()->void:
	if g==null:return
	g.heel_trail.ground(self,scene_room)
	match scene_room:
		"street":
			if g.door_wedge.silk.tied(g):g.door_wedge.silk.tag(self,g,Vector2(268,276),.45,-.09)
		"home":
			g.home_window.cord(self)
			g.door_wedge.world_prop(self,g)
			if g.world.has("tofu_fried"):g.fry.draw_plate(self,g.tofu.HOME_BOX,g.world.tofu_fried)
			elif g.world.has("tofu_frying"):g.fry.draw_saved_wok(self,g.tofu.HOME_BOX,g.world.tofu_frying)
			elif g.world.get("tofu_home",false):draw_texture_rect(g.tofu.PARCEL,g.tofu.HOME_BOX,false)
		"court":
			hinge_metal(Vector2(665,270),Vector2(681,268),4)
			draw_arc(Vector2(681,268),4.5,0,TAU,14,Color("#b3a986"),2,true)
			for h:Vector2 in g.Map.Court.HOOKS:
				draw_line(h+Vector2(-6,-52),h+Vector2(0,-44),Color("#4b422f"),5,true)
				draw_arc(h+Vector2(1,-51),7,-.4,2.8,12,Color("#cab789"),3,true)
			for nest:Vector2 in g.Map.Court.NESTS:
				yard_baskets.draw_base(self,nest)
		"hinge":hinge_field()
		"quay":quay_field();Waypost.draw(self,"quay_board")
		"shed":
			Waypost.draw(self,"shed_west");Waypost.draw(self,"shed_east")
			if g.world.get("rescued",false):
				var cloth:=PackedVector2Array([Vector2(993,510),Vector2(1015,503),Vector2(1030,528),Vector2(1008,536)])
				draw_colored_polygon(cloth,Color("#dcd0a7"));draw_line(cloth[2]-Vector2(3,6),cloth[3]-Vector2(3,6),Color("#7b9090"),2,true)
		"mill":
			mill_field()
		"loft":loft_field();Waypost.draw(self,"loft_court")
		"market":
			market_field();Waypost.draw(self,"market_court");Waypost.draw(self,"market_board");Waypost.draw(self,"into_shed_back")
			Waypost.draw(self,"dye_pass")
		"marsh":marsh_field()
		"alley":
			g.Map.Stair.draw(self)
			Waypost.draw(self,"reedgate");quay_grate(Vector2(668,608),g.world.get("quay_unlatched",false))
			var a:=Vector2(546,524)
			draw_arc(a,4,0,TAU,14,Color("#d1b68e"),2,true)
			draw_line(a,a+(Vector2(0,15) if g.world.shortcut else Vector2(-10,3)),Color("#b9aa84"),3,true)
	if scene_room!="street": g.skiff.shore(self,g)
	if scene_room=="tea":
		Waypost.draw(self,"tea_quay")
		var slip:Dictionary=g.rubbing.saved(g.world,"tide_shop_print")
		if not slip.is_empty():
			g.rubbing.Art.impression(self,Rect2(300,325,54,21),slip.slot,slip.mask)
			draw_line(Vector2(327,321),Vector2(326,330),Color("#805c3f"),3,true)
	sketch_fixtures()

