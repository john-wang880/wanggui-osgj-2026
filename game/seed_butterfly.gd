extends RefCounted

# The butterfly lands at the crack in the paving, never on the approach
# point used for feet. Its wings and hit test follow the same flight.
const Light:=preload("res://room_light.gd")
const ROSE:=Color("#e95566")
const RIM:=Color("#773d3c")
const BLUSH:=Color("#ffb4a0")
const BODY:=Color("#532f2a")
const SPARK:=Color("#fff2c3")
static var UPPER:=PackedVector2Array([Vector2(0,1),Vector2(1,-6),Vector2(7,-11),Vector2(11,-11),Vector2(10,-5),Vector2(6,-1),Vector2(2,2)])
static var LOWER:=PackedVector2Array([Vector2(0,-1),Vector2(6,-2),Vector2(9,1),Vector2(7,5),Vector2(3,6),Vector2(1,4)])

static func phase(age:float,i:int)->float:
	return fposmod(age*.22+i*.44,1.)

static func at(foot:Vector2,age:float,i:int)->Vector2:
	var u:=minf(phase(age,i)/.78,1.)
	var arc:=sin(u*PI)
	return foot+Vector2(arc*(13.*sin(u*TAU+.4)-4.),-9.-arc*(23.+6.*sin(2.*TAU*u)))

static func draw(v,foot:Vector2,time:float,i:int)->void:
	var p:=at(foot,time,i)
	var t:=time+float(i)*2.1
	var resting:=phase(time,i)>.78
	var angle:=.22*sin(t*3.5)
	var spread:=.29+.71*absf(cos(t*10.)) if not resting else .86+.12*sin(t*4.)
	Light.wash(v,foot,Vector2(23,7),0,Color("#4221159b"))
	Light.wash(v,p,Vector2(26,23),0,Color("#ffdf9366"))
	for side in [-1.,1.]:
		v.draw_set_transform(p,angle,Vector2(side*spread,1.))
		v.draw_colored_polygon(LOWER,ROSE)
		v.draw_polyline(LOWER,RIM,1.,true)
		v.draw_colored_polygon(UPPER,BLUSH)
		v.draw_polyline(UPPER,RIM,1.,true)
		v.draw_line(Vector2(2,-1),Vector2(8,-8),ROSE,2.4,true)
		v.draw_circle(Vector2(8,-8),1.5,SPARK,true,-1.,true)
		v.draw_circle(Vector2(5,2),1.2,SPARK,true,-1.,true)
		v.draw_line(Vector2(0,-3),Vector2(3,-8),BODY,.9,true)
	v.draw_set_transform(p,angle)
	v.draw_line(Vector2(0,-4),Vector2(0,5),BODY,2.5,true)
	v.draw_circle(Vector2(0,-4),1.9,BODY,true,-1,true)
	v.draw_set_transform(Vector2.ZERO)
