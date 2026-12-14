extends RefCounted

const Front := preload("res://tea_front.gd")
const Waypost := preload("res://waypost.gd")
const FOLLOW := Rect2(115, 14, 102, 32)
var hem:=preload("res://hem_pull.gd").new()
var clasp := preload("res://clasp_pull.gd").new()
var plank := preload("res://plank_lift.gd").new()
var lamp_trip := preload("res://lamp_journey.gd").new()
var after_stairs:=""
var pin_id := ""
var hint_visit := ""
var folded_visit := ""
var to_secret := false
var slip_site := -1
var slip_return := false
var slip_door := false
var destination:=Vector2.INF
var spot_id:=""
var reply_action:=""
var carried:=""
var bowl_action:=""
var inspecting_ticket := false
var looking_at_tray := false
var ticket_to_light := false
var kite_visit:=false
var by_serving_dishes:=false
var fetching_shen := false
var taking_yoke := false
var through_gate:=false
var by_wedge:=false
var by_cloth:=false
var over_wedge:=false
var over_ring:=false
var by_sieve:=false
var to_gangway:=false
var by_lamp:=false
var by_duck:=false
var by_red_strip:=false
var hover_duck:=false
var hover_red_strip:=false
var hover_id:=""
var points:=PackedVector2Array()
var next:=0

func stop()->void:
	over_ring=false
	hint_visit = ""
	folded_visit = ""
	to_gangway=false
	after_stairs=""
	hem.cancel()
	clasp.cancel()
	plank.cancel()
	lamp_trip.reset()
	to_secret = false
	fetching_shen=false
	taking_yoke=false
	through_gate=false
	slip_site = -1
	slip_return = false
	slip_door = false
	pin_id = ""
	inspecting_ticket = false
	looking_at_tray = false
	ticket_to_light = false
	kite_visit=false
	destination=Vector2.INF
	spot_id="";carried="";bowl_action="";reply_action=""
	by_serving_dishes=false
	by_sieve=false;by_red_strip=false;by_lamp=false;by_duck=false;by_wedge=false;by_cloth=false
	points.clear()
	next=0

func at_pin(g, id: String) -> bool:
	if id == g.Mark.ID:
		return g.map_mark.get("room", "") == g.room and g.hero.distance_to(g.map_mark.p) < g.Mark.ARRIVAL and g.can_stand(g.map_mark.p)
	return g.local_spots.has(id) and g.hero.distance_squared_to(g.local_spots[id].p) < 72*72 and (g.chosen_spot == id or g.nearest_spot().get("id", "") == id)

func can_follow(g) -> bool:
	if not pin_id.is_empty(): return true
	if g.guide_target.is_empty() or not g.show_minimap or not g.glance.available(g): return false
	var target: Dictionary = g.guided_spot()
	return not target.is_empty() and not at_pin(g, target.id)

func toggle_pin(g) -> void:
	var cancelling := not pin_id.is_empty()
	stop()
	hover_id = ""
	if cancelling: return
	var target: Dictionary = g.guided_spot()
	g.chosen_spot = ""
	pin_id = target.id
	destination = target.p

