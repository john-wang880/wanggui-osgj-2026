extends RefCounted

static var BOARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/lamp_bench.webp")
static var FABRIC:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/swallow_cloth.png")
const Art := preload("res://bench_light.gd")
const POP := preload("res://assets/charcoal_pop.wav")
const RUSTLE := preload("res://assets/paper_rustle.wav")
const TICKET := Vector2(172,238)
const READ := Rect2(557,469,187,50)
const GLASS := Rect2(364,182,185,175)
const CLOSE:=Rect2(822,18,115,35)
const CLOTH:=Vector2(224,327)
const DROPS:=[Vector2(373,86),Vector2(456,21),Vector2(537,91)]
const EMBER:=Vector2(794,346)
const WICK:=Vector2(468,298)
const ALL_DRY:=7
const TAKE:=Rect2(756,473,171,43)
const NAMES:=["台角的干布","提梁左侧","提梁顶上","提梁右侧","纸包里的火种","灯芯"]

var hemp:=preload("res://bench_hemp.gd").new()
var picked := ""
var start := Vector2.ZERO
var glow := 0.
var held:=""
var at:=Vector2.ZERO
var focus:=-1
var message:=""
var wiping := false
var stroke := 0.
var grip := 0.
var glint := 0.
var polished := Vector2.ZERO
var dragged := false
const INTERVAL := .43

const PLACE := "借用台"

static func available(g)->bool:
	return g.room=="street" and g.local_spots.has("rack") and g.fit.carried(g.world) and not g.world.lit

const BRIDGE := "柳桥"

static func can_listen(g)->bool:
	return g.room=="street" and g.world.lit and g.fit.carried(g.world) and g.local_spots.has("bridge") \
		and not g.world.get("met_father",false) and not g.world.get("rescued",false) and not g.notes.has("report") \
		and not g.notes.has("rail_pair") and not g.notes.has("plank") and not g.walking_with_father()

func show(g)->void:
	g.world.wick=true
	if g.world.lit:
		var lamp:="这火苗站得真稳。替你爹把灯提好了。"
		if can_listen(g):
			g.say("沈娘",lamp+"听，水上传过来两声。","柳桥的石栏传声。你贴上去听听，哪一段最响？")
		else:g.say("沈娘",lamp)
		return
	var washed:=dry(g)
	var touch:="你看，把手可湿透了。"
	if washed==ALL_DRY:touch="把手擦干了，就缺一星火了。"
	elif washed>0:touch="提梁上还沾着水珠。"
	g.say("沈娘","罩子挡住了水，灯芯还干着。"+touch,
		"借用台的纸包里还有火种。" if washed==ALL_DRY else "借用台上有干布，纸包里有火种。")

static func next_place(g)->String:
	if g.screen!="talk" or g.speaker!="沈娘" or g.source!="boatwoman" or g.last_action!="showlamp" or g.lines.is_empty():return ""
	if g.lines[0].begins_with(PLACE) and available(g):return PLACE
	if g.lines[0].begins_with(BRIDGE) and can_listen(g):return BRIDGE
	return ""

static func invited(g)->bool:
	return next_place(g)!=""

static func follow(g)->void:
	var action:="rail" if next_place(g)==BRIDGE else "dry"
	g.lines.clear();g.after=""
	g.use_carried(g.Story.ITEMS.lamp)
	g.alert("",0.)
	g.greeting.reply.choose(g,action)

func open(g)->void:
	if not g.fit.carried(g.world):return
	cancel()
	glow = 1. if g.world.lit else 0.
	g.screen="lamp_bench"

func cancel() -> void:
	hemp.release()
	wiping = false
	dragged = false
	glint = 0.
	message = ""
	picked = ""
	held = ""
	focus = -1

func has_ticket(g) -> bool:
	return g.world.lit and g.ticket_light.source_at(g) == "lamp"

func read(g) -> void:
	if not has_ticket(g): return
	cancel()
	g.play_foley(RUSTLE)
	g.ticket_light.open(g)

func busy(g)->bool:
	return hemp.key_down or wiping or glint>0. or (g.world.lit and glow<1.)

