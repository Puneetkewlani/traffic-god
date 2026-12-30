extends RefCounted
const DURATION=[5,10,15,0,12,0]
var charges=[2,2,2,2,2,2]
var cooldown=[0,0,0,0,0,0]
var active=[0,0,0,0,0,0]
func use(i,s):
	if charges[i]<=0 or cooldown[i]>0: return false
	if i==3:
		var found=false
		for v in s.cars:
			if v.broken>0:
				v.dead=true
				v.broken=0
				found=true
				break
		if not found: return false
	if i==4:
		if not s.cars.any(func(v): return v.emergency()): return false
		for j in s.map.nodes:
			j.block=[0,0]
			for l in j.lights: l.fault=0
		for v in s.cars: v.broken=0
	if i==5:
		for v in s.cars:
			v.wait=0
			v.risky=false
		s.jam.value=maxf(0,s.jam.value-35)
	charges[i]-=1
	active[i]=DURATION[i]
	cooldown[i]=25+DURATION[i]
	return true
func step(dt,s):
	for i in 6:
		cooldown[i]=maxf(0,cooldown[i]-dt)
		active[i]=maxf(0,active[i]-dt)
	s.smart=active[2]>0
	s.corridor=active[4]>0
	return 0.0 if active[0]>0 else (0.5 if active[1]>0 else 1.0)