# The map computes the route in slices. Wait for that same route, then
# follow its corners without ever requesting the usual click interaction.
func follow_step(g, nav) -> bool:
	# Route planning lets a companion stand beside a doorway. Keep that
	# doorway selected on arrival, even if her hand is closer than the sill.
	if pin_id != "mother" and g.mother_walk.hand.joined(g) and g.hero.distance_squared_to(destination) < 72*72:
		if g.local_spots.has(pin_id) and g.nearest_spot().get("id","") == "mother" and nav.can_use_here(g,g.hero,destination,pin_id):
			g.chosen_spot = pin_id
	var arrived := at_pin(g, pin_id)
	if g.guide_target.is_empty() or (not g.show_minimap and not g.minimap.fold.on_trip(g)) or arrived:
		if arrived and g.local_spots.get(pin_id, {}).get("person", false):
			turn_towards(g, g.local_spots[pin_id].p - g.hero)
		stop()
		g.renderer.queue_redraw()
		return false
	var target: Dictionary = g.guided_spot()
	if target.get("id", "") != pin_id or target.p != destination:
		stop()
		return false
	if nav.area != g.room or nav.target != pin_id or nav.target_point != destination:
		points.clear()
		return false
	if not points.is_empty() and not nav.points.is_empty(): return true
	if nav.last_start == Vector2.INF:
		points.clear()
		return false
	points = nav.points.duplicate()
	if points.size() >= 2:
		points[0] = g.hero
		if not nav.clear_line(g, g.hero, points[1]):
			points = nav.find_path(g, target)
	if points.size() < 2:
		stop()
		g.alert("这里走不通，看看附近还有没有别的路。", 2.2)
		return false
	next = 1
	g.renderer.queue_redraw()
	return true

func person_at(g,place:Vector2)->String:
	var found:=""
	var front:=-INF
	var scale_:float=2.0 if g.room in g.Map.OUTDOORS else 2.3
	for spot in g.hotspots:
		if not spot.person:continue
		var height:=33.0 if spot.id=="douzi" else 49.0
		var area:=Rect2(spot.p-Vector2(15,height)*scale_,Vector2(30,height+2)*scale_)
		if area.has_point(place) and spot.p.y>front:
			found=spot.id
			front=spot.p.y
	return found

