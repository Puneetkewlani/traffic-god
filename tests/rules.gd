extends SceneTree
const Sim=preload("res://systems/TrafficManager.gd")
const Saves=preload("res://systems/SaveManager.gd")
const Levels=preload("res://systems/LevelManager.gd")
const Powers=preload("res://systems/PowerUpManager.gd")
const Events=preload("res://systems/EventManager.gd")
var failures=0
var checks=0
func check(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL: ",label)
		failures+=1
func _initialize():
	seed(101)
	var levels=Levels.new()
	check(levels.stages.size()==50,"50 levels")
	var s=Sim.new()
	var j=s.map.nodes[0]
	var a=s.map.lanes[0].cars[0]
	var b=s.map.lanes[2].cars[0]
	a.kind=0
	b.kind=4
	check(s.score.clear_car(a,j)==10,"car")
	check(s.score.clear_car(b,j)==70,"bus plus cycle")
	a.kind=6
	a.near=true
	check(s.score.clear_car(a,j)==115,"emergency plus near miss")
	for i in 20: s.score.clear_car(a,j)
	check(s.score.combo==5,"combo ceiling")
	s.score.step(7)
	check(s.score.combo==1,"combo expiry")
	s.dispose()
	s=Sim.new()
	j=s.map.nodes[0]
	s.tap(j,0)
	check(j.lights[0].state==2 and not s.tap(j,0),"yellow lock")
	for i in 1200: s.step(1.0/60)
	check(j.lights[0].state==0 and s.score.count==0,"red stop")
	check(s.jam.value>0,"congestion")
	s.tap(j,1)
	for i in 300: s.step(1.0/60)
	check(s.score.count>0,"resume on green")
	s.dispose()
	s=Sim.new()
	s.tap(s.map.nodes[0],1)
	for i in 900: s.step(1.0/60)
	check(s.score.lives<3,"collision penalty")
	s.dispose()
	s=Sim.new(50,"Zen")
	s.tap(s.map.nodes[0],1)
	for i in 900: s.step(1.0/60)
	check(s.score.lives==3,"zen immunity")
	s.dispose()
	s=Sim.new(50,"Disaster")
	var events=Events.new()
	var powers=Powers.new()
	j=s.map.nodes[0]
	for i in 8: events.trigger(i,s)
	events.step(0.1,s)
	check(j.walk>0 and s.rain and s.rush and events.festival>0,"weather and crowd")
	check(j.block.max()>0 and s.spawn.convoy==3 and j.lights.any(func(l):return l.fault>0),"block fault VIP")
	check(powers.use(3,s),"tow")
	s.cars.back().kind=6
	check(powers.use(4,s) and j.block.max()==0,"priority")
	check(powers.use(0,s) and not powers.use(0,s) and powers.step(1,s)==0,"freeze and cooldown")
	check(powers.use(1,s) and powers.step(4,s)==0.5,"slow")
	check(powers.use(2,s) and powers.step(1,s)==0.5 and s.smart,"smart")
	s.jam.value=65
	check(powers.use(5,s) and s.jam.value==30,"calm")
	powers.step(60,s)
	check(powers.use(0,s) and powers.charges[0]==0,"charges")
	s.dispose()
	var path="user://rules-test.json"
	var save=Saves.new(path)
	for i in 5:
		save.data.coins=100+i
		check(save.write(),"write %d"%i)
	check(Saves.new(path).data.coins==104,"load")
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	check(Saves.new(path).data.coins==103,"backup recovery")
	print("Rules: ",checks," checks, ",failures," failures")
	quit(failures)
