extends Node
const Traffic=preload("res://systems/TrafficManager.gd")
const City=preload("res://systems/City.gd")
const Powers=preload("res://systems/PowerUpManager.gd")
const Events=preload("res://systems/EventManager.gd")
var levels=preload("res://systems/LevelManager.gd").new()
var save=preload("res://systems/SaveManager.gd").new()
var awards=preload("res://systems/AchievementManager.gd").new()
var audio=preload("res://systems/AudioManager.gd").new()
var ui=preload("res://systems/UIManager.gd").new()
var sim
var city
var powers
var events
var screen="Splash"
var level=1
var mode="Career"
var config
var seconds=0.0
var intro=0.0
var tutorial=0
var earned=0
var stars=0
var best=1
var daily=false
var accumulator=0.0
var slow_frames=0.0
var background=false
var d
func _ready():
	get_tree().auto_accept_quit=false
	get_tree().quit_on_go_back=false
	d=save.data
	d.open=clampi(d.open,1,levels.stages.size())
	daily=save.daily()
	add_child(audio)
	var canvas=CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(ui)
	ui.initialize(self)
	settings()
	load_map(true)
	show_screen("Splash")
func settings():
	audio.enabled=d.sound
	audio.haptic=d.haptic
	Engine.max_fps=30 if d.lite else 60
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if d.lite else Viewport.MSAA_2X
	if city: city.sun.shadow_enabled=Engine.max_fps==60
func load_map(demo=false):
	if sim:
		sim.dispose()
		city.queue_free()
	config=levels.get_config(level,mode,d.city)
	if demo:
		config=levels.get_config(1,"Career",0)
		config.city=d.city
	sim=Traffic.new(1 if demo else (level if mode=="Career" else 50),mode,config.nodes,config.ring)
	sim.base_interval=config.interval
	sim.smart=demo
	if not demo: sim.feedback.connect(feedback)
	powers=Powers.new()
	events=Events.new()
	city=City.new()
	add_child(city)
	city.setup(sim,config.city,config.time,d.style)
	city.sun.shadow_enabled=Engine.max_fps==60
	city.update(0)
	seconds=0
	accumulator=0
	best=1
func show_screen(name_id):
	screen=name_id
	ui.build()
func home():
	daily=save.daily() or daily
	ui.ttl=0
	tutorial=0
	load_map(true)
	show_screen("Home")
func start(n,m,teach=false):
	mode=m
	level=n
	load_map()
	ui.ttl=0
	tutorial=1 if teach else 0
	show_screen("Play")
func signal_tap(j,a):
	if screen!="Play": return
	if tutorial==1 and a!=0 or tutorial==2 and a!=1: return
	if not sim.tap(j,a): return
	audio.play("click")
	audio.buzz()
	if tutorial==1: tutorial=2
	elif tutorial==2:
		tutorial=0
		d.tutorial=true
		save.write()
		ui.toast("Keep alternating before queues grow")
func use(i):
	if tutorial: return
	if powers.charges[i]==0 or powers.cooldown[i]>0:
		ui.toast("No charges left" if powers.charges[i]==0 else "Recharging")
		return
	if powers.use(i,sim):
		audio.play("reward")
		ui.toast(levels.DETAILS[i])
	elif i==3: ui.toast("No breakdown to tow")
	elif i==4: ui.toast("No priority vehicle")
func feedback(label,p,amount):
	if label=="Clear":
		best=maxi(best,sim.score.combo)
		ui.burst(city.project(p),amount)
		if sim.score.count%3==0 or amount>=50: audio.play("reward",-20)
	elif label=="Crash":
		city.shake=0.43
		ui.burst(city.project(p),0)
		audio.play("crash")
		audio.buzz(115)
		ui.toast("Collision" if mode=="Zen" else "Collision   −1 life")
	else:
		ui.toast(label)
		audio.play("horn",-18)
func finish(win):
	ui.ttl=0
	daily=save.daily() or daily
	var sc=sim.score
	earned=int(sc.count/5.0)
	stars=0
	if win and mode=="Career":
		stars=1+int(sc.lives==3)+int(sc.lives==3 and sim.jam.peak<45)
		d.stars[str(level)]=maxi(stars,int(d.stars.get(str(level),0)))
		d.open=mini(levels.stages.size(),maxi(d.open,level+1))
		earned+=stars*15
	d.coins+=earned
	d.xp+=sc.count+stars*20
	d.cars+=sc.count
	d.priority+=sc.medics
	d.today+=sc.count
	d.best=maxi(d.best,best)
	if not d.scores.has(mode): d.scores[mode]=[]
	var board=d.scores[mode]
	board.append(sc.points)
	board.sort()
	board.reverse()
	if board.size()>5: board.resize(5)
	awards.check(d)
	save.write()
	audio.play("reward" if win else "crash")
	show_screen("Complete" if win else "Game over")
func _process(delta):
	if background: return
	var dt=minf(0.1,delta)
	intro+=dt
	if screen=="Splash" and intro>1.65: show_screen("Home")
	var live=screen=="Play"
	var demo=not screen in ["Play","Paused","Guide","Complete","Game over"]
	if live and not d.lite and Engine.max_fps==60:
		slow_frames=maxf(0,slow_frames+(dt if delta>0.029 else -dt))
		if slow_frames>4:
			Engine.max_fps=30
			city.sun.shadow_enabled=false
			get_viewport().msaa_3d=Viewport.MSAA_DISABLED
	if live or demo:
		var speed_scale=1.0
		if live:
			if tutorial==1 or (tutorial==2 and sim.map.nodes[0].lights[0].state==0): speed_scale=0
			elif not tutorial:
				seconds+=dt
				speed_scale=powers.step(dt,sim)
		accumulator+=dt*speed_scale
		while accumulator>=1.0/60:
			accumulator-=1.0/60
			if live: events.step(1.0/60,sim)
			sim.step(1.0/60)
		city.update(dt*speed_scale if not tutorial else dt)
		if live:
			if mode!="Zen" and (sim.jam.value>=100 or sim.score.lives<=0): finish(false)
			elif mode=="Career" and sim.score.count>=config.goal or mode=="Rush Hour" and seconds>=120: finish(true)
	audio.update(dt,sim,live)
	ui.update(dt)
func back():
	match screen:
		"Home": get_tree().quit()
		"Play": show_screen("Paused")
		"Paused": show_screen("Play")
		"Guide": show_screen("Paused")
		_: home()
func _notification(what):
	if not is_node_ready(): return
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if screen in ["Play","Guide"]: show_screen("Paused")
		background=true
		AudioServer.set_bus_mute(0,true)
		save.write()
	if what==NOTIFICATION_APPLICATION_RESUMED or what==NOTIFICATION_APPLICATION_FOCUS_IN:
		background=false
		AudioServer.set_bus_mute(0,false)
	if what==NOTIFICATION_WM_GO_BACK_REQUEST: back()
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		save.write()
		get_tree().quit()
func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"): back()
func _exit_tree():
	if sim: sim.dispose()



