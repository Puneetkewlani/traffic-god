extends SceneTree
var g
var failures=0
func check(ok,msg):
	if not ok:
		failures+=1
		printerr("FAIL: ",msg)
func _initialize():
	run.call_deferred()
func touch(p):
	for state in [true,false]:
		var event=InputEventScreenTouch.new()
		event.position=root.get_final_transform()*p
		event.pressed=state
		Input.parse_input_event(event)
		await process_frame
		await process_frame
func run():
	g=load("res://Main.tscn").instantiate()
	g.save=preload("res://systems/SaveManager.gd").new("user://session-test.json")
	root.add_child(g)
	g.intro=10
	g.start(1,"Career",true)
	await process_frame
	await touch(g.city.project(g.city.signals[0][2]))
	check(g.tutorial==2,"touch arrow")
	await touch(g.city.project(g.city.signals[1][2]))
	check(g.tutorial==0,"touch stop")
	await touch(g.ui.origin+Vector2(430,56))
	check(g.screen=="Paused","touch pause")
	var at=g.sim.elapsed
	await process_frame
	check(g.sim.elapsed==at,"pause")
	await touch(g.ui.origin+Vector2(220,330))
	check(g.screen=="Play","touch resume")
	await touch(g.ui.origin+Vector2(50,833))
	check(g.powers.charges[0]==1,"touch power")
	g.start(1,"Rush Hour")
	g.seconds=119.999
	await process_frame
	await process_frame
	check(g.screen=="Complete","120 second finish")
	g.start(1,"Endless")
	g.sim.score.lives=0
	await process_frame
	await process_frame
	check(g.screen=="Game over","out of lives")
	g.start(1,"Disaster")
	g.sim.jam.value=100
	g.powers.active[0]=2
	await process_frame
	await process_frame
	check(g.screen=="Game over","full jam")
	g.start(1,"Zen")
	g.sim.jam.value=100
	await process_frame
	check(g.screen=="Play","zen still live")
	g.home()
	g.d.coins=100
	g.d.owned=[]
	g.d.style=[0,0,0]
	g.show_screen("Garage")
	await process_frame
	await touch(g.ui.origin+Vector2(240,450))
	check(g.d.style[0]==1 and g.d.coins==25,"buy rose paint")
	g.show_screen("Settings")
	await process_frame
	var old_sound=g.d.sound
	await touch(g.ui.origin+Vector2(235,290))
	check(g.d.sound!=old_sound,"toggle sound")
	g.d.today=100
	g.d.claimed=false
	g.show_screen("Daily")
	await process_frame
	await touch(g.ui.origin+Vector2(230,550))
	check(g.d.claimed and g.d.coins==85,"daily claim")
	g.d.open=1
	g.show_screen("Levels")
	await process_frame
	await touch(g.ui.origin+Vector2(125,292))
	check(g.screen=="Play" and g.mode=="Career" and g.level==1,"level selection")
	g.sim.score.count=g.config.goal
	await process_frame
	await process_frame
	check(g.screen=="Complete" and g.d.open==2 and g.stars==3,"career win")
	var recovered=preload("res://systems/SaveManager.gd").new("user://session-test.json")
	check(recovered.data.open==2 and recovered.data.style[0]==1,"saved campaign and garage")
	var baseline=0
	for i in 12:
		g.start(50,"Career")
		await process_frame
		await process_frame
		if i==1: baseline=get_node_count()
		if i==11:
			print("Restart nodes: ",baseline," -> ",get_node_count())
			check(get_node_count()==baseline,"restart node count")
	g.queue_free()
	await process_frame
	print("Session failures: ",failures)
	quit(failures)