# Each pass is a quarter of the brass arch. Use the same contact points
# and saved mask as a player who applies the cloth one drop at a time.
func along(t:float)->Vector2:
	var a:=clampf(t,0.,2.)
	var i:=mini(1,floori(a))
	if i==0:return DROPS[0].bezier_interpolate(Vector2(381,47),Vector2(415,21),DROPS[1],a)
	return DROPS[1].bezier_interpolate(Vector2(498,21),Vector2(531,50),DROPS[2],a-1.)

func tick(g,dt:float)->void:
	glint=maxf(0.,glint-dt*2.65)
	if g.world.lit:glow=minf(1.,glow+dt*1.25)
	if hemp.key_down:hemp.tick(g,dt)
	if not wiping:return
	if grip>0.:
		grip-=dt
		if grip>0.:return
		dt=-grip
	stroke+=dt/INTERVAL
	while stroke>=focus-1:
		at=position_of(focus)
		rub(g,at,at)
		focus=next_drop(dry(g))
		if focus==4:
			wiping=false
			held=""
			return
	at=along(stroke)

func dry(g)->int:
	return clampi(int(g.world.get("lamp_handle_dry",0)),0,ALL_DRY)

func position_of(id:int)->Vector2:
	if id==0:return CLOTH
	if id==4:return EMBER
	if id==5:return WICK
	return DROPS[id-1]

func which(p:Vector2)->int:
	if Rect2(CLOTH-Vector2(75,36),Vector2(150,72)).has_point(p):return 0
	for i in range(1,6):
		if p.distance_to(position_of(i)) < (35 if i==4 else 23):return i
	return -1

func next_drop(mask:int)->int:
	for i in 3:
		if (mask & (1<<i))==0:return i+1
	return 4

func rub(g,previous:Vector2,current:Vector2)->void:
	var before:=dry(g)
	var mask:=before
	for i in 3:
		var nearest:=current if previous.is_equal_approx(current) else Geometry2D.get_closest_point_to_segment(DROPS[i],previous,current)
		if nearest.distance_to(DROPS[i])<=20:mask|=1<<i
	if mask==before:return
	glint=1.
	polished=DROPS[0] if (mask^before)&1 else (DROPS[1] if (mask^before)&2 else DROPS[2])
	g.world["lamp_handle_dry"]=mask
	if mask == ALL_DRY: picked = ""
	message="提梁干了。右边纸包里的火种还红着。" if mask==ALL_DRY else "布上洇开一小块深色，提梁这头干了。"
	g.persist()

func lift_ember(g)->bool:
	if dry(g)!=ALL_DRY:
		message="手往上一搭，提梁还是滑的。先用布把水擦了。"
		return false
	held="ember"
	at=EMBER
	message="火头在纸捻尖上。灯门开着。"
	return true

func light(g)->void:
	if held!="ember" or dry(g)!=ALL_DRY:return
	held=""
	focus=-1
	g.world.erase("lamp_handle_dry")
	g.world.wick=true
	g.world.lit=true
	g.active="lamp"
	picked = ""
	glow = 0.
	g.play_foley(POP)
	message="灯芯亮了。提起来，光也跟着走。"
	g.persist()

func leave(g)->void:
	cancel()
	if g.world.lit:g.screen="walk"
	else:g.choices("rack")

func ticket_at(point: Vector2) -> bool:
	return Rect2(-69,-51,138,102).has_point((point-TICKET).rotated(.16))

