extends SceneTree

func _initialize()->void:
	var h=preload("res://ferry_helm.gd").new()
	var check:=0
	var sampled:Array[int]=[]
	for n in 9:
		var us:=Time.get_ticks_usec()
		for i in 90:
			h.pos=Vector2(94+i%4,162)
			h.heading=.2
			h.trim=i%7-3
			h.speed=7.
			h.line.begin(h,h.frame()*Vector2(238+(i%13)*25,148+(i%7)*21))
			check+=h.line.passage.size()
			check+=int(h.line.stops)*100
			h.line.cancel()
		if n>0:sampled.append(Time.get_ticks_usec()-us)
	sampled.sort()
	print("PROBE ",check," 90 routes upper median us ",sampled[4]," best/worst ",sampled[0]," ",sampled[7])
	quit()
