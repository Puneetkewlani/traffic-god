extends RefCounted
var value=0.0
var peak=0.0
func step(dt,cars,junctions):
	var load_sum=0.0
	for v in cars:
		var stress=v.wait/v.TYPES[v.kind][4]
		if stress>0.55:
			load_sum+=minf(3,stress)*(2.4 if v.emergency() else 1.0)
			if stress>1 and v.index<v.lane.stops.size(): v.lane.stops[v.index].j.clean=false
	value=clampf(value+dt*clampf(load_sum/junctions*(1.6 if junctions==1 else 1.12)-2.0,-3,12),0,100)
	peak=maxf(peak,value)