func target_at(g,place:Vector2)->String:
	if g.mother_walk.hand.Boards.target(g,place).is_finite():return ""
	var person:=person_at(g,place)
	if person!="":return person
	if g.fish_pen.trail.near(g,place):return g.fish_pen.trail.POST
	if g.room=="market":
		var stair:=preload("res://market_steps.gd").hit(place)
		if stair!="":return stair
		if g.Map.South.TABLE.has_point(place):return "swatch_table"
		var rack:String=g.Dye.hit(g,place)
		if rack!="":return rack
	var board := Waypost.hit(g,place)
	if not board.is_empty(): return board
	if g.local_spots.has("loose_caltrop") and Rect2(g.local_spots.loose_caltrop.p-Vector2(16,18),Vector2(32,25)).has_point(place):return "loose_caltrop"
	if g.local_spots.has("chestnut_yoke") and Rect2(g.local_spots.chestnut_yoke.p-Vector2(81,54),Vector2(162,73)).has_point(place):return "chestnut_yoke"
	if g.room=="loft" and g.cart_pull.hit(g,place):return g.cart_pull.ID
	if g.room=="shed" and g.scene_view.shed_net.hit(place):return hem.ID
	if g.room=="mill":
		if g.sight.carry.post(place):return "lightstand"
		if clasp.hit(g.world,place):return "clasp"
		var timber:String=g.Mill.Planks.hit(g.world,place)
		if timber!="":return timber
		if g.vat.PROP.has_point(place):return g.vat.ID
		if g.light_sheet.STACK.has_point(place) and g.local_spots.has("sheet"):return "sheet"
	if g.room=="street":
		var scoop:String=g.lost_scoop.target(g,place)
		if scoop!="":return scoop
	var heel:String=g.heel_trail.target(g.room,place)
	if heel!="":return heel
	if g.skiff.visible_hull(g,place):return "river_skiff"
	if g.room=="marsh":
		if g.Needle.NET.has_point(place):return "net"
		var berth:String=g.punt.target(g,place)
		if berth!="":return berth
		if g.reed_hide.WORLD_SHELTER.has_point(place):return "blind"
	if g.room=="home" and g.door_wedge.PROP.has_point(place):return "exit"
	if g.room in ["home","tea"] and Rect2(311,927,145,58).has_point(place):return "exit"
	if g.room=="street":
		var door:=Front.hit(place)
		if door!="":return door
		for i in 2:
			if g.local_spots.has(g.seeds.PLACES[i]) and g.seeds.touches(g,place,i):return g.seeds.PLACES[i]
		if g.jianzi.PROP.grow(3).has_point(place):return g.jianzi.ID
		if g.local_spots.has(g.kite.ID) and g.kite.PROP.grow(4).has_point(place):return g.kite.ID
		if g.skipping.PROP.grow(3).has_point(place):return g.skipping.ID
		var pear=g.wayslip.prints.pear
		if pear.RACK.has_point(place):return pear.JAR
		if g.garden.PROP.grow(4).has_point(place):return "eaves_flower"
		if g.local_spots.has("witness_post") and g.testimony.PROP.grow(6).has_point(place):return "witness_post"
		if g.hoop.prop_box().has_point(place):return g.hoop.ID
		var landing:String=g.ford.entrance(g,place)
		if landing!="":return landing
		if g.local_spots.has(g.fog_ferry.ID) and g.fog_ferry.WORLD_BOAT.has_point(place):return g.fog_ferry.ID
		if g.fish_pen.PROP.has_point(place):return g.fish_pen.ID
		if g.fishing.PROP.has_point(place):return "fishing_rod"
		if g.west_catch.WORLD_BRANCH.has_point(place):return "drift_west"
		if g.ribbon.WORLD_INLET.has_point(place):return "inlet"
		if g.bridge_trial.WORLD_WOOD.has_point(place):return "plank"
		if g.world.has("rail_sieve_at") and g.rail_sieve.PROP.has_point(place):return "bridge"
		if g.bridge_trial.RAIL.has_point(place):return "bridge"
		if g.duck_course.at_duck(g,place):return "rack"
		if lamp_trip.TABLE.has_point(place):return "rack"
		if Rect2(493,695,57,36).has_point(place):return "lamp"
		if not g.world.lamp:
			if g.landing.float_box(g).has_point(place):
				return "scoop_post" if g.world.get("landing_in_net",false) and g.active!="hook" else "lamp"
			if Rect2(g.landing.HOOP-Vector2(21,11),Vector2(42,22)).has_point(place):return "scoop_post"
	if g.room=="home":
		if g.local_spots.has("home_umbrella") and g.umbrella.STAND.grow(5).has_point(place):return "home_umbrella"
		if g.local_spots.has("family_whistle") and g.whistle.BED.grow(6).has_point(place):return "family_whistle"
		if g.repair_drawer.FACE.has_point(place):return g.repair_drawer.ID
		if g.travel_bundle.CHEST.has_point(place):return "bundle_chest"
		if g.home_window.WINDOW.has_point(place) or g.home_window.CORD.has_point(place):return "home_window"
		if g.Map.Supper.where(g.world)=="hand" and g.local_spots.has("chair") and Rect2(g.Map.Supper.TABLE-Vector2(65,108),Vector2(130,109)).has_point(place):return "chair"
		if g.local_spots.has(g.tofu.HOME) and g.tofu.HOME_BOX.grow(3).has_point(place):return g.tofu.HOME
		if g.rice.PROP.grow(2).has_point(place):return g.rice.ID
		if g.local_spots.has(g.stub.ID) and g.stub.PROP.grow(3).has_point(place):return g.stub.ID
		if g.local_spots.has("rice_bench") and Rect2(g.Map.Supper.BENCH-Vector2(28,43),Vector2(56,43)).has_point(place):return "rice_bench"
		if g.local_spots.has("chair") and Rect2(g.Map.Supper.TABLE-Vector2(65,108),Vector2(130,109)).has_point(place):return "chair"
	if g.room=="street" and not g.world.get("cat_home",false) and Rect2(g.Wharf.PERCH-Vector2(21,31),Vector2(42,36)).has_point(place):return "perch"
	if g.room=="street" and Rect2(g.local_spots.ferry_board.p-Vector2(14,70),Vector2(48,57)).has_point(place):return "ferry_board"
	if g.room=="tea" and g.local_spots.has("tea_paper") and Rect2(297,318,60,32).has_point(place):return "tea_paper"
	return ""

