extends RefCounted
var points=0
var lives=3
var combo=1
var streak=0
var count=0
var grace=0.0
var medics=0
func step(dt):
	grace-=dt
	if grace<=0:
		streak=0
		combo=1
func clear_car(v,j):
	count+=1
	streak+=1
	grace=6.0
	combo=mini(5,1+int((streak-1)/4.0))
	var base=10
	if v.kind in [4,5]: base=20
	if v.emergency():
		base=100
		medics+=1
	if v.near: base+=15
	j.cleared[v.lane.axis]=true
	if j.cleared[0] and j.cleared[1]:
		if j.clean: base+=50
		j.clean=true
		j.cleared=[false,false]
	points+=base*combo
	return base*combo
func crash(zen):
	if not zen: lives-=1
	grace=0
	step(0)
