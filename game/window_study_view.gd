extends "res://art_base.gd"

var window
var memory:Dictionary
var layer:="all"

func _draw()->void:
	if window!=null:window.scenery(self,memory,layer)
