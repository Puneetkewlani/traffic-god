extends Control
const INK=Color("112039")
const PANEL=Color("203653")
const GOLD=Color("ffce48")
const MINT=Color("59f0ba")
const WHITE=Color("f6f9ff")
const SOFT=Color("b5c9df")
const RED=Color("ff5667")
var game
var origin=Vector2.ZERO
var font=ThemeDB.fallback_font
var bold=FontVariation.new()
var page=0
var pages=5
var tab=0
var buttons=[]
var note=""
var ttl=0.0
var sparks=[]
var next=0
var t=0.0
var header=""
var info=""
var boxes={}
var reveal=0.0
func initialize(g):
	game=g
	bold.base_font=font
	bold.variation_embolden=0.7
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(build)
	for i in 18: sparks.append([Vector2.ZERO,0,0.0])
func toast(s):
	note=s
	ttl=2.6
func burst(pos,n):
	sparks[next]=[pos,n,0.95]
	next=(next+1)%sparks.size()
func update(dt):
	t+=dt
	reveal=minf(1,reveal+dt*5)
	ttl-=dt
	for p in sparks: p[2]=maxf(0,p[2]-dt)
	queue_redraw()
func box(color,r=16):
	var key=[color,r]
	if not boxes.has(key):
		var b=StyleBoxFlat.new()
		b.bg_color=color
		b.set_corner_radius_all(r)
		boxes[key]=b
	return boxes[key]
func panel(x,y,w,h,color=INK,r=16):
	draw_style_box(box(color,r),Rect2(origin+Vector2(x,y),Vector2(w,h)))
func txt(s,x,y,sz=18,color=WHITE,heavy=false):
	var f=bold if heavy else font
	var p=(origin+Vector2(x,y)-Vector2(f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*0.5,0)).round()
	draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)
func button(caption,x,y,w,h,fn,color=PANEL,sz=19):
	var b=Button.new()
	add_child(b)
	b.text=caption
	b.position=origin+Vector2(x,y)
	b.size=Vector2(w,h)
	b.pivot_offset=b.size/2
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",bold)
	b.add_theme_font_size_override("font_size",sz)
	var fg=INK if color in [MINT,GOLD,WHITE] else WHITE
	for key in ["font_color","font_hover_color","font_pressed_color"]: b.add_theme_color_override(key,fg)
	b.add_theme_stylebox_override("normal",box(color))
	b.add_theme_stylebox_override("hover",box(color.lightened(0.07)))
	b.add_theme_stylebox_override("pressed",box(color.darkened(0.12)))
	b.button_down.connect(func():b.create_tween().tween_property(b,"scale",Vector2.ONE*0.94,0.06))
	b.button_up.connect(func():b.create_tween().tween_property(b,"scale",Vector2.ONE,0.09))
	b.pressed.connect(func():
		game.audio.play("click",-19)
		fn.call())
	buttons.append(b)
	return b
func go(s):
	return func():game.show_screen(s)
func row(s,y,fn,color=PANEL):
	return button(s,58,y,364,54,fn,color)
