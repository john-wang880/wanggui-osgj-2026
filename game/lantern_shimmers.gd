extends MeshInstance2D

const ATLAS = preload("res://assets/lantern_shimmers.png")
const INK = preload("res://lantern_shimmers.gdshader")
const LAYOUT = preload("res://lantern_shimmer_layout.gd")
static var meshes: Dictionary = {}
static var ink_material: ShaderMaterial
var room := ""

func _ready() -> void:
	if ink_material == null:
		ink_material = ShaderMaterial.new()
		ink_material.shader = INK
	material = ink_material
	texture = ATLAS
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func switch_to(id: String) -> void:
	if id == room:
		return
	room = id
	visible = LAYOUT.PATCHES.has(id)
	if not visible:
		mesh = null
		return
	if not meshes.has(id):
		meshes[id] = build_page(LAYOUT.PATCHES[id])
	mesh = meshes[id]

static func build_page(patches: Array) -> ArrayMesh:
	var positions := PackedVector2Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var atlas_size := ATLAS.get_size()
	for patch: Array in patches:
		var foot := Vector2(patch[0],patch[1])
		var size_ := Vector2(patch[2],patch[3])
		var source := Vector2(patch[4],patch[5])
		var motion := Color(float(patch[6]),float(patch[7]),float(patch[8])/251.0,1.0)
		var first := positions.size()
		for edge in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			positions.append(foot + edge * size_)
			uvs.append((source + edge * size_) / atlas_size)
			colors.append(motion)
		indices.append_array(PackedInt32Array([first,first+1,first+2,first,first+2,first+3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var ink := ArrayMesh.new()
	ink.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return ink
