extends SceneTree
var g
func _initialize():
	run.call_deferred()
func snap(id):
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/"+id+".png")
func run():
	g=load("res://Main.tscn").instantiate()
	g.save=load("res://systems/SaveManager.gd").new("user://test.json")
	g.save.data.open=1
	g.save.data.coins=25
	g.save.data.xp=0
	g.save.data.day=Time.get_date_string_from_system()
	root.add_child(g)
	g.intro=5
	g.show_screen("Home")
	await snap("home")
	for key in ["Modes","Levels","Cities","Garage","Settings","Badges","Scores","Daily","Help"]:
		g.show_screen(key)
		await process_frame
	g.start(1,"Career",true)
	g.city.cam.size=g.city.zoom
	await snap("tutorial")
	for a in [0,1]:
		var p=g.city.project(g.city.signals[a][2])
		for down in [true,false]:
			var ev=InputEventMouseButton.new()
			ev.button_index=MOUSE_BUTTON_LEFT
			ev.position=p
			ev.pressed=down
			root.push_input(ev,true)
		await process_frame
	print("tutorial stage ",g.tutorial)
	g.show_screen("Paused")
	await process_frame
	g.show_screen("Play")
	for n in [1,8,32,50]:
		g.start(n,"Career")
		g.city.cam.size=g.city.zoom
		for i in 100: g.sim.step(0.016)
		g.city.update(0)
		await snap("level"+str(n))
		g.finish(n!=8)
		await process_frame
	g.home()
	g.audio.enabled=false
	for i in 12: await process_frame
	g.queue_free()
	await process_frame
	quit()

