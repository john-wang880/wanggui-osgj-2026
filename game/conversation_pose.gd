extends RefCounted

# Animate the child stepping clear of a neighbour, without changing the
# interaction point, saved foot position or the next action after talking.
var offset:=0.
var goal:=0.
var other:=Vector2.INF
var foot:=Vector2.INF
var room:=""

func choose(g,person:Vector2)->float:
	var dx:float=g.hero.x-person.x
	if absf(dx)>=48.:return 0.
	if g.mother_walk.hand.joined(g) or g.punt.aboard(g) or g.walking_with_father():return 0.
	var preferred:float=-1. if dx<0. else 1.
	for width in [52.,42.]:
		for side in [preferred,-preferred]:
			var shift:float=width*side-dx
			var steps:=ceili(absf(shift)/6.)
			var free:=true
			for i in range(1,steps+1):
				if not g.can_stand(g.hero+Vector2(shift*i/steps,0)):
					free=false
					break
			if free:return shift
	return 0.

func update(g,dt:float)->void:
	if room!=g.room:
		room=g.room
		foot=Vector2.INF
		other=Vector2.INF
		goal=0.
		offset=0.
	if g.screen in ["interact","talk"]:
		var partner:Dictionary=g.local_spots.get(g.source,{})
		var person:Vector2=partner.p if partner.get("person",false) else Vector2.INF
		if g.hero.distance_squared_to(person)>=g.REACH_SQUARED:person=Vector2.INF
		if foot!=g.hero or person!=other:
			foot=g.hero
			other=person
			goal=choose(g,person) if person.is_finite() else 0.
	else:
		goal=0.
		other=Vector2.INF
		if offset!=0. and (g.screen!="walk" or foot.distance_squared_to(g.hero)>48.*48.):offset=0.
	offset=move_toward(offset,goal,dt*300.)

func facing(direction:int)->int:
	if other.is_finite() and absf(foot.x+goal-other.x)>=41. and absf(foot.y-other.y)<70.:
		return 1 if foot.x+goal>other.x else 2
	return direction
