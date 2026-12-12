extends Sprite2D

# The matching dent is evidence enough. The drawing is optional and changes
# the exchange with Ma, never the ability to make the trip.
const RETURN := Rect2(232,469,223,42)
const ITEM := "木托旧灯"

static func found(g) -> bool:
	return g.screen=="talk" and g.last_action=="dent" and g.speaker=="阿澄" and g.source in ["lamp","lamp_detail"] and g.world.identified

static func waiting(g) -> bool:
	if not g.world.identified or not g.fit.carried(g.world) or g.told.has("mother") or g.notes.has("report"):return false
	if g.world.get("met_father",false) or g.world.get("rescued",false) or g.told.get("showed_lamp",false):return false
	return g.mother_walk.location=="" and g.world.get("mother_walk",{}).is_empty()

static func offer(g) -> bool:
	return found(g) and g.lines.size()==1 and g.room=="street" and g.local_spots.has("home") and waiting(g)

static func go(g) -> void:
	g.lines.clear()
	g.scene_walk.stop()
	g.guide_target="home"
	g.guide_note=""
	g.show_minimap=true
	g.chosen_spot=""
	g.use_carried(ITEM)
	g.alert("",0.)
	if g.scene_walk.can_follow(g):g.scene_walk.toggle_pin(g)

static func beside(g)->bool:
	return g.room=="home" and g.active=="lamp" and waiting(g)

func _ready() -> void:
	texture=preload("res://assets/lamp_body.tres")
	centered=false
	offset=Vector2(-177,-15)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	visible=false

func sync(g,who) -> void:
	visible=g.active=="lamp" and not g.world.lit and g.fit.carried(g.world) and g.screen in ["walk","talk","interact"] and not g.punt.aboard(g)
	if not visible:return
	var f:float=who.size_factor
	var dir:int=who.facing
	var stride:=0. if not g.moving else sin(g.walk_time*TAU*2.1)
	var side:float=-1. if dir==1 else 1.
	show_behind_parent=dir==3 and not g.moving
	position=f*Vector2(side*(9.1 if dir in [0,3] else 6.6)+stride*1.8,-20.7+absf(stride)*.8)
	scale=Vector2.ONE*(f*14.0/582.)
	rotation=-stride*.19
