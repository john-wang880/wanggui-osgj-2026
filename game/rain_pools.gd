extends MeshInstance2D

# Each ellipse uses world coordinates. Stone patches catch passing figures;
# water patches only catch a drop from foliage or the eaves.
const STONE := {
	"street":[[325,467,118,21],[508,605,33,45],[750,525,136,11],[1227,472,116,22]],
	"market":[[291,583,78,19],[502,698,52,15],[1055,650,81,19],[1317,569,90,17]],
	"alley":[[438,576,112,20],[813,577,83,16],[1090,588,69,20]],
	"mill":[[350,513,112,26],[661,440,99,13],[919,485,92,20]],
	"court":[[297,408,81,18],[753,695,111,12],[1252,472,61,17]],
	"hinge":[[304,458,104,16],[1162,469,97,16]],
	"quay":[[503,347,121,13],[1009,347,66,11]],
	"marsh":[[284,189,55,12],[1355,605,38,11],[770,810,83,12]],
	"shed":[[595,328,76,16],[1010,326,64,12]]
}
const WATER := {
	"street":[[715,700,25,6],[803,771,37,11],[790,300,25,6]],
	"market":[[721,711,32,8],[852,763,23,6]],
	"alley":[[519,879,29,7]], "mill":[[303,852,33,9],[1163,908,26,8]],
	"marsh":[[457,466,40,10],[958,648,31,9]],
	"hinge":[[781,389,24,7],[748,790,26,8]], "quay":[[403,868,36,9]],
	"shed":[[565,953,31,9]], "court":[[909,544,26,6]]
}
static var pages := {}
static var rain_material: ShaderMaterial

func _ready() -> void:
	if rain_material == null:
		rain_material = ShaderMaterial.new()
		rain_material.shader = preload("res://rain_surface.gdshader")
	material = rain_material

func switch_to(room: String) -> void:
	visible = STONE.has(room)
	if not visible:
		mesh = null
		return
	if not pages.has(room):
		pages[room] = make_mesh(room)
	mesh = pages[room]

static func dampness(room: String, feet: Vector2) -> float:
	var strongest := 0.0
	for spot: Array in STONE.get(room, []):
		var offset := (feet - Vector2(spot[0],spot[1])) / Vector2(spot[2],spot[3])
		strongest = maxf(strongest, 1.0-smoothstep(0.20,1.0,offset.length_squared()))
	return strongest

static func make_mesh(room: String) -> ArrayMesh:
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for kind in 2:
		var patches: Array = STONE[room] if kind == 0 else WATER.get(room,[])
		for i in patches.size():
			var item: Array = patches[i]
			var at := Vector2(item[0],item[1])
			var radius := Vector2(item[2],item[3])
			var start := vertices.size()
			for corner: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				vertices.append(at + (corner*2.0-Vector2.ONE)*radius)
				uvs.append(corner)
				colors.append(Color(float(kind),fposmod(at.x*.017 + at.y*.011,1.0),0,1))
			indices.append_array(PackedInt32Array([start,start+1,start+2,start,start+2,start+3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	var page := ArrayMesh.new()
	page.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return page
