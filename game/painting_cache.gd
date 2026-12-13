extends RefCounted

# Full-screen illustrations live in the exported PCK, but decoding them all
# before the title also allocates every GPU texture. Cache recent locations
# and close-ups together. The visible room sprite holds its own reference.
# Animated props have a much smaller working set than scenes, but a
# single close-up can use several. Keep these out of the room LRU so
# flipping through poses does not evict a room waiting behind a door.
class TextureLRU:
	var limit:int
	var textures:Dictionary[String,Texture2D]={}
	var order:Array[String]=[]
	func _init(size:int)->void:
		limit=size

	func fetch(path:String)->Texture2D:
		if textures.has(path):
			if order.back()!=path:
				order.erase(path)
				order.append(path)
			return textures[path]
		var texture:=load(path) as Texture2D
		if not texture:
			push_error("Missing illustration: "+path)
			return null
		return keep(path,texture)

	func keep(path:String, texture:Texture2D)->Texture2D:
		if textures.has(path):return textures[path]
		if order.size()>=limit:
			textures.erase(order.pop_front())
		textures[path]=texture
		order.append(path)
		return texture

const FLOATING_LAMP:="res://assets/lamp_float.png"
const LIMIT:=10
static var rooms:=TextureLRU.new(LIMIT)
static var props:=TextureLRU.new(16)
static var plates:Dictionary[String,Texture2D]:
	get:return rooms.textures
static var recent:Array[String]:
	get:return rooms.order
static var pending := ""

# Collect a background request exactly once even if the player enters
# the room just as prefetch finishes.
static func fetch(path:String)->Texture2D:
	if path==pending:finish(true)
	return rooms.fetch(path)

static func prepare(path: String) -> void:
	if not pending.is_empty(): return
	if plates.has(path) or ResourceLoader.has_cached(path): return
	if OS.has_feature("web"):
		fetch(path)
	elif ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
		pending = path

static func finish(wait := false) -> void:
	if pending.is_empty(): return
	if not wait and ResourceLoader.load_threaded_get_status(pending) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
	var painting := ResourceLoader.load_threaded_get(pending) as Texture2D
	if painting: rooms.keep(pending, painting)
	pending = ""
