extends RefCounted

static var GREENS: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/market_greens_boat.webp")
static var BAMBOO: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/market_bamboo_boat.webp")
static var GREENS_TIED:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/market_greens_tied.webp")
static var BAMBOO_TIED:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/market_bamboo_tied.webp")
static var CLOTH: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/window_wave.webp")
const HOME:=[Vector2(464,471),Vector2(441,558),Vector2(407,665),Vector2(411,811),Vector2(409,912)]
const STREET:=[Vector2(328,432),Vector2(380,496),Vector2(428,527),Vector2(495,551),Vector2(494,598),Vector2(459,651)]
const BERTH:=Vector2(598,663)
const PERIOD:=11.5
const ACTION:=Rect2(737,447,205,35)

var whistle_path := preload("res://whistle_path.gd").new()
var hand:=preload("res://mothers_hand.gd").new()
var location:=""
var foot:=Vector2.ZERO
var previous:=Vector2.ZERO
var leg:=0
var facing:=0
var stride:=0.0
var moving:=false
var mode:="lead"
var age:=1.0
var from:=Vector2.ZERO
var travel:=0.0
var raised:=0.0
var watch_cargo:=-1
var ma_raised:=false

func can_choose(g)->bool:
	return mode=="watch" and on_step(g) and g.local_spots.has("mother") and (g.notes.has("greens_boat") or g.notes.has("bamboo_boat"))

func keep_watch(g,cargo:int)->void:
	if not can_choose(g):return
	watch_cargo=-1 if watch_cargo==cargo else cargo
	if watch_cargo<0:g.greeting.hand_words(g,"好，还是你来。")
	else:g.greeting.hand_words(g,g.greeting.reply.watch_line(g))
	g.persist()

func stop_watch(g)->void:
	if watch_cargo<0:return
	watch_cargo=-1
	if g.greeting.speaker=="mother":g.greeting.clear()
	g.persist()
	g.renderer.queue_redraw()

func eligible(g)->bool:
	return not g.world.get("met_father",false) and not g.world.get("crew",false) and not g.world.get("rescued",false)

func capture_state(g)->void:
	if location!=g.room or location=="":return
	g.world["mother_walk"]={"room":location,"at":foot,"leg":leg,"mode":mode,"facing":facing,"age":age,"from":from,"travel":travel}
	if mode=="watch" and watch_cargo>=0:g.world.mother_walk["cargo"]=watch_cargo
	if mode in ["hand","waiting"]:g.world.mother_walk["side"]=hand.side
	if whistle_path.target.is_finite() and whistle_path.waiting(g): g.world.mother_walk["call"]=whistle_path.target

func enter(g)->void:
	whistle_path.cancel()
	var save:Dictionary=g.world.get("mother_walk",{})
	watch_cargo=-1;ma_raised=false
	location="";moving=false;raised=0;stride=0;hand.home_steps.clear()
	if save.is_empty():return
	var same:bool=save.get("room","")==g.room
	if eligible(g) and save.get("mode","") in ["hand","waiting"] and not same:
		if save.mode=="waiting":return
		if g.room not in g.Map.FAMILY_WALK:
			save["mode"]="waiting";return
	var together:bool=save.get("mode","")=="hand" and g.room in g.Map.FAMILY_WALK
	if not eligible(g) or not (same or together or (save.get("room","")=="home" and g.room=="street")):
		g.world.erase("mother_walk");return
	if g.room not in g.Map.FAMILY_WALK:g.world.erase("mother_walk");return
	location=g.room
	var route:Array=([g.Map.SPAWN[location]] if location in ["tea","market"] else (HOME if location=="home" else STREET))
	foot=save.get("at",route[0]) if same else route[0]
	if not g.Map.on_floor(location,foot,g.world):foot=route[0]
	previous=foot;leg=clampi(int(save.get("leg",1)) if same else 1,0,route.size())
	mode=save.get("mode","lead") if same or together else "lead";facing=int(save.get("facing",0))
	age=fposmod(float(save.get("age",1)),PERIOD*2);from=save.get("from",BERTH);travel=clampf(float(save.get("travel",0)),0,1)
	if same and mode=="watch" and save.get("cargo",-1) in [0,1]:watch_cargo=int(save.cargo)
	if mode in ["hand","waiting"]:hand.restore(g,save,same)
	var sound = save.get("call")
	if same and mode=="waiting" and sound is Vector2 and sound.is_finite() and g.Map.on_floor(g.room,sound,g.world):
		whistle_path.target=sound
	capture_state(g)

