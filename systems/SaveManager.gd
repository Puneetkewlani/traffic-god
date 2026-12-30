extends RefCounted
var path="user://traffic.json"
var data={"open":1,"coins":0,"xp":0,"stars":{},"scores":{},"style":[0,0,0],"owned":[],"sound":true,"haptic":true,"lite":false,"day":"","today":0,"claimed":false,"cars":0,"priority":0,"best":1,"badges":[],"tutorial":false,"city":0}
func _init(file="user://traffic.json"):
	path=file
	for p in [path,path+".bak"]:
		if not FileAccess.file_exists(p): continue
		var j=JSON.new()
		if j.parse(FileAccess.get_file_as_string(p))!=OK or not j.data is Dictionary: continue
		for key in data:
			if not j.data.has(key): continue
			var v=j.data[key]
			if data[key] is int and (v is int or v is float): data[key]=int(v)
			elif typeof(v)==typeof(data[key]): data[key]=v
		break
	data.open=maxi(data.open,1)
	data.city=clampi(data.city,0,5)
	if data.style.size()!=3: data.style=[0,0,0]
	for i in 3: data.style[i]=clampi(int(data.style[i]),0,3) if str(data.style[i]).is_valid_float() else 0
func daily():
	var day=Time.get_date_string_from_system()
	if data.day==day: return false
	data.day=day
	data.today=0
	data.claimed=false
	data.coins+=25
	write()
	return true
func target():
	return 30+int(data.day.right(2))%5*10
func write():
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(data))
	f.close()
	if FileAccess.file_exists(path):
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK

