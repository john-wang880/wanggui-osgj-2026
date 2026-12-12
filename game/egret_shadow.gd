extends RefCounted

# Ten poses per second, never more than a minute. Replay uses the same
# fixed race clock that stops when a browser loses focus.
const RATE:=10
const MAX_SECONDS:=60
const SWITCH:=Rect2(719,12,220,63)
const Ink:=preload("res://glance_ink.gd")
const Art:=preload("res://art_base.gd")
const ICE:=Color("#a8f5ec")
var best:=0.
var shown:=true
var poses:=PackedVector3Array()
var trial:=PackedVector3Array()

func available() -> bool:return poses.size()>1

func accept(path:Variant) -> bool:
	if best<=0 or best>MAX_SECONDS or not is_finite(best):return false
	if not path is PackedVector3Array or path.size()!=floori(best*RATE+.0001)+1:return false
	for mark in path:
		if not mark.is_finite() or mark.x<0. or mark.x>1536. or mark.y<0. or mark.y>1024. or mark.z<0 or mark.z>=16:return false
	return true

func start(g,r) -> void:
	best=r.best(g)
	var path=g.world.get("egret_shadow_"+r.course)
	poses=path if accept(path) else PackedVector3Array()
	trial=PackedVector3Array()

func sample(g,t:float,dt:float) -> void:
	if dt<=0 or t>MAX_SECONDS or best>0. and t>best:return
	var next:=float(trial.size())/RATE
	if next>t+.00001:return
	var frame:=floori(g.walk_time*8.4)%4 if g.moving else 0
	var code:int=g.facing*4+frame
	# Interpolate crossings of sample times on different physics steps.
	while next<=t+.00001:
		var point:Vector2=g.previous_hero.lerp(g.hero,clampf(1.-(t-next)/dt,0.,1.))
		trial.append(Vector3(point.x,point.y,code))
		next=float(trial.size())/RATE

func finish(g,r) -> void:
	if not r.record:return
	var key:String="egret_shadow_"+r.course
	if r.time<=MAX_SECONDS and trial.size()>1:g.world[key]=trial
	else:g.world.erase(key)

func toggle(g) -> void:
	shown=not shown
	g.play_foley(g.egret_run.SWISH)
	g.renderer.queue_redraw()

func pose_at(time:float) -> Vector3:
	var t:=clampf(time*RATE,0.,float(poses.size()-1))
	var i:=floori(t)
	var current:=poses[i]
	var next:=poses[mini(i+1,poses.size()-1)]
	return Vector3(lerpf(current.x,next.x,t-i),lerpf(current.y,next.y,t-i),current.z)

func draw(v,hero:Vector2,time:float) -> void:
	if not shown or not available():return
	var pose:=pose_at(time)
	var foot:=Vector2(pose.x,pose.y)
	var gap:=foot.distance_to(hero)
	var strength:=smoothstep(16.,62.,gap)
	if strength<1./255.:return
	var p:Vector2=foot-v.position
	var walker:=Art.actor_sheet("acheng")
	var size:=walker.get_size()*.25
	var step:=int(pose.z)
	var source:=Rect2(Vector2(step%4,step/4)*size,size)
	var mark:=p-Vector2(0,104)
	Ink.Light.wash(v,mark,Vector2(27,27),0.,Color(ICE,.46*strength))
	# Fade both diamonds. Scaling the rim to zero can collapse its vertices.
	Ink.drop(v,mark,Color(Color("#113332"),strength),8.)
	Ink.drop(v,mark,Color(ICE,strength),6.)
	Ink.Light.wash(v,p-Vector2(0,43),Vector2(40,75),0.,Color(ICE,.29*strength))
	v.draw_texture_rect_region(walker,Rect2(p-Vector2(40,100),Vector2(80,108)),source,Color(1.3,2.3,2.5,.66*strength))
	v.draw_arc(p,16,.18,PI-.18,18,Color(ICE,.7*strength),1.4,true)

func hud(v) -> void:
	if not available():return
	Ink.wash(v,Vector2(858,33),Vector2(191,66),.89)
	Ink.drop(v,Vector2(795,26),ICE,6.)
	v.label_text(Vector2(809,32),"最快  %.2f 秒"%best,16,Color("#fff4d9"),true)
	v.label_text(Vector2(787,58),"G   收起旧影" if shown else "G   追上旧影",15,ICE,true)