func build():
	if not game or not game.sim: return
	origin=((size-Vector2(480,900))*0.5).round()
	for b in buttons:
		b.hide()
		b.queue_free()
	buttons.clear()
	reveal=0
	header=game.screen
	info=""
	var d=game.d
	var ls=game.levels
	var m=game.mode
	var n=game.level
	var sc=game.sim.score
	var city_id=int(d.city)
	var coins=str(d.coins)+" coins"
	var restart=func():game.start(n,m)
	match header:
		"Splash": pass
		"Home":
			button("Settings",336,36,122,45,go("Settings"),INK,16)
			button("PLAY",82,563,316,75,func():
				if not d.tutorial: game.start(1,"Career",true)
				else: game.show_screen("Modes"),GOLD,33)
			for i in 6:
				var item=["Levels","Cities","Garage","Daily","Badges","Scores"][i]
				button(item,23+i%3*147,677+int(i/3.0)*63,140,54,go(item),INK,17)
			if game.daily:
				toast("Daily login   +25 coins")
				game.daily=false
		"Play":
			button("Ⅱ",404,32,54,50,go("Paused"),PANEL,23)
		"Paused":
			info="%s    /    %d points" % [m,sc.points]
			row("Resume",303,go("Play"),MINT)
			row("Restart",369,restart)
			row("How to play",435,go("Guide"))
			row("End shift",501,func():game.finish(m=="Zen"))
			row("Main menu",567,game.home)
		"Guide","Help":
			row("Back",694,go("Paused" if header=="Guide" else "Settings"),MINT)
		"Modes":
			info="Quick play in "+ls.CITIES[city_id]
			for i in 5:
				var entry=ls.MODES[i]
				var action=go("Levels") if i==0 else game.start.bind(1,entry)
				row(["Career","Endless  ·  Survival","Rush Hour  ·  120s","Disaster  ·  Chaos","Zen  ·  No losses"][i],291+72*i,action,GOLD if i==0 else PANEL)
		"Levels":
			pages=ceili(ls.stages.size()/10.0)
			page=clampi(page,0,pages-1)
			info="Levels %d – %d     /     %s"%[page*10+1,mini(page*10+10,ls.stages.size()),ls.CITIES[ls.stages[page*10].city]]
			for i in 10:
				var num=page*10+i+1
				if num>ls.stages.size(): break
				var locked=num>d.open
				var stars=int(d.stars.get(str(num),0))
				var label="%02d    %s"%[num,"Locked" if locked else ("★".repeat(stars) if stars else "Play")]
				var b=button(label,58+i%2*186,270+int(i/2.0)*64,178,54,game.start.bind(num,"Career"),GOLD if num==d.open else PANEL)
				b.disabled=locked
				if locked:
					b.add_theme_stylebox_override("disabled",box(Color("192d46")))
					b.add_theme_color_override("font_disabled_color",SOFT)
			button("Prev",58,610,117,50,func():page=(page+pages-1)%pages;build())
			button("Next",305,610,117,50,func():page=(page+1)%pages;build())
		"Cities":
			info="Choose a city for quick play"
			for i in 6:
				var id=i
				var unlock=[1,11,31,36,41,46][i]
				var locked=unlock>d.open
				row(ls.CITIES[i]+("   ·   Level "+str(unlock) if locked else ("   ✓" if city_id==i else "")),262+i*62,func():
					if unlock>game.d.open: toast("Complete more career levels")
					else:
						game.d.city=id
						game.save.write()
						game.load_map(true)
						build(),MINT if city_id==i else PANEL)
		"Garage":
			tab=clampi(tab,0,2)
			info=coins+"    /    Cosmetic upgrades"
			for i in 3:
				var id=i
				button(["Paint","Road","Signals"][i],58+i*124,285,116,51,func():tab=id;build(),MINT if tab==i else PANEL,16)
			for i in 4:
				var key=str(tab)+"-"+str(i)
				var id=i
				var label=[["Classic","Rose","Lagoon","Mango"],["Asphalt","Plum","Harbour","Clay"],["Round","Square","Diamond","Halo"]][tab][i]
				var price=0 if i==0 or key in d.owned else 75
				row(label+"    ·    "+("Equipped" if d.style[tab]==i else ("75 coins" if price else "Equip")),362+i*66,func():
					if game.d.coins<price: toast("Earn coins by clearing traffic")
					else:
						game.d.coins-=price
						if price: game.d.owned.append(key)
						game.d.style[tab]=id
						game.save.write()
						game.load_map(true)
						build(),GOLD if d.style[tab]==i else PANEL)
		"Daily":
			info="Daily login   +25 coins"
			row("Collected" if d.claimed else "Claim 60 coins",522,func():
				if not game.d.claimed and game.d.today>=game.save.target():
					game.d.coins+=60
					game.d.claimed=true
					game.save.write()
					build()
				else: toast("Already collected" if game.d.claimed else "Finish more shifts"),GOLD)
		"Badges":
			info="Each badge earns 30 coins"
		"Scores":
			tab=clampi(tab,0,4)
			info="Personal bests on this device"
			button("Prev",58,282,91,48,func():tab=(tab+4)%5;build(),PANEL,16)
			button("Next",331,282,91,48,func():tab=(tab+1)%5;build(),PANEL,16)
		"Settings":
			for i in 3:
				var key=["sound","haptic","lite"][i]
				row(["Sound","Vibration","Battery saver · 30 fps"][i]+("   ON" if d[key] else "   OFF"),269+68*i,func():
					game.d[key]=not game.d[key]
					game.settings()
					game.save.write()
					build(),MINT if d[key] else PANEL)
			row("Tutorial",480,game.start.bind(1,"Career",true))
			row("How to play",548,go("Help"))
		"Complete","Game over":
			info=("%s   /   %s"%[m,ls.CITIES[game.config.city]])
			if header=="Complete" and m=="Career" and n<ls.stages.size():
				row("Next level",518,game.start.bind(n+1,m),GOLD)
			row("Play again",585,restart,MINT)
			row("Main menu",652,game.home)
	if not header in ["Splash","Home","Play","Paused","Complete","Game over","Guide","Help"]:
		row("Back",688,game.home,INK)
