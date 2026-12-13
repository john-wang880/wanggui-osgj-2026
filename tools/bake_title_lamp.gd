extends SceneTree

# Run from the repository root after importing the project:
# godot --headless --path game --script ../tools/bake_title_lamp.gd
# Reuse the second mip already filtered by Godot for the small title drawing.
func _initialize()->void:
	var source:=load("res://assets/lamp_float.png") as Texture2D
	var bitmap:=source.get_image()
	if bitmap.get_mipmap_count()<3 or bitmap.is_compressed():
		push_error("Import the lamp with lossless mipmaps first.")
		quit(1)
		return
	var level:=2
	var data:=bitmap.get_data().slice(bitmap.get_mipmap_offset(level),bitmap.get_mipmap_offset(level+1))
	var small:=Image.create_from_data(bitmap.get_width()>>level,bitmap.get_height()>>level,false,bitmap.get_format(),data)
	var error:=small.save_webp("res://assets/lamp_title.webp",false)
	if error!=OK:push_error(error_string(error))
	print("Title lamp ",small.get_size())
	quit(0 if error==OK else 1)