func invite(g)->void:
	g.world.erase("shuttle_invited")
	g.world["mother_walk"]={"room":"home","at":HOME[0],"leg":1}
	enter(g);g.greeting.clear();g.refresh_sketch_spots()
	g.say("阿芸","你爹还没回来。走，陪娘到西渡问问打这里过的船。","娘把红手巾搁到我手里，先往门边走。");g.persist()

func menu(g)->void:
	if g.source!="mother":return
	if location=="":
		if g.room=="home" and eligible(g):
			g.options.append(["陪娘去西渡问船","motherwalk:invite"]);g.options.append(["牵娘的手，我来带路","motherwalk:hand"])
		return
	if g.room in ["street","tea","market"]:g.options=[]
	g.options.push_front(["问娘在看什么" if leg>=STREET.size() and location=="street" else "跟娘说句话","motherwalk:ask"])
	if mode in ["lead","hand","waiting"]:g.options.append(["松开手，在这里等我" if mode=="hand" else "牵娘的手，我来带路","motherwalk:hand"])
	if mode not in ["back","homeward"]:g.options.append(["我自己去找，娘先回家吧","motherwalk:back"])

func act(g,id:String)->void:
	match id:
		"invite":invite(g)
		"hand":g.screen="walk";hand.take(g)
		"back":
			whistle_path.cancel()
			g.world.erase("shuttle_invited")
			g.hoop.volley.end(g)
			if location in ["street","tea","market"]:
				if mode in ["hand","waiting"]:
					mode="homeward";hand.home_steps.clear()
				else:mode="back";leg=clampi(leg-1,0,STREET.size()-1)
			else:clear_walk(g)
			g.say("阿芸","好，我回去温着饭。你见着你爹，叫他别急着走。");g.persist()
		"ask":
			var line:="我走慢些。你来开门，我们从门前那条石路下去。"
			if location=="market":
				line="小时候你总追着布上的燕子跑。走，去看看小满的样桌。"
				if mode=="homeward":line="你接着逛。过了这道街口，娘就看得见家门了。"
			if location=="tea":line="你去借茶伯的炉子，泡一碗带盖的来。咱们坐到窗边慢慢喝。"
			if location=="street":
				if mode in ["back","homeward"]:line="娘认得路。你去吧，灶上的饭我还得看着。"
				elif mode=="hand":line="你带路。桥上能望见水，低阶才好问船。"
				elif mode=="waiting":line="我就在这儿。回来时，把手给娘。"
				elif mode=="lead":line="过了沈娘那张木凳，再往下走几级。站低些，船上人才好回话。"
				elif mode=="tied":line="靠上来了。你自己问一声吧。"
				elif g.notes.has("greens_boat"):line="河上不止一条路。那船上载的东西不同，走过的埠头也不同。"
				else:line="看那船上装的是什么？卖菜的阿婆从上游来，等她近些，把手巾扬起来。"
			g.say("阿芸",line)

func clear_walk(g)->void:
	whistle_path.cancel()
	location="";moving=false;g.world.erase("mother_walk");g.greeting.clear();g.refresh_sketch_spots();g.persist()

func kind()->int:return floori(age/PERIOD)%2

func afloat()->bool:
	return location=="street" and mode in ["watch","listens","coming","tied","offer","leaving"]

func boat_position()->Vector2:
	if mode in ["tied","offer"]:return BERTH
	if mode=="coming":return from.bezier_interpolate(Vector2(maxf(from.x,692),from.y-10),BERTH+Vector2(60,0),BERTH,smoothstep(0,1,travel))
	if mode=="leaving":return BERTH.bezier_interpolate(Vector2(608,672),Vector2(656,610),Vector2(681,558),travel)
	var t:=fposmod(age,PERIOD)/PERIOD
	return Vector2(727,906).bezier_interpolate(Vector2(696,816),Vector2(659,669),Vector2(690,555),t)

