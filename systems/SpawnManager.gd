extends RefCounted
const Car=preload("res://systems/VehicleController.gd")
var timers=[]
var convoy=0
var vip_lane
func add(sim,l,k,p,vip=false):
	if sim.cars.size()>=110: return false
	if not l.cars.is_empty() and l.cars.back().s-p<(Car.TYPES[k][0]+l.cars.back().size)*0.5+0.65: return false
	var v=sim.pool.pop_back() if sim.pool.size() else Car.new()
	v.reset(l,k,p,vip)
	l.cars.append(v)
	sim.cars.append(v)
	return true

func seed_lanes(sim):
	for l in sim.map.lanes:
		timers.append(randf_range(0.3,2.6))
		for p in ([23,11] if sim.map.nodes.size()>1 else [23,15,6]): add(sim,l,[0,1,2,3,9,10,11].pick_random(),p)
func step(dt,sim):
	for i in timers.size():
		timers[i]-=dt
		if timers[i]>0: continue
		var l=sim.map.lanes[i]
		var vip=convoy>0 and l==vip_lane
		var k=[0,1,2,3,9,10,11].pick_random()
		if sim.level>=21 and randf()<0.24: k=[3,9].pick_random()
		if sim.level>=2 and randf()<0.2: k=[4,5].pick_random()
		if sim.level>=3 and randf()<0.065: k=randi_range(6,8)
		if vip: k=7
		if add(sim,l,k,0,vip):
			if vip: convoy-=1
			var ring_approach=l.stops.any(func(g):return g.j.ring)
			timers[i]=1.25 if vip else sim.interval()*randf_range(0.76,1.28)*(1.18 if ring_approach else 1.0)
		else: timers[i]=0.4


