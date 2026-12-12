extends RefCounted

# Full-screen illustrations live in the exported PCK, but decoding them all
# before the title also allocates every GPU texture. Keep only recent close-ups
# here. Persistent scene layers, shared sprites and shaders own their textures.
const LIMIT := 10
static var plates: Dictionary[String, Texture2D] = {}
static var recent: Array[String] = []

static func fetch(path: String) -> Texture2D:
	if plates.has(path):
		if recent.back() != path:
			recent.erase(path)
			recent.append(path)
		return plates[path]
	var painting := load(path) as Texture2D
	if painting == null:
		push_error("Missing illustration: " + path)
		return null
	if recent.size() >= LIMIT:
		plates.erase(recent.pop_front())
	plates[path] = painting
	recent.append(path)
	return painting
