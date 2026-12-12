extends RefCounted

# Sounds are collected in the order the player notices them. Revisiting a
# recording must never count as touching the stone during a live impact.
const RING := 0
const WATER := 1
const WOOD := 2
const KEY := "rail_sounds"
const PLAY := Rect2(168,9,127,46)
const HOLD := .78
const WORD := ["铮","淙淙","笃、笃"]
const NAME := ["西阶铜环","墙脚流水","东头木响"]
const LENGTH := [1.2,2.18,1.55]
const Art := preload("res://rail_song_ink.gd")
var order:Array[int]=[]
var nearby := -1
var rested := 0.
var anchor := 0.
var pickup := -1
var glow := 0.
var index := -1
var start := 0.
var camera := 0.
var clock := 0.
var hover := false

func enter(g) -> void:
	order.clear()
	var saved = g.world.get(KEY,[])
	if saved is Array:
		for id in saved:
			if id is int and id>=0 and id<=WOOD and not order.has(id):
				if id!=WOOD or g.notes.has("rail_pair"):order.append(id)
	index=-1
	pickup=-1
	glow=0.
	hover=false
	lift()

func lift() -> void:
	nearby=-1
	rested=0.

func spot(rail,id:int) -> Vector2:
	match id:
		RING:return rail.WEST
		WATER:return rail.DRAIN
		_:return rail.POST

func found(g,id:int) -> void:
	if order.has(id):return
	order.append(id)
	g.world[KEY]=order.duplicate()
	pickup=id
	glow=1.65
	if order.size()==3:g.fact("rail_song")
	g.persist()

func listen(g,rail,dt:float) -> void:
	glow=maxf(0.,glow-dt)
	if not rail.held:return
	var id := -1
	if absf(rail.ear-rail.WEST.x)<105.:id=RING
	elif absf(rail.ear-rail.DRAIN.x)<110.:id=WATER
	if nearby!=id or absf(rail.ear-anchor)>24.:
		nearby=id
		anchor=rail.ear
		rested=0.
	if id<0 or rested>=HOLD:return
	rested+=dt
	if rested<HOLD:return
	rail.ring_time=0.
	g.play_foley(g.landing.METAL if id==RING else rail.TRICKLE)
	found(g,id)

func play(g,rail) -> void:
	if order.is_empty():return
	if index>=0:
		stop(g,rail)
		return
	rail.release()
	rail.words=""
	start=rail.offset()
	camera=start
	index=0
	clock=0.
	glow=0.
	rail.beat=0.
	g.knocking.stop()
	g.sound.stop()

func stop(g,rail) -> void:
	if index<0:return
	index=-1
	g.sound.stop()
	g.knocking.stop()
	rail.beat=0.
	rail.ring_time=.5
	rail.wait=.45
	rail.first=true

func replay(g,rail,dt:float) -> void:
	var id:=order[index]
	var prior:=clock
	clock+=dt
	var goal:=clampf(spot(rail,id).x-480.,0.,rail.WIDE-960.)
	camera=lerpf(start,goal,smoothstep(0.,.42,clock))
	rail.beat=maxf(0.,rail.beat-dt*3.5)
	rail.ring_time+=dt
	if prior<.42 and clock>=.42:
		if id==WOOD:
			rail.beat=1.
			g.knocking.sound(0.,-7.)
		else:
			rail.ring_time=0.
			g.play_foley(g.landing.METAL if id==RING else rail.TRICKLE)
	if id==WOOD and prior<.82 and clock>=.82:
		rail.beat=1.
		g.knocking.sound(0.,-7.)
	if clock<LENGTH[id]:return
	if index+1>=order.size():
		# Ease back to the player's hand, without moving it during playback.
		var home:=clampf(rail.ear-480.,0.,rail.WIDE-960.)
		var t:float=clock-LENGTH[id]
		camera=lerpf(goal,home,smoothstep(0.,.42,t))
		if is_equal_approx(goal,home) or t>=.42 or is_equal_approx(t,.42):stop(g,rail)
		return
	index+=1
	start=camera
	clock=0.
