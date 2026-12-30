extends SceneTree
const Sim=preload("res://systems/TrafficManager.gd")
func _initialize():
	seed(223)
	for num in [1,2,3]:
		var s=Sim.new(12,"Career",num,num==3)
		s.smart=true
		var worst=0.0
		var start=Time.get_ticks_msec()
		var ticks=[]
		for frame in 7200:
			s.step(1.0/30)
			if frame%1800==1799:
				ticks.append(Time.get_ticks_msec()-start)
				start=Time.get_ticks_msec()
			for l in s.map.lanes:
				var prev=null
				for v in l.cars:
					worst=maxf(worst,v.wait)
					if prev and prev.s-v.s<(prev.size+v.size)*0.5+0.44:
						print("OVERLAP")
						quit(1)
						return
					prev=v
		print(num," junctions | crossings ",s.score.count," lives ",s.score.lives," longest wait ",worst," pool ",s.cars.size()+s.pool.size())
		print("ms per 1,800 steps ",ticks)
		if s.score.lives!=3 or worst>=120 or s.cars.size()+s.pool.size()>110:
			quit(1)
			return
		s.dispose()
	quit()


