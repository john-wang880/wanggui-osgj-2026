extends RefCounted

const INTERVAL := .14
const MAX_POINTS := 768

var elapsed := 0.
var samples := PackedVector3Array()
var splits := PackedFloat64Array()
var interval := INTERVAL
var racing := false
var recording := false
var result := ""

func restore(d:Dictionary)->void:
	elapsed=d.get("time",0.)
	samples=d.get("samples",PackedVector3Array())
	splits=d.get("splits",PackedFloat64Array())
	interval=d.get("interval",INTERVAL)
	racing=d.get("racing",false)
	recording=d.get("recording",false)
	result=d.get("result","")

func save()->Dictionary:
	return {"time":elapsed,"samples":samples,"splits":splits,"interval":interval,"racing":racing,"recording":recording,"result":result}

func begin(start:Vector2,against_best:bool)->void:
	elapsed=0.;interval=INTERVAL
	samples=PackedVector3Array([Vector3(0.,start.x,start.y)])
	splits=PackedFloat64Array()
	recording=true;racing=against_best;result=""

func sample(pos:Vector2,force:bool=false)->void:
	if not recording:return
	if not force and elapsed-samples[-1].x<interval:return
	if samples.size()>=MAX_POINTS:
		var sparse:=PackedVector3Array()
		for i in range(0,samples.size(),2):sparse.append(samples[i])
		samples=sparse;interval*=2.
	var p:=Vector3(elapsed,pos.x,pos.y)
	if absf(samples[-1].x-elapsed)<.00001:samples[-1]=p
	else:samples.append(p)

func gate(pos:Vector2)->void:
	if not recording:return
	sample(pos,true);splits.append(elapsed)

func finish(g,pos:Vector2,record_key:String)->void:
	if not recording or splits.size()!=2:return
	sample(pos,true);recording=false
	var old:Dictionary=g.world.get(record_key,{})
	if racing and not old.is_empty():result=margin(elapsed-old.time)
	if old.is_empty() or elapsed<old.time:
		g.world[record_key]={"time":elapsed,"samples":samples,"splits":splits}

static func time_text(t:float)->String:
	var ds:=roundi(t*10.)
	return "%d:%02d.%d"%[ds/600,(ds/10)%60,ds%10]

static func margin(seconds:float)->String:
	if absf(seconds)<.05:return "和水影同时"
	return ("快了 %.1f 秒" if seconds<0 else "慢了 %.1f 秒")%absf(seconds)

static func at(track:PackedVector3Array,t:float)->Vector2:
	if track.is_empty():return Vector2.ZERO
	var lo:=0;var hi:=track.size()-1
	while hi-lo>1:
		var mid:=(lo+hi)/2
		if track[mid].x<=t:lo=mid
		else:hi=mid
	var a:=track[lo];var b:=track[hi]
	var w:=clampf((t-a.x)/maxf(.00001,b.x-a.x),0.,1.)
	return Vector2(a.y,a.z).lerp(Vector2(b.y,b.z),w)
