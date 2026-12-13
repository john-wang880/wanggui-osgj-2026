extends RefCounted

# Follow one material point along the hem. A hand lifts its own side
# further, and tension through the weave draws up the other end.
const HEIGHT:=258.
const TURN:=143.
const SLICES:=34
var held:=false
var start:=Vector2.ZERO
var height:=0.
var grip:=.5

func begin(at:Vector2,cloth:Rect2)->void:
	start=at;held=true
	grip=clampf((at.x-cloth.position.x)/cloth.size.x,0.,1.)

func pull(at:Vector2)->void:
	height=clampf(start.y-at.y,0.,HEIGHT)

func drop()->void:
	height=0.;held=false

func position(t:float)->float:
	return height*(1.-.62*absf(t-grip))

func seam(v,x:float,top:float,bottom:float)->void:
	if bottom-top<5:return
	v.draw_line(Vector2(x,top),Vector2(x,bottom),Color("#5447356b"),7.,true)
	v.draw_line(Vector2(x,top),Vector2(x,bottom),Color("#cdc0a2"),3.5,true)
	for i in floori((bottom-top)/14.):
		var a:=Vector2(x+sin(.6*i),top+i*14.)
		v.draw_line(a-Vector2(2,0),a+Vector2(3,6),Color("#503e29c2"),1.25,true)

func sheet(v,cloth:Rect2,front:bool)->void:
	var tex:Texture2D=v.FLOWER_CLOTH
	var edge:=PackedVector2Array()
	var rolled:=PackedVector2Array()
	var crease_uv:=PackedVector2Array()
	var prev_uv:=0.
	var prev_y:=0.
	var prev_lit:=Color.WHITE
	var turning:=height>1.
	var stitch:=2
	# The fold sits halfway between the old hem and the lifted one.
	# Share one texture at the crease so no new flower appears there.
	for i in SLICES+1:
		var t:=float(i)/SLICES
		var angle:=t*TAU
		var u:=t if front else 1.-t
		var fall:=9.*sin(angle*.5)+2.*sin(angle*4.)+1.5*sin(angle*9.)
		var hem:=cloth.position+Vector2(t*cloth.size.x+3.*sin(angle*3.),cloth.size.y+fall)
		var lift:=position(t) if turning else 0.
		var ratio:=.5*lift/(cloth.size.y+fall)
		var line:=hem.lerp(Vector2(cloth.position.x+cloth.size.x*t,cloth.position.y),ratio)
		var tip:=hem-Vector2(0,lift)
		var light:=.93+.063*sin(angle*5.)+.04*sin(angle*8.-.4)-.06*t
		var lit:=Color(light,light,light)
		if i>0:
			var top:=cloth.position+Vector2(cloth.size.x*t,0)
			var face:=PackedVector2Array([top-Vector2(cloth.size.x/SLICES,0),top,line,edge[-1]])
			var uv:=PackedVector2Array([Vector2(prev_uv,0),Vector2(u,0),Vector2(u,1.-ratio),Vector2(prev_uv,prev_y)])
			var colors:=PackedColorArray([prev_lit,lit,lit.darkened(.05),prev_lit.darkened(.05)])
			v.draw_polygon(face,colors,uv,tex)
		edge.append(line)
		if turning:
			rolled.append(tip)
			crease_uv.append(Vector2(u,1.-ratio))
		prev_uv=u;prev_y=1.-ratio;prev_lit=lit
	if not front:
		var back:=edge.duplicate()
		back.append(Vector2(cloth.end.x,cloth.position.y));back.append(cloth.position)
		v.draw_colored_polygon(back,Color("#a39d8892"))
		seam(v,edge[stitch].x,cloth.position.y,edge[stitch].y)
	if turning:
		v.draw_polyline(rolled,Color("#12172370"),10.,true)
		for i in range(1,SLICES+1):
			var flap:=PackedVector2Array([rolled[i-1],rolled[i],edge[i],edge[i-1]])
			var a:=crease_uv[i-1]
			var b:=crease_uv[i]
			var uv:=PackedVector2Array([Vector2(a.x,1.),Vector2(b.x,1.),b,a])
			v.draw_polygon(flap,PackedColorArray([Color.WHITE,Color.WHITE,Color("#878484"),Color("#878484")]),uv,tex)
			if front:v.draw_colored_polygon(flap,Color("#a39d8892"))
		if front:seam(v,rolled[stitch].x,rolled[stitch].y,edge[stitch].y)
		v.draw_polyline(rolled,Color("#ebd7bc"),1.5,true)
	v.draw_polyline(edge,Color("#edcd9175"),1.5,true)
