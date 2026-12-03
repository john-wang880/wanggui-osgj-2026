extends "res://tests/local_map_route.gd"

func reopen()->void:
	g.persist();g.writer.poll(true)
	g.hush()
	await create_timer(.30).timeout
	cleanup()
	spawn();tap(KEY_ENTER)

func audit_trail(path:PackedVector2Array,destination:Vector2)->void:
	check(path.size()>=2,"a route was drawn")
	if path.size()<2:return
	check(path[0].distance_to(g.hero)<0.01 and path[-1].distance_to(destination)<0.01,"exact character and pencil endpoints")
	for i in range(1,path.size()):
		var a:=path[i-1]
		var b:=path[i]
		var steps:=maxi(1,ceili(a.distance_to(b)/0.5))
		for n in range(steps+1):
			if not g.can_stand(a.lerp(b,float(n)/steps)):
				check(false,"displayed segment leaves physically walkable ground")
				return
		for spot in g.hotspots:
			if spot.person and not (spot.id=="father" and g.walking_with_father()):
				check(Geometry2D.get_closest_point_to_segment(spot.p,a,b).distance_to(spot.p)>=20.999,"route clears resident "+spot.id)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("bent")
	use("exit")
	g.enter("street",Vector2(317,465),0)
	tap(KEY_M)
	expand_map()
	var nav=g.minimap.walking_route
	var goal:=Vector2(1125,516)
	nav.configure(g)
	check(not nav.built and not nav.clear_line(g,g.hero,goal),"cold street and blocked straight chord")
	click_world(goal)
	var accepted:PackedVector2Array=nav.points.duplicate()
	check(not nav.built and not g.minimap.picker.pending and accepted.size() in [3,4],"one or two bends accepted in the click")
	audit_trail(accepted,goal)
	g.minimap.sync(.016)
	check(nav.points==accepted,"the map presents the exact links the picker proved")
	for i in accepted.size():
		check(g.minimap.trail.points[i].distance_to(g.minimap.map_point(accepted[i]))<0.001,"projected map ink follows the accepted link")
	fold_map()
	check(not g.show_minimap and not g.minimap.trail.visible,"fold back to hidden preference")
	expand_map()
	check(nav.points==accepted,"unfold restores route without completing the grid")
	key(KEY_W,true);ticks(8);key(KEY_W,false)
	g.minimap.sync(.016)
	check(g.hero.distance_to(accepted[0])>10 and nav.points!=accepted,"walking sideways reattaches the line to the new foot")
	audit_trail(nav.points,goal)
	fold_map()
	await reopen()
	nav=g.minimap.walking_route
	check(not g.show_minimap and g.map_mark.get("from_map",false) and g.guide_target==g.Mark.ID,"existing remote mark restores with hidden minimap")
	expand_map();audit_trail(nav.points,goal)
	fold_map()
	g.map_mark.erase("from_map")
	await reopen()
	nav=g.minimap.walking_route
	expand_map();audit_trail(draw_path(g.guided_spot()),goal)
	check(not g.map_mark.has("from_map") and g.Mark.detail(g).contains("留下"),"old standing marks retain their meaning")
	fold_map()

	g.enter("street",Vector2(240,552),0)
	expand_map()
	var crowd_end:=Vector2(435,552)
	click_world(crowd_end);g.minimap.sync(.016)
	check(nav.direct,"the west bank lane is empty at first")
	g.world.rescued=true
	g.refresh_sketch_spots();g.minimap.sync(.016)
	check(nav.people.size()>=3 and not nav.direct and nav.short_route and nav.points.size()==4,"a group arriving in the lane invalidates the old line and needs two bends")
	audit_trail(nav.points,crowd_end)
	fold_map()

	g.world.board_locked=true
	g.enter("hinge",Vector2(615,514),0)
	expand_map()
	var across:=Vector2(1056,516)
	click_world(across);g.minimap.sync(.016)
	audit_trail(nav.points,across)
	g.world.board_locked=false
	g.refresh_sketch_spots();g.minimap.sync(.016)
	check(nav.links.short_path(g,g.hero,across,nav.people).is_empty(),"same endpoints do not create a path across a raised bridge")
	var prior:Dictionary=g.map_mark.duplicate()
	click_world(across+Vector2(10,0));settle()
	check(g.map_mark==prior and g.guided_spot().id=="hinge_west","detached opposite bank preserves old mark and guides to an exit")
	fold_map()

	g.enter("quay",Vector2(80,350),0)
	expand_map()
	var dock:=Vector2(950,688)
	click_world(dock)
	check(g.minimap.picker.pending and not nav.built,"a complex walk between dock levels uses the frame-budgeted grid")
	settle();g.minimap.sync(.016)
	audit_trail(nav.points,dock)
	check(not nav.short_route and nav.built,"the asynchronous map line completes at the exact point")
	fold_map()
	g.hush();g.writer.poll(true);await create_timer(.30).timeout;cleanup();await create_timer(.25).timeout
	print("BENT_MAP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"clicks":clicked,"keys":actions,"street":str(accepted)}))
	quit(0 if failures.is_empty() else 1)
