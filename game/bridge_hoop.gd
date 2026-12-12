extends RefCounted

const IRON:=preload("res://assets/bridge_iron_hoop.webp")
const CLINK:=preload("res://assets/little_bell.wav")
const ID:="bridge_hoop"
const START:=Vector2(404,516)
const WEST:=Vector2(555,516)
const EAST:=Vector2(967,516)
const BUTTON:=Rect2(401,486,153,34)
const RADIUS:=27.0
var volley:=preload("res://hoop_pass.gd").new()
var foot:=START
var velocity:=Vector2.ZERO
var bearing:=Vector2.RIGHT
var angle:=0.0
var lift:=.25
var upright:=false
var touched:=false
var side:=0
var stroke:=0.0
var cooldown:=0.0
var local:=false

func enter(g)->void:
	local=g.room=="street"
	upright=false;velocity=Vector2.ZERO;side=0;stroke=0;cooldown=0
	if not local:return
	var old:Dictionary=g.world.get(ID,{})
	foot=old.get("at",START);bearing=old.get("bearing",Vector2.RIGHT)
	if not g.Map.on_floor("street",foot,g.world):foot=START
	angle=float(old.get("angle",0));touched=not old.is_empty()
	upright=old.get("upright",false);side=int(old.get("side",0))
	velocity=old.get("velocity",Vector2.ZERO) if upright else Vector2.ZERO
	lift=1 if upright else (.22 if touched else .72)

func keep(g,leaving:=false)->void:
	if local and touched:
		var saved:={"at":foot,"bearing":bearing,"angle":angle}
		if upright and not leaving:
			saved.merge({"upright":true,"velocity":velocity,"side":side})
		g.world[ID]=saved

func fall(g,hit:bool)->void:
	if not upright:return
	if volley.active(g) and volley.phase(g)==volley.INBOUND:volley.change(g,volley.READY)
	velocity=Vector2.ZERO;upright=false;side=0;stroke=0
	g.play_foley(preload("res://assets/step_stone.wav"))
	g.alert("铁环磕在边上，打了个旋儿。靠近还能扶起来。" if hit else "铁环晃了两下，在石板上躺平了。",2)
	keep(g);g.persist()

func reachable(g)->bool:return local and foot.distance_to(g.hero)<74

func prop_box()->Rect2:
	var height:=RADIUS*2*maxf(lift,.35)
	return Rect2(foot-Vector2(31,height+4),Vector2(62,height+13))

func action(g)->void:
	if not reachable(g):return
	if upright:push(g);return
	touched=true;upright=true;lift=1;cooldown=0;side=0
	g.alert("扶稳了。沿石板推着走，让铁环滚过桥头的两道粉线。",3.5)
	keep(g);g.persist()

func push(g)->void:
	if not reachable(g) or cooldown>0:return
	if volley.hand_action(g):return
	if not upright:action(g);return
	var steering:=Input.get_vector("walk_w","walk_e","walk_n","walk_s")
	if steering.length_squared()<.01 and g.scene_walk.destination.is_finite():
		steering=g.hero.direction_to(g.scene_walk.destination)
	if steering.length_squared()<.01 and velocity.length()>0:steering=bearing
	if steering.length_squared()<.01:
		steering=g.hero.direction_to(foot) if g.hero.distance_to(foot)>7 else bearing
	if velocity.length()>0:bearing=bearing.slerp(steering.normalized(),.72).normalized()
	else:bearing=steering.normalized()
	velocity=bearing*(225 if velocity.length()>40 else 194);stroke=.42;cooldown=.20
	g.play_foley(CLINK);g.renderer.queue_redraw()

