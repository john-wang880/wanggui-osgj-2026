extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Stones:=preload("res://slab_steps.gd")
const LILY:=preload("res://assets/water_lily.svg")
const TITLE:="听水"
const KEYS:=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]
const PADS:=[Vector2(399,459),Vector2(464,353),Vector2(584,409),Vector2(661,309),Vector2(851,256)]
const BACK:=Rect2(24,471,152,47)
var echo:=preload("res://lily_echo.gd").new()
var open:=false
var stroke:=false
var hover:=-1
var struck:=[-2.,-2.,-2.,-2.,-2.]
var last:=Vector2.ZERO
const PAD_TOP:=Vector2(0,12)
var voices:Array[AudioStreamPlayer]=[]

static func menu(fresh:bool,browser:bool)->Array:
	var items:=["开始行走"] if fresh else ["续上次的脚步","从头开始"]
	items.append_array(["水街片段",TITLE])
	if not browser:items.append("退出游戏")
	return items

func show(g)->void:
	if open:return
	open=true
	# One voice per lily lets the last note trail across the next.
	for pitch in Stones.SCALE:
		var voice:=AudioStreamPlayer.new()
		voice.stream=g.skipping.bells.Chime
		voice.volume_db=-15.
		voice.pitch_scale=pitch
		g.dusk_lamp.add_child(voice)
		voices.append(voice)
	g.dusk_lamp.tow.reset()
	g.dusk_lamp.surge=0.
	g.dusk_lamp.ripple=2.
	struck.fill(-2.)
	release()
	g.renderer.queue_redraw()

func release()->void:
	stroke=false
	echo.next=-1
	hover=-1

func close(g)->void:
	release()
	open=false
	echo.clear()
	for voice in voices:
		voice.stop()
		voice.queue_free()
	voices.clear()
	g.dusk_lamp.ripple=2.
	g.renderer.queue_redraw()

func sound(g,i:int)->void:
	echo.add(g,i)
	ring(g,i)

func ring(g,i:int)->void:
	struck[i]=g.dusk_lamp.age
	voices[i].play()
	g.dusk_lamp.queue_redraw()

func hit(p:Vector2)->int:
	for i in PADS.size():
		if ((p-PADS[i]+PAD_TOP)/Vector2(50,39)).length_squared()<1. or p.distance_to(PADS[i]+Vector2(0,30))<20.:return i
	return -1

# A quick sweep can cross a whole flower between two pointer events.
func move(g,p:Vector2)->void:
	var count:=clampi(ceili(last.distance_to(p)/11.),1,100) if stroke else 1
	for j in range(1,count+1):
		var i:=hit(last.lerp(p,float(j)/count))
		if stroke and i>=0 and i!=hover:sound(g,i)
		hover=i
	last=p

func input(g,e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_Q]:close(g)
		elif e.keycode==KEY_R:echo.play(g,self)
		elif e.keycode==KEY_T:echo.follow(g,self)
		elif e.keycode in KEYS:sound(g,KEYS.find(e.keycode))
	elif e is InputEventMouse:
		var p:Vector2=g.renderer.make_input_local(e).position
		if e is InputEventMouseMotion:move(g,p)
		elif e is InputEventMouseButton:
			if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:close(g)
			elif e.button_index==MOUSE_BUTTON_LEFT:
				if e.pressed:
					if BACK.has_point(p):close(g);return
					if echo.press(g,self,p):return
					hover=-1
					stroke=true
					last=p
				move(g,p)
				if e.pressed and hover<0 and p.x>370:g.dusk_lamp.splash(g,p)
				if not e.pressed:stroke=false

func shore(v)->void:
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,392,540),false)
	echo.shore(v)
	Ink.action(v,BACK,"Esc","返回标题",false,Ink.GREEN)
	v.center(Vector2(94,104),"听",48,Ink.HONEY,true)
	v.center(Vector2(94,162),"水",48,Ink.HONEY,true)
	Ink.drop(v,Vector2(94,189),Ink.HONEY,4.)
	v.label_text(Vector2(43,259),"划过睡莲",22,v.CREAM,true)
	v.label_text(Vector2(43,292),"或按数字 1 至 5",16,Ink.GREEN,true)

func draw(lamp)->void:
	echo.draw(lamp,self)
	for i in PADS.size():
		var t:float=lamp.age-struck[i]
		var glow:=maxf(0.,1.-t/1.24)
		var s:float=lerpf(.53,.81,inverse_lerp(256.,459.,PADS[i].y))
		var p:Vector2=PADS[i]+Vector2(2.*cos(i+lamp.age*.73),1.4*sin(i*3.+lamp.age*1.3)+sin(t*12.)*glow*4.)
		if glow>0.:
			lamp.ring(p,32.*s+78.*sqrt(t),.86*glow,Ink.HONEY)
			lamp.ring(p,21.*s+50.*sqrt(t),.58*glow,Ink.GREEN)
		if i==hover:lamp.ring(p,71.*s,.86,Ink.HONEY)
		lamp.halo(lamp,p-Vector2(0,13),Vector2(146,91)*s,.14+.62*glow+(.28 if hover==i else 0.))
		var tilt:=.08*sin(5.*i)+.038*sin(lamp.age+i*4.)+.1*sin(t*9.)*glow
		var w:=s*(1.+.09*sin(4.*i))
		lamp.draw_set_transform(p,tilt,Vector2(w if i%2==0 else -w,s))
		lamp.draw_texture_rect(LILY,Rect2(-74,1,148,-46),false,Color("#839f9b69"))
		lamp.draw_texture_rect(LILY,Rect2(-74,-68,148,90),false,Color("#d1e0ed").lerp(Color.WHITE,glow))
		lamp.draw_set_transform(Vector2.ZERO)
		if glow>0.:
			lamp.halo(lamp,p-Vector2(0,16)*s,Vector2(56,48)*s,glow*.8)
			for j in 4:
				var drift:=Vector2(sin(i+j*19.+t*3.)*(8.+t*20.),-20.-(23.+j*9.)*t)
				lamp.halo(lamp,p+drift,Vector2(9.,10.),glow*.85)
		var label:=p+Vector2(0,30)
		lamp.draw_string_outline(lamp.get_parent().SERIF,label+Vector2(-20,6),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,40,17,3,Color("#06272adb"))
		for side in [-1.,1.]:
			lamp.draw_line(label+Vector2(side*11,0),label+Vector2(side*18,0),Color("#e7cd9287"),1.,true)
		lamp.draw_string(lamp.get_parent().SERIF,label+Vector2(-20,6),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,40,17,Ink.HONEY if glow>0. or i==hover else Color("#e0f0da"))
