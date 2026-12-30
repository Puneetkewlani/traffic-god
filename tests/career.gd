extends SceneTree
func _initialize():
	seed(432)
	var levels=preload("res://systems/LevelManager.gd").new()
	var wins=0
	for n in range(1,levels.stages.size()+1):
		var c=levels.get_config(n,"Career",0)
		var s=preload("res://systems/TrafficManager.gd").new(n,"Career",c.nodes,c.ring)
		s.base_interval=c.interval
		var powers=preload("res://systems/PowerUpManager.gd").new()
		var events=preload("res://systems/EventManager.gd").new()
		s.smart=true
		for i in 3600:
			powers.step(1.0/30,s)
			s.smart=true
			if s.jam.value>=70: powers.use(5,s)
			if i%15==0: powers.use(3,s)
			events.step(1.0/30,s)
			s.step(1.0/30)
			if s.score.count>=c.goal or s.score.lives<=0 or s.jam.value>=100: break
		print(n," score ",s.score.count,"/",c.goal," jam ",int(s.jam.peak)," lives ",s.score.lives," time ",int(s.elapsed))
		if s.score.count>=c.goal and s.score.lives>0 and s.jam.value<100: wins+=1
		s.dispose()
	print("Career simulation: ",wins,"/",levels.stages.size())
	quit()