func hover(g,at:Vector2)->void:
	var id:=""
	var over_map:bool=g.minimap.fold.covers(g.minimap,at-g.minimap.position)
	if not over_map and not (FOLLOW.has_point(at) and can_follow(g)) and not g.minimap.expanded and not g.hold and not g.pocket.HELP.has_point(at) and not g.pocket.BAG_BUTTON.has_point(at) and g.pocket.walk_slot(g,at)<0:
		id="rice_bench" if g.bowl_setting.First.at_tag(g,at) else target_at(g,g.cam+at/g.zoom_factor)
	var over_strip:bool=id=="inlet" and g.ribbon.WORLD_RIBBON.has_point(g.cam+at/g.zoom_factor)
	var over_duck:bool=id=="rack" and g.duck_course.at_duck(g,g.cam+at/g.zoom_factor)
	var wedge:bool=id=="exit" and g.room=="home" and g.door_wedge.PROP.has_point(g.cam+at/g.zoom_factor)
	var silk=g.door_wedge.silk
	var ring:bool=silk.hits(g,at)
	if ring:id=""
	if ring!=over_ring or wedge!=over_wedge or id!=hover_id or over_strip!=hover_red_strip or over_duck!=hover_duck:
		over_wedge=wedge
		over_ring=ring
		hover_duck=over_duck
		hover_red_strip=over_strip
		hover_id=id
		g.renderer.queue_redraw()

func click(g,at:Vector2)->void:
	if g.hold or g.minimap.expanded:return
	if g.minimap.fold.covers(g.minimap,at-g.minimap.position):return
	if g.punt.aboard(g):g.punt.click(g,at);return
	if FOLLOW.has_point(at) and can_follow(g):
		toggle_pin(g)
		return
	if g.chestnuts.AGAIN.has_point(at) and not g.chestnuts.road_label(g).is_empty():
		g.chestnuts.road_action(g)
		return
	var silk=g.door_wedge.silk
	if silk.hits(g,at):
		silk.lead(g);return
	if g.hoop.click(g,at):return
	if g.pocket.BAG_BUTTON.has_point(at):g.pocket.open(g);return
	if g.pocket.HELP.has_point(at):
		g.field_guide.open(g);return
	stop()
	hover_id=""
	if g.mother_walk.hand.can_offer(g) and g.mother_walk.hand.BUTTON.has_point(at):g.mother_walk.hand.take(g);return
	if g.chestnuts.carrying(g) and g.chestnuts.BUTTON.has_point(at):g.chestnuts.action(g);return
	if g.bell_cat.can_ring(g) and g.bell_cat.mode not in ["peek","emerge"] and g.bell_cat.ACTION.has_point(at):g.bell_cat.ring(g);return
	if g.bamboo_inlet.at_quay(g) and g.mother_walk.ACTION.has_point(at):g.bamboo_inlet.home(g);return
	if g.market_lock.return_trip(g) and g.mother_walk.ACTION.has_point(at):
		g.market_lock.home(g);return
	if g.hailing_scarf.ENTER.has_point(at):
		if g.mother_walk.can_wait(g):g.mother_walk.wave_on(g);return
		if g.hailing_scarf.available(g):g.hailing_scarf.open(g);return
	if g.mother_walk.on_step(g) and g.mother_walk.ACTION.has_point(at):
		g.mother_walk.hailed(g);return
	click_world(g,at)

