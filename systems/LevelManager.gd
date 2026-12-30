extends RefCounted
const CITIES=["Chandigarh","Mumbai","Tokyo","New York","Dubai","London"]
const MODES=["Career","Endless","Rush Hour","Disaster","Zen"]
const POWERS=["Freeze","Slow","Smart","Tow","Priority","Calm"]
const DETAILS=["Stop traffic for 5s","Half speed for 10s","Auto signals for 15s","Remove a breakdown","Priority route for 12s","Ease frustration"]
var stages=[]
func _init():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://levels.json"))
	for row in data:
		for i in int(row.count):
			stages.append({"city":int(row.city),"nodes":int(row.nodes),"ring":row.ring,"goal":int(row.goal)+i*2,"interval":float(row.spacing)-i*0.06,"time":int((stages.size()+1)/3.0)%3})
func get_config(n,mode,city):
	var c=stages[n-1].duplicate()
	if mode!="Career":
		c.city=city
		c.nodes=[1,1,2,2,2,3][city]
		c.ring=city>=4
		c.goal=0
		c.interval=2.35 if mode=="Rush Hour" else (5.8 if mode=="Zen" else 3.9)
		c.time=city%3
	return c

