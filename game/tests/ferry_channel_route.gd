extends SceneTree

const Helm := preload("res://ferry_helm.gd")
var h := Helm.new()
var attempts := 0
var failures := []

# The six exact checks from the original helmsman's view are the reference,
# including the ellipse of the bridge pier and points on the waterline.
func water(p:Vector2)->bool:
	if p.x<21 or p.x>944 or p.y<0 or p.y>448:return false
	if Geometry2D.is_point_in_polygon(p,Helm.UPPER) or Geometry2D.is_point_in_polygon(p,Helm.LOWER):return false
	return ((p-Helm.PIER)/Vector2(52,20)).length()>1

func exact(at:Vector2,angle:float)->bool:
	var bow:=Vector2.from_angle(angle)
	var beam:=bow.orthogonal()*6
	for offset in [-31,0,36]:
		var cross:Vector2=at+bow*offset
		if not water(cross+beam) or not water(cross-beam):return false
	return true

func verify(at:Vector2,angle:float)->void:
	attempts+=1
	if h.water(at)!=water(at) or h.fits(at,angle)!=exact(at,angle):
		if failures.size()<6:failures.append(str(at," ",angle))

func _initialize()->void:
	for bank in [Helm.UPPER,Helm.LOWER]:
		for point in bank:
			for offset in [Vector2.ZERO,Vector2(.01,.01),Vector2(-.01,-.01)]:
				verify(point+offset,0.)
	for x in range(0,960,Helm.COLUMN):
		var span:=Helm.channel[floori(float(x)/Helm.COLUMN)]
		for dx in [-.001,0.,.001]:
			for y in [span.x,span.y]:
				for dy in [-.001,0.,.001]:
					for turn in [-1.22,-.22,0.,.22,1.22]:
						verify(Vector2(x+dx,y+dy),turn)
	var rng:=RandomNumberGenerator.new()
	rng.seed=243
	for i in 12000:
		var center:=Vector2(rng.randf_range(-25,980),rng.randf_range(-20,480))
		if i%3==0:center=Helm.PIER+Vector2.from_angle(i*.19)*Vector2(91,58)*rng.randf_range(.3,1.2)
		verify(center,rng.randf_range(-1.22,1.22))
	print("FERRY_CHANNEL ",JSON.stringify({"passed":failures.is_empty(),"samples":attempts,"errors":failures}))
	quit(0 if failures.is_empty() else 1)