func click_world(g,at:Vector2)->void:
	var place:Vector2=g.cam+at/g.zoom_factor
	if g.bamboo_inlet.at_quay(g) and g.bamboo_inlet.TIE.has_point(place):g.bamboo_inlet.home(g);return
	if g.market_lock.return_trip(g) and Rect2(g.market_lock.Reach.MILL_TIE-Vector2(65,60),Vector2(148,75)).has_point(place):
		g.market_lock.home(g);return
	if g.bell_cat.click(g,place) or g.mother_walk.click_boat(g,place):return
	if g.heel_walk.walk_click(g,at):return
	var stone:Vector2=g.mother_walk.hand.Boards.target(g,place)
	if stone.is_finite():
		route_to(g,stone)
		return
	spot_id=target_at(g,place)
	if spot_id==g.cart_pull.ID and g.local_spots[spot_id].p.distance_squared_to(g.hero)<g.REACH_SQUARED:
		g.cart_pull.take(g,place)
		spot_id=""
		return
	if spot_id==hem.ID and g.local_spots[spot_id].p.distance_squared_to(g.hero)<g.REACH_SQUARED:
		hem.take(g,place)
		spot_id=""
		return
	if g.room=="mill" and spot_id=="clasp":
		clasp.take(g)
		return
	if g.room=="mill" and spot_id in plank.Boards.BOARDS:
		plank.take(g,spot_id,place)
		return
	by_lamp=spot_id=="lightstand" and g.sight.carry.post(place) and g.sight.carry.available(g)
	through_gate=spot_id=="gate" and g.world.gate_open
	by_cloth=spot_id in ["dyer","gauze_clip"]
	by_wedge=spot_id=="exit" and g.room=="home" and g.door_wedge.PROP.has_point(place)
	by_sieve=spot_id=="bridge" and g.world.has("rail_sieve_at") and g.rail_sieve.PROP.has_point(place)
	by_duck=spot_id=="rack" and g.duck_course.at_duck(g,place)
	by_red_strip=spot_id=="inlet" and g.ribbon.WORLD_RIBBON.has_point(place)
	by_serving_dishes=spot_id=="chair" and place.x<g.Map.Supper.TABLE.x
	if spot_id=="" and not g.can_stand(place):
		g.alert("那儿落不了脚。",1.2)
		return
	route_to(g,place if spot_id=="" else g.local_spots[spot_id].p)

func descend(g,which:String)->void:
	if g.room!="loft" or g.screen!="walk":return
	stop()
	after_stairs=which
	spot_id="down_back" if which=="south" else "down_front"
	route_to(g,g.local_spots[spot_id].p)

func visit(g, id: String, note := "") -> void:
	if not g.local_spots.has(id): return
	g.greeting.clear()
	stop()
	folded_visit = note
	spot_id = id
	route_to(g, g.local_spots[id].p)

func take_yoke(g)->void:
	stop()
	if not g.chestnuts.carrying(g):return
	spot_id="exit" if g.room=="home" else ("boatwoman" if g.local_spots.has("boatwoman") else "rack")
	taking_yoke=true
	route_to(g,g.local_spots[spot_id].p)

func fetch_shen(g) -> void:
	stop()
	fetching_shen=true
	spot_id="river_skiff"
	route_to(g,g.local_spots[spot_id].p)

func inspect_eddy(g)->void:
	g.greeting.clear()
	stop()
	spot_id="lamp"
	looking_at_tray=true
	route_to(g,g.local_spots[spot_id].p)

func inspect_ticket(g) -> void:
	stop()
	spot_id = g.stub.ID
	inspecting_ticket = true
	route_to(g, g.stub.FOOT)

func bowl_trip(g,id:String,action:String)->void:
	stop();spot_id=id;bowl_action=action;route_to(g,g.local_spots[id].p)

func carry_to_window(g) -> void:
	stop()
	spot_id = "home_window"
	ticket_to_light = true
	route_to(g,g.local_spots.home_window.p)

func carry_to(g,who:String,item:String)->void:
	stop();spot_id=who;carried=item
	route_to(g,g.local_spots[who].p)

# Give both walkers room to turn around Shen before descending.
# Keep the ordinary destination so one movement key or tap cancels it.
func walk_to_steps(g,place:Vector2)->void:
	route_to(g,place)
	var nav=g.minimap.walking_route
	var path:=PackedVector2Array([g.hero])
	for corner:Vector2 in [Vector2(512,517),Vector2(520,623),place]:
		var leg:PackedVector2Array=nav.links.short_path(g,path[-1],corner,nav.people)
		if leg.is_empty():return
		path.append_array(leg.slice(1))
	points=path
	next=1