func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if header=="Splash": game.show_screen("Home")
		elif header=="Play":
			var p=e.position-origin
			if p.y>=785 and p.y<877 and p.x>=12 and p.x<468:
				game.use(int((p.x-12)/76.0))
				return
			var nearest=null
			var dist=36.0
			for a in game.city.signals:
				var d=game.city.project(a[2]).distance_to(e.position)
				if d<dist:
					nearest=a
					dist=d
			if nearest: game.signal_tap(nearest[0],nearest[1])
func _draw():
	if not game or not game.city: return
	if header in ["Home","Splash"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.03,0.09,0.18,0.16))
		var y=175 if header=="Home" else 417
		y+=int(4*sin(t*2)+55*(1-reveal))
		for line in 2:
			var word=["TRAFFIC","GOD"][line]
			var sz=[76,104][line]
			var p=origin+Vector2(240-bold.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x/2,y+line*86)
			draw_string_outline(bold,p+Vector2(0,7),word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,17,INK)
			draw_string_outline(bold,p,word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,14,INK)
			draw_string(bold,p,word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,WHITE if not line else GOLD)
		if header=="Splash":
			panel(140,562,200,8,INK,4)
			panel(140,562,200*minf(game.intro/1.6,1),8,MINT,4)
		else:
			panel(20,36,253,45,INK)
			txt("%s   ·   %d XP"%[game.awards.rank_title(game.d),game.d.xp],105,64,14,WHITE,true)
			txt("● "+str(game.d.coins),229,64,16,GOLD,true)
			panel(82,571,316,75,INK,19)
			panel(111,814,258,36,INK)
			txt(game.levels.CITIES[game.d.city].to_upper()+"   /   LV "+str(game.d.open),240,838,14,MINT,true)
	elif header=="Play": hud()
	else:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.03,0.07,0.13,0.55))
		panel(31,128,418,650,INK,30)
		txt(header.to_upper(),240,199,35,GOLD,true)
		txt(info,240,237,17,SOFT)
		details()
	if ttl>0 and header!="Splash":
		var y=718 if header=="Play" else 91
		panel(41,y,398,43,INK)
		txt(note,240,y+28,16,GOLD,true)
