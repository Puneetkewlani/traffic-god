extends RefCounted
signal feedback(label,position,amount)
const Map=preload("res://systems/LaneManager.gd")
var score=preload("res://systems/ScoreManager.gd").new()
var jam=preload("res://systems/CongestionManager.gd").new()
var spawn=preload("res://systems/SpawnManager.gd").new()
var collisions=preload("res://systems/CollisionManager.gd").new()
var map
var cars=[]
var pool=[]
var elapsed=0.0
var level:int
var mode:String
var smart=false
var rain=false
var rush=false
var base_interval=4.6
var corridor=false
func _init(n=1,m="Career",count=1,ring=false):
	level=n
	mode=m
	map=Map.new(count,ring)
	spawn.seed_lanes(self)
func interval():
	return maxf(1.68,base_interval-elapsed*0.004)*(0.72 if rush else 1.0)
func tap(j,a):
	return j.lights[a].tap()
func step(dt):
	elapsed+=dt
	score.step(dt)
	spawn.step(dt,self)
	for j in map.nodes:
		if smart or corridor:
			var pref=-1
			if corridor:
				for v in cars:
					if v.emergency() and v.index<v.lane.stops.size() and v.lane.stops[v.index].j==j and not v.committed:
						pref=v.lane.axis
						break
			j.auto(5.5 if j.ring else 4.2,pref)
		j.step(dt)
	for l in map.lanes:
		var lead=null
		for v in l.cars:
			var limit=100.0
			if not v.committed and v.index<l.stops.size():
				var g=l.stops[v.index]
				var j=g.j
				# A yellow phase protects vehicles already committed to the crossing.
				var hold=j.busy[1-l.axis]>0 and (j.ring or j.lights[1-l.axis].state!=1)
				if v.index+1<l.stops.size():
					# Reserve space beyond this crossing, including cars still en route.
					var room=l.stops[v.index+1].start-g.end
					for ahead in l.cars:
						if ahead==v: break
						if ahead.s-ahead.size/2<l.stops[v.index+1].start: room-=ahead.size+0.47
					if room<v.size+0.1: hold=true
				if hold and j.lights[l.axis].state==1 and j.lights[1-l.axis].state==0 and v.s>g.start-4 and v.index+1>=l.stops.size():
					j.lights[l.axis].age=minf(j.lights[l.axis].age,1.2)
				if hold:
					limit=g.start-v.s-v.size*0.5
					if limit<0.2: limit=0
			var was_committed=v.committed
			v.step(dt,lead,rain,limit)
			lead=v
			if v.index<l.stops.size():
				var gate=l.stops[v.index]
				if v.committed:
					if not was_committed: gate.j.busy[l.axis]+=1
					gate.j.inside.append(v)
				if v.s-v.size/2>=gate.end:
					gate.j.busy[l.axis]-=1
					var reward=score.clear_car(v,gate.j)
					feedback.emit("Clear",v.pos,reward)
					v.index+=1
					v.committed=false
					v.risky=false
					v.near=false
			if v.s>=l.length: v.dead=true
	for j in map.nodes: collisions.inspect(self,j)
	for i in range(cars.size()-1,-1,-1):
		var v=cars[i]
		if v.dead:
			if v.committed: v.lane.stops[v.index].j.busy[v.lane.axis]-=1
			v.lane.cars.erase(v)
			cars.remove_at(i)
			if v.model: v.model.visible=false
			pool.append(v)
	jam.step(dt,cars,map.nodes.size())
func dispose():
	for v in cars+pool:
		v.lane=null
		v.model=null
	for l in map.lanes: l.cars.clear()
	for j in map.nodes: j.inside.clear()



