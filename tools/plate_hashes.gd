extends SceneTree

# Run once with the project and once with each exported pack. Godot resolves
# the import remap, so the comparison includes what the game actually sees.
func _initialize() -> void:
	var paths := ResourceLoader.list_directory("res://assets/")
	paths.sort()
	var count := 0
	for name in paths:
		if not name.ends_with(".webp"):
			continue
		var texture := load("res://assets/" + name) as Texture2D
		var image := texture.get_image() if texture else null
		if not image:
			push_error("Missing texture " + name)
			quit(1)
			return
		var hash := HashingContext.new()
		hash.start(HashingContext.HASH_SHA256)
		hash.update(image.get_data())
		print("PLATE ", name, " ", image.get_size(), " ", image.get_format(), " ", image.get_mipmap_count(), " ", hash.finish().hex_encode())
		count += 1
	quit(0 if count > 0 else 1)