func route_to(g,place:Vector2)->void:
	var nav=g.minimap.walking_route
	nav.configure(g);points.clear();next=0;destination=place
	if act_if_close(g):return
	var foot:=destination
	if spot_id!="":
		foot+=destination.direction_to(g.hero)*49
	if g.can_stand(foot):
		points=nav.links.short_path(g,g.hero,foot,nav.people)
	if not points.is_empty():next=1

func turn_towards(g, gap: Vector2) -> void:
	if gap.length_squared() > 1:
		g.facing = (2 if gap.x > 0 else 1) if absf(gap.x) > absf(gap.y) else (0 if gap.y > 0 else 3)

func act_if_close(g)->bool:
	if clasp.walking:return clasp.arrive(g)
	if lamp_trip.leg != lamp_trip.Leg.NONE: return lamp_trip.arrive(g,self)
	if spot_id=="" or not g.local_spots.has(spot_id):return false
	var foot:Vector2=g.local_spots[spot_id].p
	var gap:Vector2=foot-g.hero
	var reach_sq:float=55.*55. if reply_action=="bowl" else g.REACH_SQUARED
	if gap.length_squared()>=reach_sq:return false
	var approach:Vector2=foot.move_toward(g.hero,23)
	var nav=g.minimap.walking_route
	if g.local_spots[spot_id].person and not nav.clear_line(g,g.hero,approach):return false
	turn_towards(g, gap)
	g.chosen_spot=spot_id
	if after_stairs!="":
		var id:=after_stairs
		stop()
		g.interact()
		if g.room=="market" and g.screen=="walk" and id!="south":
			visit(g,id)
		return true
	if taking_yoke:
		# Stop within reach. Only an explicit handoff gives the gift.
		stop()
		if g.room=="home":
			g.door("exit")
			if g.screen=="walk" and g.room=="street":take_yoke(g)
		else:
			g.alert("沈娘放下船篙，朝我伸出手。" if g.local_spots.has("boatwoman") else "沈娘不在，借用台边倒有块空地。")
		return true
	if to_gangway and spot_id=="father" and g.Mill.can_escort(g):
		stop()
		g.source="father"
		g.Mill.act(g,"escort")
		return true
	if by_lamp and spot_id=="lightstand" and g.sight.carry.available(g):
		stop()
		g.source="lightstand"
		g.sight.open(g,"child_view",true)
		return true
	if plank.pending!="":
		plank.place_at_shore(g,self)
		return true
	if not hint_visit.is_empty():
		g.journal_leaf.HintWalk.reach(g,self)
		return true
	if not folded_visit.is_empty():
		g.journal_leaf.Fold.reach(g,self)
		return true
	if kite_visit:
		g.kite.memory.arrive(g,self)
		return true
	if ticket_to_light:
		stop()
		g.home_window.open(g)
		g.ticket_light.open(g)
		return true
	if looking_at_tray:
		stop()
		if not g.world.lamp and not g.world.get("landing_in_net",false):
			g.source="lamp"
			g.landing.open(g,"look")
		return true
	if inspecting_ticket:
		stop()
		g.stub.corner.open(g)
		return true
	if reply_action!="":
		var action:=reply_action;stop();g.greeting.reply.reach(g,action);return true
	if bowl_action!="":
		var id:=spot_id;var action:=bowl_action
		stop();g.bowl_setting.reach(g,id,action);return true
	if carried!="":
		var item:=carried;var who:=spot_id
		stop();g.handoff.deliver(g,who,item);return true
	if spot_id=="river_skiff":
		var for_shen:=fetching_shen
		stop()
		if for_shen:g.skiff.open(g,true)
		else:g.skiff.from_bank(g)
		return true
	if spot_id in g.punt.IDS:
		var pier:int=g.punt.IDS.find(spot_id)
		stop();g.punt.board(g,pier);return true
	if spot_id=="blind":
		stop();g.reed_hide.open(g);return true
	if spot_id=="drift_west":
		stop();g.west_catch.open(g);return true
	if by_sieve:
		stop();g.rail_sieve.open(g,false);return true
	if by_cloth:
		g.source=spot_id
		stop()
		g.Dye.open(g,1 if g.source=="gauze_clip" else 0)
		return true
	if by_wedge:
		stop();g.door_wedge.open(g);return true
	if by_duck:
		stop();g.duck_course.open(g);return true
	if by_red_strip:
		stop();g.Channel.open_knot(g);return true
	if through_gate and spot_id=="gate" and g.world.gate_open:
		stop()
		g.Story.run(g,"enteralley")
		return true
	if spot_id=="plank":
		stop();g.bridge_trial.open(g);return true
	if spot_id=="bridge" and not g.walking_with_father():
		stop()
		if g.knocking.listening:
			g.bridge_listen.open(g);return true
		g.knocking.toggle(g)
		g.fact("bridge");g.persist()
		g.alert("桥东一声，又一声。再点石栏，贴着它听。",3.5)
		return true
	if spot_id=="perch" and not g.world.get("cat_home",false):
		stop()
		g.cat_stool.open(g)
		return true
	if spot_id=="ferry_board" and g.world.get("ferry_board_up",false) and g.local_spots.has("boatwoman"):
		stop()
		g.ferry_knock.open(g)
		return true
	var occupied:bool=by_serving_dishes and g.Map.Supper.where(g.world)=="hand"
	stop()
	if occupied:
		g.alert("菜盘已经摆在这边了。爹的筷子搁在另一边。",2.8)
		return true
	g.interact()
	return true