func step(g,dt:float)->void:
	moving=false
	if location=="" or g.screen!="walk":return
	var span:=minf(dt,.15)
	previous=foot
	if whistle_path.target.is_finite():
		if whistle_path.waiting(g):
			whistle_path.step(g,span)
			return
		whistle_path.cancel()
	if watch_cargo>=0 and not can_choose(g):stop_watch(g)
	if raised>0:
		raised=maxf(0,raised-span);g.renderer.queue_redraw()
	if mode=="waiting" and g.hoop.volley.active(g):g.hoop.volley.step(g,span);return
	if mode=="hand":hand.step(g,span);return
	if mode=="homeward":hand.walk_home(g,span);return
	if mode in ["lead","back"]:
		var route:Array=HOME if location=="home" else STREET
		if mode=="lead" and (leg>=route.size() or foot.distance_to(g.hero)>147):return
		var target:Vector2=route[leg]
		var next:=foot.move_toward(target,span*91)
		if next.distance_to(g.hero)<24 and next.distance_to(g.hero)<foot.distance_to(g.hero):
			if target.distance_to(g.hero)<24:return
			var away:Vector2=g.hero.direction_to(foot)
			var tangent:=away.orthogonal()
			if tangent.dot(foot.direction_to(target))<0:tangent=-tangent
			next=foot+(tangent+away*.22).normalized()*span*91
			if not g.Map.on_floor(location,next,g.world):return
		move_foot(g,next)
		if foot!=target:return
		if mode=="back":
			if leg==0:clear_walk(g);return
			leg-=1
		else:
			leg+=1
			if location=="street" and leg==route.size():
				mode="watch";facing=2;g.alert("娘在低阶上停下来，把手巾往河面扬了扬。",3.4)
		g.persist();return
	advance_boat(g,span)
	if watch_cargo==kind() and within_call(g) and not g.minimap.expanded and not g.greeting.reply.opened:
		g.greeting.clear()
		start_approach(g,true)

# The small signal at the water's edge and the actual C key share the
# same sight line. A longer, hand-guided wave has its own timing.
func within_call(g)->bool:
	if not on_step(g):return false
	if mode=="listens":return true
	if mode!="watch":return false
	var at:=boat_position()
	return at.y>=594 and at.distance_squared_to(g.hero)<=255.*255.

func advance_boat(g,span:float)->void:
	var before:=mode
	var close:=within_call(g)
	if mode=="watch":age=fposmod(age+span,2*PERIOD)
	elif mode=="listens":
		age=fposmod(age+span*.12,2*PERIOD)
		travel=minf(1,travel+span/7.5)
		if travel>=1.:mode="watch";travel=0;g.persist()
	elif mode=="offer":
		travel=minf(1,travel+span/11.0)
		if travel==1:
			mode="leaving";travel=0;g.renderer.queue_redraw();g.persist()
	elif mode in ["coming","leaving"]:
		travel=minf(1,travel+span/(2.6 if mode=="coming" else 3.4))
		if travel==1:
			if mode=="coming":
				mode="tied"
				# On the step Ma greets the pilot. Only call the child back
				# if they walked off while the boat was turning.
				if not on_step(g):g.alert("船靠岸了。回低阶问问船家吧。",2.8)
			else:age=fposmod((kind()+1)*PERIOD,2*PERIOD);mode="watch"
			g.persist()

	if before!=mode or close!=within_call(g):g.renderer.queue_redraw()

func move_foot(g,next:Vector2)->void:
	foot=next
	var delta:=foot-previous
	moving=delta.length_squared()>.0001
	if moving:
		facing=(2 if delta.x>0 else 1) if absf(delta.x)>absf(delta.y) else (0 if delta.y>0 else 3)
		stride+=delta.length()
		g.local_spots.mother.p=foot
		if g.greeting.speaker=="mother":g.renderer.queue_redraw()

func on_step(g)->bool:
	return afloat() and g.hero.distance_to(STREET[-1])<90

