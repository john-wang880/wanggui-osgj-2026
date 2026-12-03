extends "res://art_base.gd"
static var materials := {}

func set_kind(id: String) -> void:
	var rows := 4 if PEOPLE.has(id) else 1
	if not materials.has(rows):
		var mirror := ShaderMaterial.new()
		mirror.shader = preload("res://wet_figure.gdshader")
		mirror.set_shader_parameter("atlas_rows",float(rows))
		materials[rows] = mirror
	material = materials[rows]

func _draw() -> void:
	var actor = get_parent()
	if actor.facing < 0:
		return
	draw_set_transform(Vector2(1.5,0.4),0,Vector2(0.96,-0.32))
	draw_figure(actor.kind,Vector2.ZERO,actor.facing,actor.frame,actor.size_factor)
