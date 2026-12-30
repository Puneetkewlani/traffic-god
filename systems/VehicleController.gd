extends RefCounted
# length, cruise, acceleration, brake, patience, name
const TYPES=[
	[2.0,4.8,3.6,6.0,13,"Hatch"],[2.4,5.1,3.4,6.2,14,"Sedan"],
	[2.5,4.7,3.2,5.8,16,"SUV"],[1.35,6.1,5.3,7.4,9,"Bike"],
	[4.1,3.9,2.4,4.6,22,"Bus"],[3.75,3.7,2.1,4.4,23,"Truck"],
	[2.8,6.3,4.3,7.9,7,"Medic"],[2.45,6.6,4.8,8.1,6,"Police"],
	[3.5,5.5,3.0,5.3,8,"Fire"],[1.65,4.1,3.8,5.4,11,"Auto"],
	[2.7,4.5,3.1,5.7,15,"Van"],[2.25,5.6,4.9,6.9,12,"EV"]]
var kind:int
var size:float
var speed:float
var s:float
var wait:float
var broken:float
var index:int
var committed:bool
var risky:bool
var dead:bool
var near:bool
var lane
var pos:Vector3
var dir:Vector3
var model
var variant:int
var vip:bool

func reset(l,t,p,is_vip=false):
	lane=l
	kind=t
	size=TYPES[t][0]
	s=p
	speed=TYPES[t][1]
	wait=0
	broken=0
	index=0
	committed=false
	risky=false
	dead=false
	near=false
	variant=randi()%6
	vip=is_vip
	locate()

func emergency():
	return kind in [6,7,8] or vip

func locate():
	pos=lane.pos(s)
	dir=(lane.pos(s+0.15)-lane.pos(s-0.15)).normalized()

func step(dt,front,rain,limit):
	var spec=TYPES[kind]
	var brake=spec[3]*(0.63 if rain else 1.0)
	var gap=100.0
	if front!=null: gap=front.s-(size+front.size)*0.5-s-0.46
	if index<lane.stops.size():
		var gate=lane.stops[index]
		var j=gate.j
		var light=j.lights[lane.axis]
		var distance=gate.start-s-size*0.5
		var open=(light.state==1 or risky) and j.block[lane.axis]<=0 and j.walk<=0
		if not committed and limit<90: gap=minf(gap,limit)
		elif not committed:
			if distance<=0.08 and open: committed=true
			elif light.state==2 and light.age<=dt+0.00001 and distance<speed*speed/(2*brake)+0.1 and speed>0.4 and j.walk<=0 and j.block[lane.axis]<=0: committed=true
			elif not open: gap=minf(gap,distance)
			if open and distance<=speed*dt+0.1: committed=true
	gap=maxf(0,minf(gap,limit))
	broken=maxf(0,broken-dt)
	var aim=minf(spec[1],sqrt(2*brake*gap))
	speed=move_toward(speed,aim,dt*(spec[2] if speed<aim else brake))
	if broken>0: speed=0
	s+=minf(speed*dt,gap)
	if gap<0.001: speed=0
	wait=maxf(0,wait+(dt if speed<0.5 else -dt*2))
	locate()