# A child with the yoke still uses J to put it down. Let the two
# invitations share a spot, but never show both at the same time.
func can_wait(g)->bool:
	return mode=="offer" and g.screen=="walk" and on_step(g) and not g.minimap.expanded and not g.chestnuts.carrying(g)

func wave_on(g)->void:
	if not can_wait(g):return
	mode="leaving"
	travel=0.
	ma_raised=false
	raised=1.2
	g.play_foley(preload("res://assets/water_dip.wav"))
	g.renderer.queue_redraw()
	g.persist()

func hailed(g)->void:
	if not on_step(g):
		g.alert("再往低阶走几步，娘在岸边等我。",2);return
	if mode=="offer":
		if kind()==1:g.bamboo_inlet.board(g)
		else:g.market_lock.board(g)
		return
	if mode=="tied":
		var vegetable:=kind()==0
		g.fact("greens_boat" if vegetable else "bamboo_boat")
		mode="offer";travel=0;g.source="market_vendor"
		if vegetable:g.say("卖菜阿婆","你问上游？我从旧纸坊水口下来的。水里有一道白纸丝，逆着它就能到晒纸墙。","你爹？我没瞧清谁在墙根。我要回去装下一筐。想去看看？搭我的船，帮我过一道闸。")
		else:g.say("竹行船工","陈家那道青篷边？我送竹子经过茶铺后窗，看见内埠停着这样一条船。","篷底下坐的是谁，我可没看见。要认船牌？我正好要送这捆竹。上来吧，帮我带过茶铺后头的弯。")
		g.persist();return
	if mode=="listens":start_approach(g);return
	if mode!="watch":return
	stop_watch(g)
	ma_raised=false
	raised=1.2
	if not within_call(g):
		g.alert("手巾举起来了。离低阶还有些远，船家没看见。",1.6);return
	start_approach(g)

func start_approach(g,by_ma:=false)->void:
	watch_cargo=-1
	ma_raised=by_ma
	if by_ma:raised=1.2
	from=boat_position();travel=0;mode="coming"
	g.play_foley(preload("res://assets/water_dip.wav"))
	g.alert("娘朝河上一招手，船头转过来了。" if by_ma else "桨在水里一横。船家看见我的手巾了。",2.0)
	g.persist()

func click_boat(g,at:Vector2)->bool:
	if not afloat():return false
	var local:=at-boat_position()
	if mode in ["tied","offer"]:
		if not on_board(local):return false
	elif not Rect2(-34,-56,68,113).has_point(local.rotated(-boat_angle())):return false
	hailed(g)
	return true

func rock()->float:
	return sin(age*2.2+travel*3)*.9

func side_box(tex:Texture2D)->Rect2:
	var size_:=Vector2(122,122.*tex.get_height()/tex.get_width())
	return Rect2(Vector2(-size_.x*.5,12-size_.y),size_)

# Once moored the boat turns broadside. Use the painted hull and pilot,
# with a few pixels of leeway for a fingertip, instead of a rotated bow.
# Outlines in world pixels at 122 wide, relative to the waterline.
# Keep them on the CPU. Even on Web a tap never has to read back art.
static var hull_edge:=PackedVector2Array([
	Vector2(-65,-12),Vector2(-54,-12),Vector2(-50,-21),Vector2(-31,-23),
	Vector2(-8,-17),Vector2(18,-17),Vector2(30,-15),Vector2(20,-35),
	Vector2(42,-35),Vector2(52,-21),Vector2(55,-16),Vector2(64,-16),
	Vector2(65,2),Vector2(56,12),Vector2(23,16),Vector2(-33,15),Vector2(-65,-4)
])
func on_board(local:Vector2)->bool:
	return Geometry2D.is_point_in_polygon(local-Vector2(0,rock()),hull_edge)

func boat_angle()->float:
	if mode=="coming":return lerpf(-.09,-1.41,smoothstep(0,1,travel))
	if mode in ["tied","offer"]:return -1.41
	if mode=="leaving":return lerpf(-1.41,.05,smoothstep(0,.6,travel))
	return -.09

