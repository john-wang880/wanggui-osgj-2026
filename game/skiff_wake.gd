extends RefCounted

# Leave each crest in world space. Steering changes the next one,
# never the direction of a wave that has already left the boat.
const LIFE := 1.25
const SPACING := .05
const CAP := 26
const SPRAY := Color("#fffde8")
const FOAM := Color("#b9f5df")
var points := PackedVector2Array()
var beams := PackedVector2Array()
var born := PackedFloat32Array()
var clock := 0.
var next := 0.
var last := Vector2.INF

func clear()->void:
	points.clear();beams.clear();born.clear()
	last=Vector2.INF;clock=0.;next=0.

func step(at:Vector2,dt:float)->void:
	clock+=dt
	if clock<next:return
	next=clock+SPACING-.00001
	while not born.is_empty() and (clock-born[0]>=LIFE or born.size()>=CAP):
		points.remove_at(0);beams.remove_at(0);born.remove_at(0)
	if not last.is_finite():
		last=at
		return
	var travel:=at-last
	last=at
	if travel.length_squared()<.5:return
	var beam:=travel.normalized().orthogonal()
	if not beams.is_empty() and beam.dot(beams[-1])>0.:
		beam=beams[-1].lerp(beam,.66).normalized()
	points.append(at)
	beams.append(beam)
	born.append(clock)

func draw(v)->void:
	if born.size()<2:return
	var left:=PackedVector2Array()
	var right:=PackedVector2Array()
	var light:=PackedColorArray()
	var glints:=PackedVector2Array()
	var fade:=PackedColorArray()
	for i in born.size():
		var age:=clampf((clock-born[i])/LIFE,0.,1.)
		var span:=7.+36.*age-9.*age*age
		var weight:=(1.-age)*(1.-age)*smoothstep(.0,.09,age)
		var wobble:=sin(born[i]*17.+age*4.)
		var a:=points[i]-beams[i]*(span+1.2*wobble)
		var b:=points[i]+beams[i]*(span-.8*wobble)
		left.append(a);right.append(b)
		light.append(Color(FOAM,weight*(.82+.17*wobble)))
		if i==0 or absf(wobble)<.28:continue
		var wave:=left if wobble>0. else right
		var offset:=beams[i]*wobble*3.
		glints.append(wave[i]+offset)
		glints.append(wave[i].lerp(wave[i-1],.69)+offset)
		fade.append(Color(SPRAY,weight*.86))
	v.draw_polyline_colors(left,light,1.55,true)
	v.draw_polyline_colors(right,light,1.55,true)
	if not glints.is_empty():v.draw_multiline_colors(glints,fade,1.3,true)
