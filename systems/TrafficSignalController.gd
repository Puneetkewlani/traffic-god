extends RefCounted
const RED=0
const GREEN=1
const YELLOW=2
var state=RED
var timer=0.0
var fault=0.0
var age=0.0

func tap():
	if fault>0 or state==YELLOW: return false
	if state==GREEN:
		state=YELLOW
		timer=1.35
	else:
		state=GREEN
	age=0
	return true

func step(dt):
	age+=dt
	fault=maxf(0,fault-dt)
	if state==YELLOW:
		timer-=dt
		if timer<=0:
			state=RED
			age=0
