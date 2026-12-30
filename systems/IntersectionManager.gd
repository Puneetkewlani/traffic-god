extends RefCounted
const SignalLight=preload("res://systems/TrafficSignalController.gd")
var center:Vector2
var lights=[SignalLight.new(),SignalLight.new()]
var block=[0.0,0.0]
var walk=0.0
var ring=false
var inside=[]
var busy=[0,0]
var cleared=[false,false]
var clean=true
var previous=0

func _init(z,circle):
	center=Vector2(0,z)
	ring=circle
	lights[0].state=1

func step(dt):
	walk=maxf(0,walk-dt)
	for i in 2:
		lights[i].step(dt)
		block[i]=maxf(0,block[i]-dt)
	inside.clear()

func auto(dt_limit,preferred=-1):
	var i=previous
	if lights[1-i].state==1 and lights[i].state!=1: i=1-i
	var next=1-i
	if preferred>=0:
		next=preferred
		i=1-next
	if lights[i].state==1 and (preferred>=0 or lights[i].age>=dt_limit):
		lights[i].tap()
	if lights[i].state==0 and lights[i].age>0.8 and lights[next].state==0:
		lights[next].tap()
		previous=next
	if lights[0].state==1 and lights[1].state==1: lights[i].tap()

