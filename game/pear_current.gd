extends RefCounted

# Distances on the river are measured on a flat plane. Increasing y
# means upstream, with the bridge opening roughly 840 units away.
const HOLE:=Vector2(861,840)
const WATER:=170.
const DEPTH:=217.
const FOCAL:=335.
const LAUNCH:=Rect2(272,480,201,48)
const KEEP:=Rect2(315,484,165,49)
const AGAIN:=Rect2(480,484,165,49)
const REFILL:=Rect2(496,480,191,48)
const Ink:=preload("res://glance_ink.gd")
const CREAM:=Color("#fff2ce")
const GOLD:=Color("#ffda8b")
var active:=false
var age:=0.
var flowers:Array[Vector2]=[]
var speed:Array[Vector2]=[]
var arrived:Array[float]=[]
var pulses:=[]
var last:=-1.
var home:=0
var finish:=0.

func reset()->void:
	active=false
	pulses.clear()

func start(g)->void:
	reset()
	active=true;age=0.;last=-1.;home=0;finish=0.
	flowers=[Vector2(277,32),Vector2(459,4),Vector2(365,96)]
	speed=[Vector2(-84,58),Vector2(70,40),Vector2(-23,135)]
	arrived=[-1.,-1.,-1.]
	g.play_foley(g.skipping.PLIP)

func scale_at(p:Vector2)->float:
	return FOCAL/(FOCAL+p.y)

func world(p:Vector2)->Vector2:
	var s:=clampf((p.y-WATER)/DEPTH,.246,1.45)
	return Vector2(HOLE.x+(p.x-HOLE.x)/s,FOCAL*(1./s-1.))

func project(p:Vector2)->Vector2:
	var s:=scale_at(p)
	return Vector2(HOLE.x+(p.x-HOLE.x)*s,WATER+DEPTH*s)

func nearest()->int:
	var out:=-1
	for i in 3:
		if arrived[i]<0 and (out<0 or flowers[i].y<flowers[out].y):out=i
	return out

func push(g,p:Vector2)->void:
	if home==3 or p.y<213 or age-last<.20:return
	var at:=world(p)
	var best:=INF
	for i in 3:
		if arrived[i]>=0.:continue
		var d:=project(flowers[i]).distance_to(p)
		if d<best and d<maxf(24.,48.*scale_at(flowers[i])):
			at=flowers[i]-flowers[i].direction_to(HOLE)*72.
			best=d
	pulses.append({"at":at,"radius":0.,"reached":0})
	last=age
	g.play_foley(g.skipping.PLIP)

func stroke(g)->void:
	var n:=nearest()
	if n>=0:push(g,project(flowers[n]))

# Intersect the advancing front once per flower. A single, well placed
# wave can catch several petals. It cannot hit one twice at low refresh.
func expand(dt:float)->void:
	for wave in pulses:
		wave.radius+=710.*dt
		for i in 3:
			if arrived[i]>=0. or wave.reached&(1<<i):continue
			var d:Vector2=flowers[i]-wave.at
			if d.length()>wave.radius:continue
			wave.reached|=1<<i
			var power:=1.-smoothstep(88.,326.,d.length())
			speed[i]=(speed[i]+d.normalized()*power*560.).limit_length(658.)
	while not pulses.is_empty() and pulses[0].radius>=330.:pulses.pop_front()

func advance(g,dt:float)->void:
	age+=dt
	if home==3:finish+=dt
	expand(dt)
	for i in 3:
		if arrived[i]>=0.:continue
		var p:=flowers[i]
		var deep:=smoothstep(475.,739.,p.y)
		var flow:=Vector2(8.*cos(age*1.5+i),0.).lerp((HOLE-p).normalized()*216.,deep)
		var u:=flow+(speed[i]-flow)*exp(-dt*1.85)
		p+=u*dt
		# A curl along the far stones brings the blossoms back into
		# reach of a wave. There is no loss from a stray tap.
		var low:=lerpf(135.,716.,smoothstep(170.,798.,p.y))
		var high:=minf(1180.,HOLE.x+62./scale_at(p))
		if p.x<low or p.x>high:
			p.x=clampf(p.x,low,high)
			u.x=(1. if p.x<=low else -1.)*absf(u.x)*.34
		if p.y< -61.:p.y=-61.;u.y=absf(u.y)*.37
		p.y=minf(p.y,HOLE.y)
		if p.distance_to(HOLE)<52.:
			arrived[i]=age
			home+=1
			g.skipping.bells.chime([.84,1.,1.26][home-1],-12.)
		speed[i]=u;flowers[i]=p

func tick(g,dt:float)->void:
	var rest:=minf(dt,.16)
	while rest>0.:
		var step:=minf(rest,1./90.)
		advance(g,step)
		rest-=step
	g.renderer.queue_redraw()

