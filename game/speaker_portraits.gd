extends RefCounted

const FAMILY := "res://assets/speaker_faces.png"
const GUESTS := "res://assets/speaker_guests.png"
const FAMILY_IDS := ["acheng", "father", "mother", "boatwoman", "teaman", "adu"]
const GUEST_IDS := ["chengsu", "douzi", "xiaoman"]
static var inks: Dictionary = {}

static func index_for(id: String) -> int:
	return FAMILY_IDS.find("teaman" if id == "board_helper" else id)

static func has_face(id: String) -> bool:
	return index_for(id) >= 0 or id in GUEST_IDS

static func paint(view: CanvasItem, id: String, box: Rect2, round_frame := false) -> void:
	var index := index_for(id)
	var sheet := FAMILY
	var rows := 2
	if index < 0:
		index = GUEST_IDS.find(id)
		if index < 0:
			return
		sheet = GUESTS
		rows = 1
	if not inks.has(sheet):
		var ink := CanvasTexture.new()
		ink.diffuse_texture = load(sheet)
		ink.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		inks[sheet] = ink
	var atlas: CanvasTexture = inks[sheet]
	var size := atlas.get_size() / Vector2(3, rows)
	var cell := Rect2(Vector2(index % 3, floori(index / 3.0)) * size, size)
	if not round_frame:
		view.draw_texture_rect_region(atlas, box, cell.grow(-2), Color.WHITE, false, true)
		return
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 48:
		var offset := Vector2.from_angle(i * TAU / 48) * .5
		vertices.append(box.get_center() + offset * box.size)
		uvs.append((cell.get_center() + offset * cell.grow(-2).size) / atlas.get_size())
	view.draw_colored_polygon(vertices, Color.WHITE, uvs, atlas)
