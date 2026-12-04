extends AudioStreamPlayer

const POST:=Vector2(941,574)
const EARSHOT:=475.0
var panner:=AudioEffectPanner.new()
var listening:=false
var first_strike:=false
var pulse:=0.0

func _ready()->void:
	var index:=AudioServer.bus_count
	AudioServer.add_bus(index)
	var name_:=StringName("BridgeWood"+str(get_instance_id()))
	AudioServer.set_bus_name(index,name_)
	AudioServer.add_bus_effect(index,panner)
	bus=name_
	stream=preload("res://assets/knock.wav")

func _exit_tree()->void:
	var index:=AudioServer.get_bus_index(bus)
	if index>0:AudioServer.remove_bus(index)

func can_hear(at:Vector2)->bool:
	return at.distance_squared_to(POST)<EARSHOT*EARSHOT

func end_listening()->void:
	listening=false;first_strike=false;pulse=0

func toggle(g)->void:
	if listening:end_listening()
	else:
		listening=true;first_strike=false;pulse=0
		g.alert("边走边听。",1.4)
	g.renderer.queue_redraw()

func sound(pan:float,level:float)->void:
	panner.pan=pan;volume_db=level;play()

func strike(g,first:bool)->void:
	var distance:float=g.hero.distance_to(POST)
	if distance>=EARSHOT:return
	sound(clampf((POST.x-g.hero.x)/220.0,-.88,.88),lerpf(-8,-33,distance/EARSHOT))
	if not listening or g.screen!="walk":return
	pulse=.32
	if first:first_strike=true
	elif first_strike and not g.notes.has("two_knocks"):
		g.fact("two_knocks");g.persist();first_strike=false
	g.renderer.queue_redraw()

func direction(at:Vector2)->String:
	var d:=POST-at
	if d.length_squared()<60*60:return "就在手边"
	if absf(d.x)<45:return "北边" if d.y<0 else "南边"
	return "左边" if d.x<0 else "右边"
