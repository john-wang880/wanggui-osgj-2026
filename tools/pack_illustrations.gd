extends SceneTree

# The first level of a GST2 v1 WebP texture is a size and a RIFF stream.
# All other levels, flags and offsets stay exactly as imported by Godot.
const LEVEL_SIZE := 52
const LEVEL := LEVEL_SIZE + 4
var saved := 0
var matched := 0
var checked := 0
var failed := false

func unpack(path:String) -> Image:
	var texture := CompressedTexture2D.new()
	if texture.load(path)!=OK:return null
	return texture.get_image()

func same(a:Image,b:Image) -> bool:
	if not a or not b:return false
	if a.get_size()!=b.get_size() or a.get_format()!=b.get_format():return false
	return a.get_mipmap_count()==b.get_mipmap_count() and a.get_data()==b.get_data()

func wrap_level(header:PackedByteArray, original:PackedByteArray) -> PackedByteArray:
	if header.size()<LEVEL+12 or header.slice(0,4).get_string_from_ascii()!="GST2":return []
	if header.decode_u32(4)!=1 or header.decode_u32(36)!=2:return []
	if header.slice(LEVEL+8,LEVEL+12).get_string_from_ascii()!="WEBP":return []
	var old_size:=header.decode_u32(LEVEL_SIZE)
	if old_size<12 or LEVEL+old_size>header.size() or old_size<=original.size():return []
	if original.size()<12 or original.slice(8,12).get_string_from_ascii()!="WEBP":return []
	var data:=header.slice(0,LEVEL)
	data.encode_u32(LEVEL_SIZE,original.size())
	data.append_array(original)
	data.append_array(header.slice(LEVEL+old_size))
	return data

func process_one(source:String, apply:bool) -> void:
	var metadata:=ConfigFile.new()
	if metadata.load(source+".import")!=OK:return
	if metadata.get_value("params","compress/mode",-1)!=0:return
	var path:String=metadata.get_value("remap","path","")
	if not path.begins_with("res://.godot/imported/") or not path.ends_with(".ctex"):return
	if path.get_base_dir()!="res://.godot/imported":return
	var old:=FileAccess.get_file_as_bytes(path)
	var blob:=wrap_level(old,FileAccess.get_file_as_bytes(source))
	if blob.is_empty():return
	checked+=1
	var tmp:=ProjectSettings.globalize_path(path)+".%d.tmp"%OS.get_process_id()
	var file:=FileAccess.open(tmp,FileAccess.WRITE)
	if file==null:
		failed=true
		return
	var ok:=file.store_buffer(blob)
	file.close()
	if not ok:
		failed=true
	elif same(unpack(path),unpack(tmp)):
		if apply and DirAccess.rename_absolute(tmp,ProjectSettings.globalize_path(path))!=OK:
			failed=true
		else:
			saved+=old.size()-blob.size()
			matched+=1
	if FileAccess.file_exists(tmp) and DirAccess.remove_absolute(tmp)!=OK:failed=true

func _initialize()->void:
	var apply:=OS.get_cmdline_user_args().has("--apply")
	for name in DirAccess.get_files_at("res://assets"):
		if name.ends_with(".webp"):process_one("res://assets/"+name,apply)
	print("PLATES verified=",matched," candidates=",checked," bytes_saved=",saved," applied=",apply)
	quit(1 if failed else 0)