func details():
	var d=game.d
	match header:
		"Levels": txt("%d / %d"%[page+1,pages],240,642,18,WHITE,true)
		"Daily":
			txt("Clear %d vehicles today"%game.save.target(),240,359,23,WHITE,true)
			txt("%d / %d"%[d.today,game.save.target()],240,443,32,MINT,true)
		"Badges":
			for i in 5:
				var s=game.awards.TITLES[i]
				txt(("★  " if s in d.badges else "")+s,240,302+73*i,20,MINT if s in d.badges else WHITE,true)
				txt(game.awards.DESCRIPTIONS[i],240,328+73*i,16,SOFT)
		"Scores":
			txt(game.levels.MODES[tab],240,313,19,MINT,true)
			var list=d.scores.get(game.levels.MODES[tab],[])
			for i in 5:
				txt("#%d"%(i+1),117,396+54*i,18,SOFT)
				txt(str(int(list[i])) if list.size()>i else "—",312,396+54*i,23,GOLD if i==0 else WHITE,true)
		"Complete","Game over":
			var sc=game.sim.score
			txt(str(sc.points),240,327,52,WHITE,true)
			txt("★".repeat(game.stars) if game.stars else "%ds shift"%game.seconds,240,380,30,GOLD,true)
			txt("%d cleared   /   +%d coins"%[sc.count,game.earned],240,426,21,MINT,true)
			txt("Peak congestion  %d%%"%game.sim.jam.peak,240,464,17,SOFT)
		"Help","Guide":
			var lines=["Tap a light to switch its street.","Wait for red before opening the other.","Both green can cause crashes.","Clear both streets cleanly for +50.","3 stars: keep 3 lives and jam below 45%.","Give sirens priority. Watch for red !","Each power has two uses per shift."]
			for i in lines.size(): txt(lines[i],240,247+i*32,16,WHITE)
			for i in 6: txt(game.levels.POWERS[i]+"   ·   "+game.levels.DETAILS[i],240,500+29*i,16,MINT,true)
