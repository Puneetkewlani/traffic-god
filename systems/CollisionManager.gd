extends RefCounted
func inspect(sim,j):
	if j.ring: return
	for i in j.inside.size():
		var a=j.inside[i]
		if a.dead: continue
		for b in j.inside.slice(i+1):
			if b.dead or a.lane.axis==b.lane.axis: continue
			var d=a.pos-b.pos
			var gap=maxf(absf(d.dot(a.dir))-a.size*0.5-0.51,absf(d.dot(b.dir))-b.size*0.5-0.51)
			if gap<0:
				a.dead=true
				b.dead=true
				j.clean=false
				sim.score.crash(sim.mode=="Zen")
				sim.feedback.emit("Crash",a.pos,0)
				break
			elif gap<0.32:
				if d.dot(a.dir)>0: b.near=true
				else: a.near=true
