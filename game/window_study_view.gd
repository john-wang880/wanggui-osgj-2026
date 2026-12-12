extends "res://art_base.gd"

var window
var memory:Dictionary
var layer:="all"

func _init()->void:
	texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _draw()->void:
	if window!=null:window.scenery(self,memory,layer)
