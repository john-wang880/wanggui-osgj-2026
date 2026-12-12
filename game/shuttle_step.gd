extends RefCounted

# Holding a foot control runs toward the descending arc. It never kicks
# by itself. Release, or make a normal tap when the feather reaches you.
const PRESS:=.13
const MOUSE:=-1
var button:=0
var side:=0
var age:=0.
var travel:=0.
var served:=false

func holding()->bool:return button!=0 and age>=PRESS

func clear()->void:
	button=0
	side=0
	age=0.
	travel=0.
	served=false

func near(w:Dictionary,dir:int)->bool:
	var gap:float=(w.x-w.player)*dir
	return gap>=-13. and gap<=93.

func ready(j,w:Dictionary,dir:int)->bool:
	return w.phase=="air" and w.vh<=0 and w.h<=102 and j.pose_time<=.13 and near(w,dir)

func press(j,g,code:int,dir:int)->void:
	if j.unfocused or button!=0:return
	var w:Dictionary=j.work(g)
	if w.phase=="ground" or ready(j,w,dir):
		j.strike(g,dir)
		return
	button=code
	side=dir
	served=w.phase=="hand"
	if served:j.serve(g,side)

func release(j,g,code:int)->void:
	if button!=code:return
	var w:Dictionary=j.work(g)
	if not j.unfocused and w.phase=="air" and (holding() or not served):
		j.strike(g,side,travel>=85.)
	clear()

func receiving(j,w:Dictionary)->bool:
	return not j.duet or w.leg!="mother"

func tempo(j,w:Dictionary,dt:float)->float:
	if button==0:return dt
	age+=dt
	if not holding() or not receiving(j,w):return dt
	if age-dt<PRESS:
		j.destination=INF
		j.pickup=false
		j.hint=""
	# Stretch just the final descent so a low frame rate still gives
	# several input frames, without changing the trajectory.
	if w.vh<=0 and w.h<=118:return dt*.52
	return dt

func chase(j,w:Dictionary,dt:float)->float:
	var x:float=w.player
	if not holding() or not receiving(j,w):return x
	var disc:float=w.vh*w.vh+2.*j.GRAVITY*(w.h-68.)
	var t:=maxf(0.,(w.vh+sqrt(maxf(0.,disc)))/j.GRAVITY)
	# An outward strike can meet a wall before it comes back down.
	var foot:float=w.x+w.vx*t
	var edge:=clampf(foot,j.LIMITS.x,j.LIMITS.y)
	foot=edge-.4*(foot-edge)
	var aim:=clampf(foot-side*32.,j.LIMITS.x,j.LIMITS.y)
	var step:=move_toward(x,aim,dt*272.)
	travel+=absf(step-x)
	return step
