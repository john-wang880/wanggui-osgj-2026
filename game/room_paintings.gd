extends RefCounted

# World, notebook and map all crop the same originals. Keep paths here so a
# single door or journal page never has to decode the rest of the town.
const PATHS := {
	"home": "res://assets/rooms.png",
	"street": "res://assets/street.png",
	"alley": "res://assets/alley.png",
	"market": "res://assets/market.png",
	"marsh": "res://assets/marsh.png",
	"mill": "res://assets/mill.png",
	"court": "res://assets/drying_court.webp",
	"loft": "res://assets/dye_loft.png",
	"shed": "res://assets/net_shed.png",
	"quay": "res://assets/inner_quay.png",
	"hinge": "res://assets/hinge_lane.webp"
}
const SHARED := {
	"tea": "home", "west": "street", "east": "street", "bridge": "street",
	"gauge": "market", "hide": "marsh"
}

const Cache := preload("res://painting_cache.gd")
const DOORS := {
	"exit": "street", "home": "home", "tea": "tea",
	"gate": "alley", "gateback": "street", "backdoor": "alley", "bolt": "tea",
	"alley_quay": "quay", "quay_gate": "alley", "landing": "mill",
	"mill_exit": "alley", "wallgate": "alley", "reedgate": "marsh",
	"net_pass": "market", "dye_pass": "street"
}
var delay := .45

static func fetch(hub: String) -> Texture2D:
	var room: String = SHARED.get(hub, hub)
	return Cache.fetch(PATHS[room])

# Only inspect doors a few times a second. Prefer the chosen door over the
# closest one, e.g. on the narrow banks by the tea house.
func next_room(g) -> String:
	if g.room == "home": return "street"
	var nearest := ""
	var distance := 245.0 * 245.0
	for spot in g.hotspots:
		var id: String = spot.id
		var to: String = g.Excursion.EXITS[id][0] if g.Excursion.EXITS.has(id) else DOORS.get(id, "")
		if to.is_empty(): continue
		if id == g.scene_walk.spot_id or id == g.scene_walk.pin_id: return to
		var d: float = g.hero.distance_squared_to(spot.p)
		if d < distance:
			distance = d
			nearest = to
	return nearest

func prepare(room: String,need_lamp:=false) -> void:
	if room.is_empty() or not Cache.pending.is_empty(): return
	var path: String = PATHS[SHARED.get(room, room)]
	# Some rooms have a second large illustration visible as soon as we enter.
	if Cache.plates.has(path):
		match room:
			"street":
				if not need_lamp:return
				path = Cache.FLOATING_LAMP
			"quay": path = "res://assets/newboat.png"
			"court": path = PATHS.market
			_: return
	Cache.prepare(path)

func advance(g, dt: float) -> void:
	Cache.finish()
	# The single-threaded Web export has no worker. Decode only after a
	# pause in walking. Never start a speculative read during a timed run.
	if g.screen != "walk" or g.egret_run.active() or (OS.has_feature("web") and g.moving):
		delay = .45
		return
	delay -= dt
	if delay > 0 or not Cache.pending.is_empty(): return
	delay = .3
	prepare(next_room(g),not g.world.lamp)