func pointer(g, event: InputEventMouse, point: Vector2) -> bool:
	if hemp.pointer(g,event,point):return true
	if event is InputEventMouseMotion:
		if held == "":
			var hit := -1 if g.world.lit else which(point)
			if focus == hit: return false
			focus = hit
		else:
			if not dragged:return false
			if held == "cloth": rub(g, at, point)
			at = point
		return true
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT: return false
	if not event.pressed and not dragged:return false
	# A click with a keyboard-held tool applies it at that one point.
	# Never sweep the line from the previous keyboard target to the pointer.
	if event.pressed and not dragged and held!="":
		picked=held
		held=""
	wiping=false
	dragged=event.pressed
	if event.pressed:
		if CLOSE.has_point(point) or (g.world.lit and TAKE.has_point(point)):
			leave(g)
			return true
		start = point
		if g.world.lit:
			if not has_ticket(g): return false
			if READ.has_point(point): read(g)
			elif ticket_at(point):
				held = "ticket"
				at = point
			else: return false
			return true
		focus = which(point)
		# A second tap applies a tool. Hovering between taps never rubs
		# the handle or carries a spark across the table.
		if picked == "cloth" and focus in [1,2,3]:
			rub(g,point,position_of(focus))
			return true
		if picked == "ember" and focus == 5:
			held = "ember"
			light(g)
			return true
		picked = ""
		match focus:
			0:
				held = "cloth"
				at = point
				message = ""
			4: lift_ember(g)
			5: message = "灯芯藏在罩里，捻头还是干的。"
			1,2,3: message = "手指沾了水。台角搭着块干布。"
			_: message = ""
	elif held == "cloth":
		rub(g, at, point)
		held = ""
		if start.distance_to(point) < 9 and dry(g) != ALL_DRY:
			picked = "cloth"
			message = "干布拿好了。挨个擦掉提梁上的水珠。"
	elif held == "ember":
		if which(point) == 5: light(g)
		else:
			held = ""
			if start.distance_to(point) < 9:
				picked = "ember"
				message = "纸捻着了。点一下罩里的棉芯。"
			else: message = "纸捻搁回了碟边，火头还在。"
	elif held == "ticket":
		held = ""
		if GLASS.has_point(point) or start.distance_to(point) < 9: read(g)
		else: message = "挪到灯前，借着光，能看清纸里的纹路。"
	else: return false
	return true

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if g.world.lit:
		if k==KEY_R and hemp.available(g) and held=="" and not hemp.grabbed:hemp.key_down=true
		elif k == KEY_L: read(g)
		elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:leave(g)
		return
	if k not in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:return
	wiping=false
	dragged=false
	if picked != "":
		held = picked
		picked = ""
		focus = 5 if held == "ember" else next_drop(dry(g))
		at = position_of(focus)
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		var step:=-1 if k in [KEY_LEFT,KEY_A] else 1
		focus=posmod(focus+step,6) if focus>=0 else (5 if step<0 else 0)
		if held!="":at=position_of(focus)
		return
	if focus<0:focus=0 if dry(g)!=ALL_DRY else 4
	match focus:
		0:
			focus=next_drop(dry(g))
			if focus==4:
				held=""
				return
			held="cloth"
			at=position_of(focus)
			stroke=focus-1
			grip=.24
			wiping=k==KEY_E
		1,2,3:
			if held!="cloth":message="水是擦得掉的。先取台角那块干布。";return
			at=position_of(focus)
			rub(g,at,at)
			stroke=focus-1
			grip=0.
			focus=next_drop(dry(g))
			if focus==4:held=""
			else:
				wiping=k==KEY_E and focus>stroke+1
				if not wiping:at=position_of(focus)
		4:
			if lift_ember(g):focus=5;at=WICK
		5:
			if held=="ember":light(g)
			else:message="灯芯还是干的。"

func rag(view,center:Vector2)->void:
	var corners:=PackedVector2Array([center+Vector2(-70,-14),center+Vector2(22,-32),center+Vector2(73,-6),center+Vector2(46,23),center+Vector2(-43,34)])
	var shadow:=corners.duplicate()
	for i in shadow.size():shadow[i]+=Vector2(2,4)
	view.draw_colored_polygon(shadow,Color("#20251c80"))
	var uv:=PackedVector2Array([Vector2(.03,.38),Vector2(.52,.27),Vector2(.83,.45),Vector2(.73,.83),Vector2(.11,.91)])
	view.draw_polygon(corners,PackedColorArray([Color("#c7bd9d")]),uv,FABRIC)
	var flap:=PackedVector2Array([corners[0],corners[1],center+Vector2(2,10),corners[4]])
	view.draw_polygon(flap,PackedColorArray([Color("#989e92")]),PackedVector2Array([uv[0],uv[1],Vector2(.35,.68),uv[4]]),FABRIC)
	view.draw_polyline(PackedVector2Array([corners[1],center+Vector2(2,10),corners[4]]),Color("#d1c7a066"),1.4,true)

func draw(view,g)->void:
	Art.draw(view,g,self)
