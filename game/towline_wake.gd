extends RefCounted

# Sample the displayed ends, not the requested depth. A stopped tray must
# never leave foam on the far side of a post.
const LIFE:=.76
const LIMIT:=14
const SPACING:=23.
const RIM:=Color("#efffe5")
const SHADE:=Color("#0b655e")
const BANK:=63.
var last:=[Vector2.ZERO,Vector2.ZERO]
var ripples:Array[Vector4]=[]

func reset(hull:Transform2D)->void:
	ripples.clear()
	last[0]=hull*Vector2(-126,6)
	last[1]=hull*Vector2(123,6)

func trace(hull:Transform2D)->void:
	for i in 2:
		var point:=hull*Vector2(-126 if i==0 else 123,6)
		var before:Vector2=last[i]
		if point.distance_squared_to(before)<SPACING*SPACING:continue
		var drift:=before.direction_to(point)
		# Leave space for both ends on a large pointer jump.
		var count:=mini(5,floori(before.distance_to(point)/SPACING))
		for j in count:
			var at:=before.lerp(point,float(j)/count)
			if at.y<BANK:continue
			if ripples.size()>=LIMIT:ripples.pop_front()
			ripples.append(Vector4(at.x,at.y,atan2(-drift.y/.63,-drift.x),.2*(count-j-1)/count))
		last[i]=point

func age(dt:float)->void:
	for i in range(ripples.size()-1,-1,-1):
		ripples[i].w+=dt
		if ripples[i].w>=LIFE:ripples.remove_at(i)

func draw(v,posts:Array)->void:
	for r in ripples:
		var t:=r.w/LIFE
		var fade:=(1.-t)*(1.-t)
		var scale_:=17.+sqrt(t)*44.
		var p:=Vector2(r.x,r.y)
		for side in [-1.,1.]:
			var variation:=sin(r.x*5.31+r.y*4.1+side)
			var arc:=PackedVector2Array()
			for i in 11:
				var a:float=r.z+side*(.28+.25*variation+i*(.121+.02*variation))
				var width:float=scale_+3.*variation+1.2*sin(a*4.+r.x)
				var at:=p+Vector2(cos(a),sin(a)*.52)*width
				at.x+=.76*sin(r.x+at.y*.85)
				if at.y<BANK or at.distance_squared_to(posts[0])<24.*24. or at.distance_squared_to(posts[1])<24.*24.:
					if arc.size()>=3:break
					arc.clear()
				else:arc.append(at)
			if arc.size()<3:continue
			v.draw_polyline(arc,Color(SHADE,.38*fade),2.6,true)
			v.draw_polyline(arc,Color(RIM,(.71+.16*variation)*fade),1.1,true)
			if t<.5 and variation>-.42:
				var mark:=arc[-2].lerp(p,.2+.09*variation)
				v.draw_line(mark,mark+Vector2(3.+variation*2.,.4),Color(RIM,.81*fade),1.25,true)
