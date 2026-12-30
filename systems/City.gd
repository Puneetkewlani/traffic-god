extends Node3D
const Geo=preload("res://systems/Geometry.gd")
const Art=preload("res://systems/VehicleArt.gd")
const palettes=[
	["f2b37e","ffe2ad","6cd0b3","ff8578","8dd14f"],
	["ff9472","50bfce","f9c563","f47788","58ba88"],
	["fa98b7","efeff3","85accd","f25768","ff98ac"],
	["b75b42","f19f6b","abc1da","397091","8ac65f"],
	["ffe2ac","52bccc","f4bf85","7ecedd","e6bb7a"],
	["b35e55","ffbd8e","decdbc","6a87ac","70ac53"]]
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var mat=StandardMaterial3D.new()
var cache={}
var walkers=[]
var lamps=[]
var signals=[]
var night=false
var sim
var shake=0.0
var zoom=25.0
var skin=0
var rng=RandomNumberGenerator.new()
var palette
var district
var hour
var clock=0.0
var static_city=MeshInstance3D.new()
func project(p):
	return cam.unproject_position(p)
func setup(s,city,time,style):
	sim=s
	district=city
	skin=int(style[0])
	palette=palettes[city]
	hour=time
	night=time==2
	rng.seed=1000+city*453+s.level
	mat.vertex_color_use_as_albedo=true
	mat.albedo_color=Color(0.91,0.91,0.91)
	mat.roughness=0.9
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect=Camera3D.KEEP_WIDTH
	cam.current=true
	cam.far=149
	cam.rotation_degrees=Vector3(-54,32 if s.map.nodes.size()==1 else 18,0)
	zoom=[0,23,29,38][s.map.nodes.size()]
	cam.size=zoom*1.15
	cam.position=cam.basis.z*80
	add_child(sun)
	sun.rotation_degrees=Vector3(-51,-33,0)
	sun.light_color=Color(["fff5de","ffb679","b4caff"][time])
	sun.light_energy=[0.63,0.59,0.28][time]
	sun.shadow_enabled=true
	sun.shadow_opacity=0.68
	sun.shadow_bias=0.025
	sun.shadow_normal_bias=0.8
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=126
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("8bcdd7")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(["dceaff","ecccee","8298ed"][time])
	env.ambient_light_energy=[0.43,0.41,0.36][time]
	cam.environment=env
	var g=Geo.new()
	var road=["414e64","705777","2b6472","80564b"][int(style[1])]
	g.box(0,-0.51,0,110,0.45,120,"e7bf89" if city==4 else "7ccf91")
	g.box(0,-0.15,0,7.6,0.11,108,"dbdfd7")
	g.box(0,-0.1,0,5.6,0.11,108,road)
	for j in s.map.nodes:
		var z=j.center.y
		g.box(0,-0.16,z,104,0.1,7.6,"dbdfd7")
		g.box(0,-0.09,z,104,0.12,5.6,road)
		if j.ring:
			g.disc(0,0.04,z,4.93,0.03,4.93,road,40)
			g.disc(0,0.08,z,1.92,0.18,1.92,"f3eee4",28)
			g.disc(0,0.26,z,1.72,0.04,1.72,"64c473",28)
			tree(g,0,z,1)
		for side in [-1,1]:
			for axis in 2:
				var a=Vector2.RIGHT if axis==0 else Vector2.DOWN
				var b=a.orthogonal()
				var edge=5.1 if j.ring else 3.8
				var anchor=j.center+side*(a*(edge+0.48)+b*2.92)
				g.box(anchor.x,0,anchor.y,0.15,1.42,0.15,"25344c")
				signals.append([j,axis,Vector3(anchor.x,1.4,anchor.y),side])
				for r in 9:
					var p=j.center+side*a*(edge-0.5)+b*(r-4)*0.55
					g.box(p.x,0.034,p.y,0.68 if axis==0 else 0.27,0.01,0.27 if axis==0 else 0.68,"f6f3df")
				var stop=j.center+side*(a*edge+b*1.34)
				g.box(stop.x,0.035,stop.y,0.12 if axis==0 else 2.42,0.01,2.42 if axis==0 else 0.12,"fff7de")
				for i in 22:
					var p=j.center+side*a*(edge+1+i*1.8)
					if axis==1 and ((side==1 and j!=s.map.nodes.back()) or (side==-1 and j!=s.map.nodes.front())) and absf(p.y-z)>7.5: break
					g.box(p.x,0.033,p.y,0.92 if axis==0 else 0.09,0.01,0.09 if axis==0 else 0.92,"ffcc63")
					for k in [-1,1]:
						var q=p+b*k*2.65
						g.box(q.x,0.032,q.y,1.81 if axis==0 else 0.06,0.01,0.06 if axis==0 else 1.81,"c4ced1")
				var lamp=j.center+side*(a*7.2-b*3.23)
				g.box(lamp.x,0,lamp.y,0.1,1.9,0.1,"284354")
				g.box(lamp.x-0.04,1.9,lamp.y,0.45,0.16,0.28,"fff4bf")
				lamps.append(Vector3(lamp.x,2,lamp.y))
				var person=Geo.new()
				person.box(0,0,0,0.24,0.54,0.25,Art.paints[rng.randi()%6])
				person.box(0,0.54,0,0.27,0.26,0.27,"ffca96")
				person.box(0,0.76,0,0.3,0.12,0.3,"452c42")
				var body=MeshInstance3D.new()
				body.mesh=person.finish(mat)
				add_child(body)
				walkers.append([body,j,side,a,b])
	var rows=[]
	for j in s.map.nodes: rows.append(j.center.y+7.5)
	for i in 5:
		rows.append(s.map.nodes.front().center.y-7.5-i*7.5)
		if i>0: rows.append(s.map.nodes.back().center.y+7.5+i*7.5)
	for z in rows:
		for side in [-1,1]:
			for col in 5:
				var x=(7.5+col*7.5)*side
				if absf(x)>34 or absf(z)>43: continue
				g.box(x,-0.23,z,7.41,0.26,7.41,"c8d5cf")
				g.box(x,0.04,z,6.95,0.05,6.95,"8ed887" if city!=4 else "efd492")
				var park=rng.randf()<0.2 or (col==0 and z>0 and side==1 and z<9)
				if park:
					g.box(x,0.09,z,1.1,0.02,6.9,"ffe0ad")
					g.box(x,0.1,z,6.9,0.02,1.1,"ffe0ad")
					for u in [-2,2]:
						for v in [-2,2]: tree(g,x+u,z+v,rng.randf_range(0.7,1.15))
					g.disc(x,0.13,z,1.3,0.23,1.3,"f6edd7",14)
					g.disc(x,0.37,z,1.1,0.03,1.1,"42cbdf",14)
					g.disc(x,0.4,z,0.4,0.54,0.2,"afedff")
				else:
					var h=rng.randi_range(1,2 if city==0 else 5)
					if col==0: h=mini(h,2)
					building(g,x,z,h)
					tree(g,x-side*2.87,z-2.43,0.73)
					tree(g,x-side*2.87,z+1.8,0.94)
	add_child(static_city)
	static_city.mesh=g.finish(mat)