func ripples(v,p:Vector2,r:float,a:float)->void:
	if a<=0.:return
	var s:=scale_at(p)
	var place:=project(p)
	v.draw_set_transform(place,0.,Vector2(s,.59*s*s))
	for i in 3:
		var t:=i*TAU/3.+.23
		v.draw_arc(Vector2.ZERO,r,t,t+1.95,25,Color("#fff6cb",a),2./s,true)
		if r>15.:v.draw_arc(Vector2.ZERO,r-10.,t+.2,t+1.35,15,Color("#85caba",a*.76),1.7/s,true)
	v.draw_set_transform(Vector2.ZERO)

# Project the large travelling ring point by point. A single ellipse
# around the touch would run up the steps on the left bank.
func wave_front(v,wave)->void:
	var fade:=1.-smoothstep(74.,319.,wave.radius)
	if fade<=0.:return
	for j in 2:
		var r:float=wave.radius-12.*j
		if r<=1.:continue
		var part:=PackedVector2Array()
		for n in 81:
			var angle:=n*TAU/80.
			var p:Vector2=wave.at+Vector2.from_angle(angle)*r
			if p.y> -155.:
				var q:=project(p)
				var bank:=286. if q.x<160. else (273. if q.x<314. else (259. if q.x<540. else 241.))
				if q.y>bank and q.x> -6. and q.x<966. and cos(angle*3.+j*.36)> -.94:
					part.append(q)
					continue
			if part.size()>1:v.draw_polyline(part,Color("#ffedb1",fade*(.74-.38*j)),1.7-j*.4,true)
			part.clear()
		if part.size()>1:v.draw_polyline(part,Color("#ffedb1",fade*(.74-.38*j)),1.7-j*.4,true)

func draw(v,g,dip)->void:
	var art:Texture2D=dip.SHEET
	var framing:=smoothstep(.0,2.75,finish)
	var zoom:=1.+.64*framing
	var origin:=Vector2(-960.,-189.)*(zoom-1.)
	v.draw_texture_rect(dip.CANAL,Rect2(origin,Vector2(960,540)*zoom),false)
	var goal:=origin+project(HOLE)*zoom
	for i in 22:
		var d:=float(i)/22.
		var pt:=goal+Vector2(sin(i*1.8+age*.9)*25.-d*8.,7.+d*77.+3.*sin(i*4.+age*1.75))*zoom
		var h:=Vector2(4.+2.*sin(i+age*2.)+3.*d,0.)*zoom
		v.draw_line(pt-h,pt+h,Color("#ffe699",(.14+.12*sin(i*1.6+age*1.63))*(1.-d)),1.4*zoom,true)
	var f:=.5+.5*sin(age*2.7)
	dip.glow(v,goal-Vector2(0,4),Vector2(47,36),.35+.27*f)
	for i in 3:
		var p:=goal+Vector2((i-1)*16,-7-3*(i%2))*zoom
		if i<home:dip.flower(v,art,p,15.*zoom,.25*i,.92)
		else:v.draw_arc(p,2.+f,0.,TAU,16,Color("#fff5be"),1.4,true)
	for wave in pulses:
		wave_front(v,wave)
	for i in 3:
		var p:=flowers[i]
		var pt:=origin+project(p)*zoom
		var s:=scale_at(p)
		if arrived[i]>=0.:
			var t:=age-arrived[i]
			if t<1.:
				dip.glow(v,pt,Vector2(52,20),1.-t)
				if home<3:ripples(v,p,24.+t*109.,1.-t)
			continue
		var a:=sin(i+age*1.7)*.19+age*.1
		var at:=pt+Vector2(0,2.*cos(i+age*2.3))*s
		var drift:=speed[i].length()
		var r:=36.+sin(age*3.+i)*5.
		ripples(v,p,r,.37)
		if drift>12.:
			for j in 3:
				var wake:=p-speed[i].normalized()*(r+15.+j*15.)
				ripples(v,wake,13.+j*9.,(.41-.11*j)*minf(1.,drift/235.))
		dip.flower(v,art,at+Vector2(0,14)*s,47.*s,-a,.53,.18)
		dip.glow(v,at,Vector2(51,28)*s,.39)
		dip.flower(v,art,at,50.*s,a,.61+.13*scale_at(p))
	var n:=nearest()
	if n>=0 and age-last>2.6:
		var guide:=flowers[n]-flowers[n].direction_to(HOLE)*75.
		var loop:=fmod(age,1.58)/1.58
		ripples(v,guide,12.+loop*56.,.75*(1.-loop))
		Ink.drop(v,project(guide),GOLD,4.)
	Ink.wash(v,Vector2(480,534),Vector2(431,105),.87)
	var words:="在花后面拨水，送它们过桥。"
	var hint:="点水面   ·   空格   拨一下"
	if home==3:
		words="那年，爹在桥那头，替我接住了。"
		v.center(KEEP.get_center()+Vector2(0,3),"F   夹进手记" if not g.notes.has(dip.NOTE) else "F   翻到花那页",16,GOLD,true)
		hint="R   再接一瓢"
	v.center(Vector2(480,479),words,20,CREAM,true)
	v.center(AGAIN.get_center()+Vector2(0,3) if home==3 else Vector2(480,510),hint,16,GOLD,true)