func hud():
	var s=game.sim
	var c=game.city
	var sc=s.score
	if c.night:
		for lamp in c.lamps: glow(c.project(lamp),14)
	if s.rain:
		for i in 70:
			var p=Vector2(fposmod(i*81-t*80,size.x),fposmod(i*43+t*430,size.y))
			draw_line(p,p+Vector2(-2,10),Color(0.7,0.88,1,0.58),1.5)
	if game.events.festival>0:
		for i in 55:
			draw_circle(Vector2(fposmod(i*67+sin(t+i)*15,size.x),fposmod(i*71+t*70,size.y)),3,[GOLD,RED,MINT][i%3])
	for v in s.cars:
		var p=c.project(v.pos+Vector3.UP*1.45)
		if c.night and p.y>0 and p.y<size.y:
			glow(c.project(v.pos+v.dir*(v.size*0.5+0.25)),8)
		if v.broken>0 or v.wait>v.TYPES[v.kind][4]*0.8 or v.emergency() or v.risky:
			draw_circle(p,10,RED if not v.emergency() or sin(t*13)>0 else Color("288eff"))
			txt("×" if v.broken>0 else ("+" if v.emergency() else "!"),p.x-origin.x,p.y-origin.y+5,15,WHITE,true)
	for a in c.signals:
		var j=a[0]
		var axis=a[1]
		var l=j.lights[axis]
		var p=c.project(a[2])
		var col=[RED,MINT,GOLD][l.state]
		var radius=20.0+maxf(0,0.26-l.age)*12
		var style=game.d.style[2]
		if game.tutorial and axis==game.tutorial-1:
			draw_circle(p,32+sin(6*t)*3,GOLD,false,3,true)
		draw_circle(p+Vector2(0,3),radius+3,Color(0.04,0.08,0.15,0.5),true,-1,true)
		draw_circle(p,radius+2,WHITE,true,-1,true)
		draw_circle(p,radius,INK,true,-1,true)
		if style==1: draw_rect(Rect2(p-Vector2.ONE*13,Vector2.ONE*26),col)
		elif style==2: draw_colored_polygon(PackedVector2Array([p+Vector2.UP*18,p+Vector2.RIGHT*18,p+Vector2.DOWN*18,p+Vector2.LEFT*18]),col)
		else: draw_circle(p,radius-5,col,true,-1,true)
		if style==3: draw_circle(p,radius+6,col,false,2,true)
		var blocked=l.fault>0 or j.block[axis]>0 or j.walk>0
		if blocked: txt("!" if l.fault>0 else ("P" if j.walk>0 else "×"),p.x-origin.x,p.y-origin.y+7,20,INK,true)
		elif l.state==0: draw_line(p-Vector2(8,0),p+Vector2(8,0),INK,4)
		elif l.state==2: draw_circle(p,4,INK)
		else:
			var direction=(c.project(a[2]+(Vector3.RIGHT if axis==0 else Vector3.BACK))-p).normalized()*a[3]
			draw_line(p-direction*9,p+direction*8,INK,3,true)
			for side in [-1,1]: draw_line(p+direction*8,p+direction.orthogonal()*side*7,INK,3,true)
	for particle in sparks:
		if particle[2]<=0: continue
		var p=particle[0]-origin
		var n=particle[1]
		var f=1-particle[2]
		var col=Color(GOLD if n else RED,1-f)
		txt("+"+str(n) if n else "CRASH",p.x,p.y-f*62,23,col,true)
		for i in 8: draw_circle(p+origin+Vector2.RIGHT.rotated(i*PI/4)*f*44,4*(1-f),col)
	panel(12,18,456,112,INK,22)
	txt(str(sc.points),76,60,27,WHITE,true)
	txt("×%d COMBO"%sc.combo,76,83,13,GOLD,true)
	var title="LV %02d   %d/%d"%[game.level,sc.count,game.config.goal] if game.mode=="Career" else game.mode.to_upper()
	txt(title,231,53,17,MINT,true)
	var seconds=ceili(120-game.seconds) if game.mode=="Rush Hour" else int(game.seconds)
	txt("%02d:%02d"%[int(seconds/60.0),seconds%60],231,80,20,WHITE,true)
	txt("∞" if game.mode=="Zen" else "♥".repeat(maxi(0,sc.lives)),357,66,21,RED,true)
	txt("JAM",46,113,12,SOFT,true)
	panel(75,102,320,10,PANEL,5)
	if s.jam.value>0: panel(75,102,3.2*s.jam.value,10,RED if s.jam.value>70 else GOLD,5)
	txt("%d%%"%s.jam.value,430,113,13,WHITE,true)
	if game.tutorial:
		panel(25,149,430,80,INK)
		txt("Tap a green arrow" if game.tutorial==1 else "Now tap a red signal",240,180,21,GOLD,true)
		txt("Both directions change together" if game.tutorial==1 else "Let yellow clear before switching streets",240,208,16,WHITE)
	elif s.map.nodes.any(func(j):return j.lights[0].state==1 and j.lights[1].state==1):
		panel(89,146,302,39,INK)
		txt("Both streets green!",240,172,17,RED,true)
	panel(9,782,462,98,INK,22)
	for i in 6:
		var x=50+76*i
		var power=game.powers
		var active=power.active[i]>0
		var ready=power.cooldown[i]<=0 and power.charges[i]>0
		var color=MINT if active else (WHITE if ready else SOFT)
		panel(x-34,790,68,82,PANEL,14)
		txt(["❄","½","A","T","+","♡"][i],x,821,23,color,true)
		txt(game.levels.POWERS[i],x,842,13,color,true)
		var counter="×"+str(power.charges[i])
		if active or (power.cooldown[i]>0 and power.charges[i]>0): counter=str(ceili(power.active[i] if active else power.cooldown[i]))+"s"
		txt(counter,x,862,13,GOLD if ready else color,true)
func glow(p,r):
	draw_circle(p,r*1.6,Color(1,0.82,0.35,0.14))
	draw_circle(p,r,Color(1,0.87,0.45,0.26))
	draw_circle(p,r*0.34,Color("fff7b4"))