func tick(g,dt:float)->void:
	if not local or g.minimap.expanded or g.umbrella.unfocused:return
	var span:=minf(.08,dt)
	cooldown=maxf(0,cooldown-span);stroke=maxf(0,stroke-span)
	if not upright:
		if touched:lift=move_toward(lift,.22,span*2)
		return
	if velocity.is_zero_approx():
		if not reachable(g) and not (volley.active(g) and volley.phase(g)==volley.HOLDING):fall(g,false)
		return
	var from:=foot
	var next:=foot+velocity*span
	var threshold:bool=next.y<419 and (absf(next.x-317)<55 or absf(next.x-1233)<55 or absf(next.x-1454)<32)
	if threshold or g.Excursion.crossed("street",next+bearing*10,bearing)!="" or not g.Map.on_floor("street",next,g.world):
		fall(g,true);return
	if volley.intercept(g,next):return
	for spot in g.hotspots:
		if spot.person and next.distance_squared_to(spot.p)<17*17:
			fall(g,true);return
	foot=next;g.local_spots[ID].p=foot
	angle=wrapf(angle+from.distance_to(foot)*signf(bearing.x if absf(bearing.x)>.1 else bearing.y)/RADIUS,-PI,PI)
	velocity=velocity.move_toward(Vector2.ZERO,80*span)
	lift=clampf(.48+velocity.length()/140,.48,1)
	for i in 2:
		var gate:Vector2=[WEST,EAST][i]
		if (from.x-gate.x)*(foot.x-gate.x)>0 or absf(foot.y-gate.y)>27:continue
		var entry_dir:int=1 if i==0 else -1
		if side==entry_dir and signf(velocity.x)!=entry_dir:side=0
		elif side==-entry_dir and signf(velocity.x)==side:
			var first:bool=not g.notes.has("rolled_bridge")
			g.fact("rolled_bridge");side=0
			g.alert("红线头滚过了另一道粉线！一整座柳桥，环都没倒。" if first else "从这一头滚到那一头，又走了一趟。",3)
			g.persist()
		elif signf(velocity.x)==entry_dir and side==0:
			side=entry_dir;g.alert("过了第一道粉线。另一道在对岸。",1.8)
	if velocity.length()<22:fall(g,false)

func click(g,at:Vector2)->bool:
	if not local:return false
	if upright and BUTTON.has_point(at):
		if volley.hand_action(g):return true
		if reachable(g):push(g)
		else:g.alert("赶近几步，推杆才够得着。",1.4)
		return true
	if upright and reachable(g) and prop_box().has_point(g.cam+at/g.zoom_factor):
		push(g);return true
	return false

func hud(v,g)->void:
	if not local or not upright or g.minimap.expanded:return
	v.draw_rect(BUTTON,Color("#2e4039ed"))
	var caption:="K　轻推圈沿" if reachable(g) else "赶上铁环"
	if volley.active(g):
		if volley.phase(g)==volley.HOLDING:caption="站开，等娘回推"
		elif volley.phase(g)==volley.INBOUND:caption="K　接住铁环" if foot.distance_to(g.hero)<=53 else "等铁环滚近"
	v.center(BUTTON.get_center()+Vector2(0,5),caption,16,v.CREAM)

func chalk(v,at:Vector2,dir_:int)->void:
	var tint:=Color("#f4e9c6bf")
	for j in 4:
		var start:=at+Vector2(sin(float(j)*1.8)*1.4,-23+j*13)
		v.draw_line(start,start+Vector2(.8,9),tint,2.3,true)
	var tail:=at+Vector2(dir_*10,8)
	for j in [-1,1]:
		v.draw_line(tail-Vector2(dir_*4,j*3),tail+Vector2(dir_*5,0),tint,1.9,true)

func draw(v,g,view:Rect2)->void:
	if not local:return
	if view.has_point(WEST):chalk(v,WEST,1)
	if view.has_point(EAST):chalk(v,EAST,-1)
	if not upright and not view.intersects(prop_box()):return
	var factor:=lift
	var centre:=foot-Vector2(0,RADIUS*factor)
	v.draw_set_transform(foot+Vector2(3,1),0,Vector2(24,4+12*(1-factor)))
	v.draw_circle(Vector2.ZERO,1,Color("#4238284d"),true,-1,true)
	v.draw_set_transform(Vector2.ZERO)
	# Rotate the red binding in the plane of the ring before projecting onto the paving.
	var axes:=Transform2D(Vector2(.83,0),Vector2(.20*(1-factor),factor),centre)
	v.draw_set_transform_matrix(axes*Transform2D(angle,Vector2.ZERO))
	v.draw_texture_rect(IRON,Rect2(-RADIUS,-RADIUS,RADIUS*2,RADIUS*2),false)
	v.draw_set_transform(Vector2.ZERO)
	if upright and reachable(g) and not (volley.active(g) and volley.phase(g) in [volley.HOLDING,volley.INBOUND]):
		var hand:Vector2=g.drawn_hero+Vector2(8 if foot.x>=g.hero.x else -8,-40)
		var point:=foot+Vector2(-bearing.x*14,-12)
		var end:=point+(hand-point).normalized()*(5 if stroke>.06 else 13)
		if end.distance_to(hand)<95:
			v.draw_line(hand,end,Color("#473325"),3.8,true);v.draw_line(hand+Vector2(0,-.6),end,Color("#be9a60"),1.8,true)
			v.draw_line(end,end+Vector2(bearing.x*4,-4),Color("#574d40"),2,true)
	elif not upright:
		var base:=foot+Vector2(5,2)
		v.draw_line(base+Vector2(-28,0),base+Vector2(18,-12),Color("#634d37"),3,true)
		v.draw_line(base+Vector2(18,-12),base+Vector2(20,-16),Color("#4b514e"),2,true)
