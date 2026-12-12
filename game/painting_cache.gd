extends RefCounted

# Full-screen illustrations live in the exported PCK, but decoding them all
# before the title also allocates every GPU texture. Cache recent locations
# and close-ups together. The visible room sprite holds its own reference.
const LIMIT := 10
static var plates: Dictionary[String, Texture2D] = {}
static var recent: Array[String] = []
static var pending := ""

# Claim the existing request if a door, a map or a notebook needs the same
# painting before the worker finishes. Each request must be collected once.
static func fetch(path: String) -> Texture2D:
	if path == pending: finish(true)
	if plates.has(path):
		if recent.back() != path:
			recent.erase(path)
			recent.append(path)
		return plates[path]
	var painting := load(path) as Texture2D
	if painting == null:
		push_error("Missing illustration: " + path)
		return null
	return keep(path, painting)

static func keep(path: String, painting: Texture2D) -> Texture2D:
	if plates.has(path): return plates[path]
	if recent.size() >= LIMIT:
		plates.erase(recent.pop_front())
	plates[path] = painting
	recent.append(path)
	return painting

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
	if painting: keep(pending, painting)
	pending = ""