func draw_boat(v)->void:
	if not afloat():return
	var p:=boat_position()
	var angle:=boat_angle()
	var scale_:=(1-smoothstep(0,.22,travel)) if mode=="leaving" else 1.0
	var tex:Texture2D=GREENS if kind()==0 else BAMBOO
	var sz:=Vector2(111.0*tex.get_width()/tex.get_height(),111)
	var alpha:=clampf((p.y-555)/48,0,1)
	var bob:=rock()
	v.draw_set_transform(p+Vector2(0,bob),angle,Vector2.ONE)
	var box:=Rect2(-sz*.5,sz)
	var broadside:=1.0 if mode in ["tied","offer"] else 0.0
	if mode=="coming":broadside=smoothstep(.52,.77,travel)
	if mode=="leaving":broadside=1.0-smoothstep(.12,.32,travel)
	if mode not in ["tied","offer"]:
		for side in [-1,1]:
			var line:=PackedVector2Array([Vector2(11*side,24),Vector2(15*side,41),Vector2((18+scale_*3)*side,54)])
			v.draw_polyline(line,Color(.90,.95,.86,.5*alpha),1.2,true)
	v.draw_texture_rect(tex,Rect2(box.position+Vector2(3,2),sz),false,Color(.16,.26,.21,alpha*.31*(1-broadside)))
	v.draw_texture_rect(tex,box,false,Color(1,1,1,alpha*(1-broadside)))
	if broadside>0:
		var tied:Texture2D=GREENS_TIED if kind()==0 else BAMBOO_TIED
		v.draw_set_transform(p+Vector2(0,bob),0,Vector2.ONE)
		var moored:=side_box(tied)
		v.draw_texture_rect(tied,Rect2(moored.position+Vector2(1,3),moored.size),false,Color(.13,.25,.18,alpha*broadside*.40))
		v.draw_texture_rect(tied,moored,false,Color(1,1,1,alpha*broadside))
	v.draw_set_transform(Vector2.ZERO)

func draw_hand(v,g)->void:
	if raised<=0 or not on_step(g):return
	var p:Vector2=((foot if ma_raised else g.hero)-g.cam)*g.zoom_factor
	var t:=1-raised/1.2
	v.draw_set_transform(p+Vector2(14,-55)*g.zoom_factor,-.32+.65*sin(t*PI*3),Vector2.ONE*g.zoom_factor)
	v.draw_texture_rect(CLOTH,Rect2(0,-35,43,38),false)
	v.draw_set_transform(Vector2.ZERO)

func prompt(v,g)->void:
	hand.prompt(v,g)
	if not on_step(g):return
	draw_hand(v,g)
	if mode=="leaving":return
	var close:=within_call(g)
	var wave:Rect2=g.hailing_scarf.ENTER
	var ink=v.Hud.Ink
	var wait_here:=can_wait(g)
	if wait_here or g.hailing_scarf.available(g):
		var more:="亲手挥红巾" if mode in ["watch","listens"] else "到船边看看"
		if wait_here:more="留在岸上等竹船" if kind()==0 else "留在岸上等菜船"
		ink.wash(v,wave.get_center()+Vector2(22,0),Vector2(158,37),.96)
		ink.action(v,wave,"J",more,false,ink.GREEN)
	if mode not in ["tied","watch","offer","listens"]:return
	var key:="T" if mode=="offer" else "C"
	var label:="扬手巾 · 船还远"
	if close:label="招菜船靠岸" if kind()==0 else "招竹船靠岸"
	if mode=="tied":label="问卖菜阿婆" if kind()==0 else "问竹行船工"
	if mode=="offer":label="搭竹船去内埠" if kind()==1 else "搭菜船去纸坊"
	ink.wash(v,ACTION.get_center()+Vector2(19,0),Vector2(165,39))
	ink.action(v,ACTION,key,label,close,ink.HONEY if close or mode!="watch" else Color("#ccdad1"))
	if close:
		v.draw_texture_rect(CLOTH,Rect2(ACTION.end-Vector2(55,40),Vector2(42,37)),false)
		v.Hud.underline(v,ACTION.position+Vector2(38,30),84.)
