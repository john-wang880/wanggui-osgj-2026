extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const HEARTH:=Color("#39251c")
const RIVER:=Color("#122b2c")

# The solid ink starts inside the picture. No part of the street behind
# this page should be needed, even at a fractional display scale.
static func frame(v,title:String,button:Rect2,edge:int,warm:=false,back:="起身")->void:
	Quay.heading(v,title,button,back,Vector2.INF)
	var tone:=HEARTH if warm else RIVER
	Mist.mist(v,Rect2(0,edge-64,960,64),Color(tone,0.),tone)
	Mist.mist(v,Rect2(0,edge,960,540-edge),tone,tone.darkened(.46))

static func line(v,y:int,text:String,space:=675.)->void:
	Ink.drop(v,Vector2(26,y-7),Quay.GOLD,5.)
	var size_:=19
	while size_>14 and v.SERIF.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x>space:size_-=1
	v.label_text(Vector2(40,y),text,size_,Quay.PAPER,true)

static func action(v,at:Rect2,key:String,text:String)->void:
	Ink.action(v,at,key,text,false,Quay.GOLD)