func step(g,travel:float)->Vector2:
	if not destination.is_finite():return Vector2.ZERO
	if to_secret:
		var clue=g.wayslip.secret(g)
		if not clue.revealed(g) or clue.found(g) or g.room!=clue.room:
			stop()
			return Vector2.ZERO
		if clue.near(g):
			clue.reach(g)
			return Vector2.ZERO
	if slip_site>=0 and g.wayslip.Match.reaching(g,self):return Vector2.ZERO
	if carried!="":
		if not g.local_spots.has(spot_id):stop();return Vector2.ZERO
		if destination.distance_to(g.local_spots[spot_id].p)>20:route_to(g,g.local_spots[spot_id].p)
	if not destination.is_finite() or act_if_close(g):return Vector2.ZERO
	var nav=g.minimap.walking_route
	if not pin_id.is_empty() and not follow_step(g, nav): return Vector2.ZERO
	if points.is_empty():
		nav.configure(g)
		if not nav.built:
			nav.fill_slice(g)
			if not nav.built:return Vector2.ZERO
		points=nav.find_path(g,{"id":g.Mark.ID if spot_id=="" else spot_id,"p":destination})
		next=1
		if points.is_empty():
			stop();g.alert("从这边走不过去。",1.5)
			return Vector2.ZERO
	while next<points.size() and g.hero.distance_squared_to(points[next])<.04:next+=1
	if next>=points.size():
		g.renderer.queue_redraw()
		stop()
		return Vector2.ZERO
	return (points[next]-g.hero).limit_length(travel)