func building(g,x,z,floors):
	var h=floors*1.56+0.34
	var c=palette[rng.randi()%4]
	g.box(x-0.48,0.095,z-0.52,4.87,0.01,4.93,"64a779")
	g.box(x,0.11,z,4.6,h,4.47,c)
	g.box(x,h,z,4.85,0.21,4.72,"fff5de")
	g.box(x,h+0.21,z,4.27,0.06,4.15,"91a5b7" if district!=0 else "df7156")
	if district==0:
		for r in 4:
			g.box(x-1.48+r*0.28,h+0.28,z,0.17,0.07,3.65,"f8986e")
	if district==1 and sim.level>=21:
		g.disc(x-1,h+0.28,z+0.6,0.68,1.1,0.68,"407eab")
		g.disc(x-1,h+1.38,z+0.6,0.73,0.15,0.63,"255985")
	g.box(x+0.72,h+0.27,z-0.7,1.46,0.53,1.1,"ede7dc")
	g.box(x+0.72,h+0.81,z-0.7,1.12,0.03,0.86,"728392")
	if district==4: g.disc(x,h+0.26,z,1.2,1.71,0.12,"f9bc42")
	if district==5: g.box(x-1.29,h,z,0.55,1.3,0.64,"8d4c47")
	for floor_id in floors:
		var y=0.58+floor_id*1.56
		for i in [-1,0,1]:
			var glass="ffdf85" if night and rng.randf()<0.71 else "366383"
			g.box(x+i*1.29,y,z+2.25,0.86,0.91,0.06,glass)
			g.box(x+2.31,y,z+i*1.29,0.06,0.91,0.86,glass)
		g.box(x,y-0.1,z+2.27,4.58,0.12,0.15,"fff2de")
		g.box(x+2.34,y-0.1,z,0.15,0.12,4.52,"fff2de")
	g.box(x,0.06,z+2.29,1.0,1.32,0.12,"223953")
	for i in 7: g.box(x-1.5+i*0.5,1.46,z+2.49,0.51,0.19,0.74,"fff4dd" if i%2 else palette[3])
func tree(g,x,z,k):
	g.disc(x-0.28,0.12,z-0.24,0.83*k,0.008,0.83*k,"60ab6b")
	g.box(x,0,z,0.29,1.41*k,0.29,"805049")
	g.disc(x,0.82*k,z,0.68*k,0.84*k,0.93*k,"289770",7)
	g.disc(x,1.66*k,z,0.93*k,0.87*k,0.34*k,palette[4] if district!=4 else "68bd6d",7)

func update(dt):
	clock+=dt
	shake=maxf(0,shake-dt)
	cam.h_offset=shake*sin(clock*113)
	var aspect=get_viewport().get_visible_rect().size.aspect()
	cam.size=lerpf(cam.size,maxf(zoom,zoom*aspect*(2.0 if sim.map.nodes.size()>1 else 1.45)),minf(1,dt*4))
	for v in sim.cars:
		if not v.model:
			v.model=MeshInstance3D.new()
			add_child(v.model)
		var key=v.kind*6+v.variant
		if not cache.has(key): cache[key]=Art.create(v.kind,v.variant,skin,mat)
		v.model.mesh=cache[key]
		v.model.visible=true
		v.model.position=v.pos+Vector3.UP*(0.05+sin(v.s*3)*v.speed*0.003)
		v.model.rotation.y=atan2(v.dir.x,v.dir.z)
	for w in walkers:
		var p=w[1].center+w[2]*(w[3]*(7.4+sin(clock*0.53+w[2])*3.3)+w[4]*3.4)
		if w[1].walk>0:
			p=w[1].center+w[2]*(w[3]*(4.6 if w[1].ring else 3.32)+w[4]*(w[1].walk*1.7-3.4))
		w[0].position=Vector3(p.x,0.09+absf(sin(clock*6))*0.08,p.y)


