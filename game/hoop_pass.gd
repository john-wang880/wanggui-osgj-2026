extends RefCounted

const GAME:="family_hoop_pass"
const READY:="ready"
const HOLDING:="holding"
const INBOUND:="returning"
const CATCH_POSE:=preload("res://assets/mother_hoop_catch.webp")
var delay:=0.0

func match_state(g)->Dictionary:return g.world.get(GAME,{})

func active(g)->bool:
	return g.room=="street" and g.world.has(GAME) and g.mother_walk.location=="street" and g.mother_walk.mode=="waiting"

func phase(g)->String:return match_state(g).get("phase","")

func offer(g)->bool:
	var p:Vector2=g.hoop.foot
	return g.room=="street" and g.mother_walk.location=="street" and g.mother_walk.mode in ["hand","waiting"] and g.hero.distance_to(p)<112 and p.x>275 and p.x<1250 and absf(p.y-516)<48

func menu(g,id:String)->void:
	if id!="mother":return
	if active(g):g.options.push_front(["把铁环放下，咱们歇歇","hoop:end"])
	elif offer(g):g.options.push_front(["娘，咱俩对着滚铁环吧","hoop:invite"])

func invite(g)->void:
	if not offer(g):return
	var toy=g.hoop;var trip=g.mother_walk
	var sign_x:=1 if toy.foot.x<770 else -1
	var target:=Vector2(toy.foot.x+190*sign_x,clampf(toy.foot.y,502,529))
	trip.whistle_path.cancel()
	trip.mode="waiting";trip.moving=false;trip.hand.home_steps.clear()
	g.world[GAME]={"phase":"walk","target":target,"across":sign_x,"rally":0}
	trip.capture_state(g);g.greeting.clear();g.scene_walk.stop();g.refresh_sketch_spots();delay=0
	g.say("阿芸","好，你留在铁环这头。我走开几步，你朝我手边推。");g.persist()

func end(g)->void:
	if not g.world.has(GAME):return
	if phase(g)==HOLDING:
		g.hoop.upright=false;g.hoop.velocity=Vector2.ZERO;g.hoop.keep(g)
	g.world.erase(GAME);delay=0

func change(g,new_phase:String)->void:
	var state:=match_state(g).duplicate()
	state.phase=new_phase;g.world[GAME]=state;g.persist();g.renderer.queue_redraw()

func hand(g)->Vector2:
	return g.mother_walk.foot-Vector2(51*int(match_state(g).get("across",1)),1)

func facing(g)->int:return 1 if int(match_state(g).get("across",1))>0 else 2

func step(g,dt:float)->void:
	var state:=match_state(g);var toy=g.hoop;var trip=g.mother_walk
	if g.minimap.expanded or g.umbrella.unfocused:return
	if state.phase=="walk":
		if trip.hand.walk_to(g,state.target,dt):
			trip.facing=facing(g);trip.moving=false;change(g,READY)
			g.alert("娘伸着手等我。沿着石板，往她那一边推。",2)
		return
	if state.phase!=HOLDING:return
	delay+=dt
	var gap:float=g.hero.distance_to(toy.foot)
	if delay<1.15 or gap<78 or gap>350:return
	trip.hand.home_route.configure(g,"mother")
	if not trip.hand.home_route.links.clear(g,toy.foot,g.hero,trip.hand.home_route.people):return
	toy.bearing=toy.foot.direction_to(g.hero)
	# Roll just past where her daughter was standing when she let go.
	toy.velocity=toy.bearing*sqrt(2*80*(gap+36)+22*22);toy.cooldown=.2
	change(g,INBOUND);g.play_foley(toy.CLINK);g.alert("娘把圈推回来了。够得着圈沿时，伸手接。",2)

func intercept(g,next:Vector2)->bool:
	if not active(g) or phase(g)!=READY:return false
	var toy=g.hoop
	if next.distance_to(hand(g))>24 or toy.velocity.dot(g.mother_walk.foot-toy.foot)<=0:return false
	toy.foot=hand(g);g.local_spots[toy.ID].p=toy.foot
	toy.velocity=Vector2.ZERO;toy.upright=true;toy.lift=1;toy.stroke=0;toy.side=0
	delay=0;change(g,HOLDING);g.play_foley(toy.CLINK)
	g.alert("娘弯腰接住了铁环。站开一点，她就往我这边推。",1.8);return true

func hand_action(g)->bool:
	if not active(g):return false
	match phase(g):
		HOLDING:return true
		INBOUND:
			var toy=g.hoop
			if g.hero.distance_to(toy.foot)>53:
				g.alert("还差一点，等红绳滚到手边。",1.2);return true
			toy.velocity=Vector2.ZERO;toy.stroke=0;toy.upright=true;toy.lift=1;toy.side=0
			var state:=match_state(g).duplicate()
			state.phase=READY;state.rally=int(state.rally)+1;g.world[GAME]=state
			g.fact("caught_mothers_hoop");g.play_foley(toy.CLINK);g.persist()
			g.alert("我把铁环接在手里。娘还站在那儿，等我再来一趟。",2.4);return true
	return false

func ready_pose(g)->bool:
	return active(g) and phase(g) in [READY,HOLDING] and (phase(g)==HOLDING or g.mother_walk.foot.distance_to(g.hoop.foot)<220)

static func paint_pose(v,p:Vector2,dir:int,scale_:float)->void:
	var h:=38.5*scale_
	var size_:=Vector2(h*CATCH_POSE.get_width()/CATCH_POSE.get_height(),h)
	# Feet occupy the right half of the original left-facing silhouette.
	var face:=1.0 if dir==1 else -1.0
	v.draw_texture_rect(CATCH_POSE,Rect2(p+Vector2(-size_.x*(.64 if face>0 else .36),-h),Vector2(size_.x*face,size_.y)),false)