func draw(view,g)->void:
	if hem.net:
		hem.draw(view,g)
		return
	if g.room=="mill" and plank.held=="":
		clasp.draw(view,g)
		if clasp.pulling:return
	if plank.held!="":
		plank.draw(view,g)
		return
	if lamp_trip.draw(view,g,self): return
	if g.room=="home":g.door_wedge.silk.invite(view,g)
	if hover_id=="rice_bench" and g.bowl_setting.First.offered(g):return
	if hover_id!="" and g.local_spots.has(hover_id) and not destination.is_finite():
		var b:Dictionary=g.local_spots[hover_id]
		var anchor:Vector2=(view.focus_point(b)-g.cam)*g.zoom_factor
		if Waypost.visible(g,hover_id):
			Waypost.gleam(view,g,hover_id,true)
			anchor = (Waypost.face(g.room,hover_id).get_center()-g.cam)*g.zoom_factor - Vector2(0,19)
		if b.person:anchor.y-=88
		if hover_id=="perch":anchor=(g.Wharf.PERCH-g.cam)*g.zoom_factor-Vector2(0,22)
		var words:String=view.nearby_caption(b).get_slice("　",1)
		if hover_id=="lightstand" and g.sight.carry.available(g):words="提着旧灯看台阶"
		if hover_id==g.cart_pull.ID and b.p.distance_squared_to(g.hero)<g.REACH_SQUARED:words="顺着车辙拖红绳"
		if hover_id==hem.ID and b.p.distance_squared_to(g.hero)<g.REACH_SQUARED:words+=" · 可拖红结"
		if hover_id=="clasp" and clasp.can_pull(g):words="把环拖向阿渡"
		if hover_id in plank.Boards.BOARDS:words+=" · 可拖动"
		if hover_id == "rice_bench" and g.Map.Supper.where(g.world) == "bench":
			words = "端碗　·　可拖到筷子旁"
		if hover_id=="exit" and over_wedge:
			words="给门垫木楔";anchor=(g.door_wedge.PROP.get_center()-g.cam)*g.zoom_factor-Vector2(0,19)
		if hover_id=="inlet" and hover_red_strip:words="取红布，系记号"
		if hover_id=="rack" and hover_duck:
			words="放木鸭过苇门";anchor=(g.duck_course.world_box(g).get_center()-g.cam)*g.zoom_factor-Vector2(0,24)
		if hover_id=="gate" and g.world.gate_open:words="穿过格门"
		if hover_id=="drift_west":words="蹲下看看拦枝"
		if hover_id=="plank":words="俯身辨一辨响声"
		if hover_id=="bridge":words="贴栏寻声" if g.knocking.listening else "扶栏听两声"
		if hover_id=="perch":words="蹲下给橘子挪地方"
		if hover_id=="ferry_board" and g.world.get("ferry_board_up",false) and g.local_spots.has("boatwoman"):words="听沈娘敲船"
		var width:float=view.SANS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+23
		var pos:=Vector2(clampf(anchor.x+22,12,948-width),clampf(anchor.y-32,12,474))
		if b.person or hover_id in ["swatch_table","dyer","gauze_clip"]:pos=g.prompts.Marker.label(g,anchor,width)
		if g.room=="street" and Front.DOORS.has(hover_id):
			pos=Vector2(clampf(anchor.x-width*.5,12,948-width),clampf((Front.DOORS[hover_id].end.y-g.cam.y)*g.zoom_factor+6,118,451))
		if Waypost.visible(g,hover_id) and anchor.y < 62: pos.y = anchor.y + 49
		view.Hud.tag(view,Rect2(pos,Vector2(width,30)),true)
		view.label_text(pos+Vector2(12,20),words,15,view.Hud.RICE,true)
	if not destination.is_finite() or not pin_id.is_empty():return
	if carried==g.Story.ITEMS.carp:g.fishing.carried_creel(view,g)
	if not folded_visit.is_empty(): g.journal_leaf.Fold.walking(view,g,folded_visit)
	if Waypost.visible(g,spot_id):
		Waypost.gleam(view,g,spot_id,true)
		return
	var place:Vector2=(destination-g.cam)*g.zoom_factor
	var ink:=Color("#433f35")
	var cream:=Color("#f9d697")
	var arc:=PackedVector2Array()
	for i in 29:
		var angle:=i*TAU/28
		arc.append(place+Vector2(cos(angle)*12,sin(angle)*4))
	view.draw_polyline(arc,ink,3.4,true)
	view.draw_polyline(arc,cream,1.6,true)
