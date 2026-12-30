extends RefCounted
const EVENTS=["Crosswalk","Rain","Breakdown","Rush hour","Roadworks","Signal fault","Festival","VIP convoy"]
const START=[4,6,8,10,12,16,20,25]
var next=9.0
var weather=0.0
var surge=0.0
var festival=0.0
func step(dt,s):
	next-=dt
	weather=maxf(0,weather-dt)
	surge=maxf(0,surge-dt)
	festival=maxf(0,festival-dt)
	s.rain=weather>0
	s.rush=surge>0 or festival>0
	if s.level>=5 and s.mode!="Zen":
		for v in s.cars:
			if not v.risky and not v.committed and v.wait>v.TYPES[v.kind][4]*1.35 and v.index<v.lane.stops.size() and v.lane.stops[v.index].start-v.s<3 and randf()<dt*0.08:
				v.risky=true
				s.feedback.emit("Risky driver!",v.pos,0)
	if next>0 or s.level<4 or s.mode=="Zen": return
	next=randf_range(4,7) if s.mode=="Disaster" else randf_range(13,23)
	var options=[]
	for i in START.size():
		if s.level>=START[i]: options.append(i)
	trigger(options.pick_random(),s)
func trigger(i,s):
	var j=s.map.nodes.pick_random()
	var axis=randi()%2
	match i:
		0:
			if j.inside.size():
				next=minf(next,1.0)
				return
			j.walk=4.0
		1: weather=14
		2:
			var list=s.cars.filter(func(v):return not v.committed and v.index<v.lane.stops.size() and v.lane.stops[v.index].start-v.s<10)
			if list.is_empty(): return
			list.pick_random().broken=9
		3: surge=15
		4: j.block[axis]=7.0
		5:
			var l=j.lights[axis]
			if l.state==1: l.tap()
			l.fault=6.0
		6: festival=14
		7:
			s.spawn.vip_lane=s.map.lanes.pick_random()
			s.spawn.convoy=3
	s.feedback.emit(EVENTS[i],Vector3.ZERO,0)

