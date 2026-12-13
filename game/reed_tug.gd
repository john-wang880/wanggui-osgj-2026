extends RefCounted

const Light:=preload("res://room_light.gd")
const TUG:=preload("res://assets/reed_tug.wav")
const CYCLE:=2.55
const GATHER:=.46
const DART:=.92
const EASE:=1.96
const SILK:=Color("#efe5c6c9")
const TIGHT:=Color("#ffad58")
const LEAD:=Color("#fff8c2")

# The stroke and the note share the fish's clock. A long frame can cross
# the cue in one step. Play it on crossing, never once per rendered frame.
static func crossed(age:float,step:float)->bool:
	return floori((age-GATHER)/CYCLE)>floori((age-step-GATHER)/CYCLE)

static func strand(v,f,tip:Vector2,mouth:Vector2)->void:
	if f.phase!=f.Phase.PLAYING:
		var middle:=(tip+mouth)*.5+Vector2(0,14)
		v.draw_polyline(PackedVector2Array([tip,middle,mouth]),SILK,1.15,true)
		return
	var t:=fmod(f.age,CYCLE)
	var warning:bool=f.about_to_run()
	var taut:float=clampf(f.strain*1.28,0.,1.)
	var pulse:=clampf((t-GATHER)/(DART-GATHER),0.,1.)
	var pulling:bool=f.held and not f.fork.yields_to_fish(f)
	var bow:float=0. if pulling else 17.*(1.-taut)
	var light:float=(.58+.42*pulse) if warning else (taut if f.running() and pulling else 0.)
	var strand_:=PackedVector2Array()
	var direction:=tip.direction_to(mouth).orthogonal()
	for i in 17:
		var u:=i/16.
		var tremor:float=sin(TAU*u+f.age*36)*light*1.9
		strand_.append(tip.lerp(mouth,u)+(Vector2(0,bow)+direction*tremor)*4.*u*(1.-u))
	if light>0.:
		v.draw_polyline(strand_,Color("#663318",light*.58),4.2,true)
	var tint:=SILK.lerp(TIGHT,light)
	v.draw_polyline(strand_,tint,1.15+light*1.45,true)
	if not warning:return
	# The glint travels up the line from the float to the bending tip.
	var at:Vector2=strand_[roundi(16*(1.-pulse))]
	Light.wash(v,at,Vector2(33.,33.),0.,Color("#ffb546",.86))
	v.draw_line(at+Vector2(-7,0),at+Vector2(7,0),LEAD,1.4,true)
	v.draw_line(at+Vector2(0,-10),at+Vector2(0,10),LEAD,1.7,true)
	v.draw_circle(at,3.4,LEAD,true,-1,true)
	Light.wash(v,mouth,Vector2(54,25),0.,Color("#ffd17d",.65))
	v.draw_set_transform(mouth,0.,Vector2(1.,.37))
	for side in [-1.,1.]:
		var angle:float=0. if side>0. else PI
		v.draw_arc(Vector2.ZERO,27.+pulse*11.,angle-.76,angle+.76,12,LEAD,2.,true)
	v.draw_set_transform(Vector2.ZERO)
