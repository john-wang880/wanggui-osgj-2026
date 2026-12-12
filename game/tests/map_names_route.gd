extends "res://tests/fold_walk_route.gd"

func inspect(m)->void:
	var names:Array[Dictionary]=m.legends
	var boxes:Array[Rect2]=[]
	for item in names:
		var box:Rect2=item.box
		if item.title.is_empty():continue
		if not box.has_area():
			if m.cached_expanded:check(false,"missing "+m.room+" "+item.id)
			continue
		check(m.paper_rect().encloses(box),"on the map "+item.id)
		for point in names:
			check(not box.grow(4.).has_point(point.point),"pin clear of "+item.id)
		for other in boxes:
			check(not box.intersects(other),"separate labels "+item.id)
		boxes.append(box)
	if m.cached_expanded:
		check(not boxes.is_empty(),"named places in "+m.room)
		var here:Vector2=m.map_point(g.hero)
		for item in boxes:check(not item.grow(6.).has_point(here),"visible arrow at "+m.room)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	fresh("calligraphy")
	var m=g.minimap
	for opened in [false,true]:
		if opened:
			for tag in ["cat_home","gate_open","shortcut","quay_unlatched","towpath","gangway"]:
				g.world[tag]=true
		for room in ["street","home","tea","market","alley","quay","marsh","mill","loft","court","shed","hinge"]:
			g.enter(room,g.Map.SPAWN[room],0)
			g._process(.5)
			inspect(m)
			expand_map()
			inspect(m)
			var origin:Vector2=g.hero
			for entry in m.legends:
				g.hero=(entry.point-m.offset)/m.factor
				for neighbor in m.Names.layout(m):
					check(neighbor.box.has_area(),"placed "+neighbor.id+" when standing by "+entry.id)
			g.hero=origin
			if not opened:await capture(room)
			fold_map()
	g.enter("street",g.Map.SPAWN.street,0)
	g._process(.5)
	expand_map()
	await capture("busy")
	var at:=Vector2(744.25,516.5)
	click_world(at)
	settle()
	check(g.map_mark.p.distance_to(at)<.002 and g.map_mark.near=="柳桥","same bridge coordinates")
	await capture("mark")
	fold_map()
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.2).timeout
	print("MAP_NAMES ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
