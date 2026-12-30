extends Node
var voices=[]
var library={}
var enabled=true
var haptic=true
var beat=0
var tick=0.0
var siren=0.0
var motor
func tone(freq,length,kind=0):
	var stream=AudioStreamWAV.new()
	stream.mix_rate=16000
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	var samples=PackedByteArray()
	var count=int(length*16000)
	samples.resize(count*2)
	for i in count:
		var t=i/16000.0
		var p=TAU*t*freq
		var a=sin(p)+0.23*sin(p*2)
		if kind==1: a=sin(p+sin(t*14)*23)
		if kind==2: a=sin(p)+sin(p*1.25)*0.6
		if kind==3: a=sin(p)+0.35*sin(p*3)+0.16*randf_range(-1,1)
		var env=minf(1,t*80)*pow(1.0-t/length,1.8) if kind!=3 else 1.0
		samples.encode_s16(i*2,int(a*14000*env))
	stream.data=samples
	if kind==3:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_end=count
	return stream
func _ready():
	for i in 10:
		var v=AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	motor=voices.pop_back()
	motor.stream=tone(70,0.4,3)
	motor.volume_db=-38
	library.click=tone(920,0.09)
	library.reward=tone(1175,0.36,2)
	library.horn=tone(338,0.51,2)
	library.crash=tone(93,0.53,1)
	library.siren=tone(670,1.3,1)
	for n in [196,247,294,370,392,494,440,330]: library[n]=tone(n,1.4)
func play(key,db=-12):
	if not enabled or DisplayServer.get_name()=="headless": return
	var v=voices.pop_front()
	voices.append(v)
	v.stream=library[key]
	v.volume_db=db
	v.play()
func buzz(duration=22):
	if haptic and OS.has_feature("mobile"): Input.vibrate_handheld(duration)
func update(dt,s,live):
	if not enabled or DisplayServer.get_name()=="headless":
		motor.stop()
		for voice in voices:
			if voice.playing: voice.stop()
		return
	tick-=dt
	siren-=dt
	if tick<=0:
		tick=0.53
		play([196,294,370,494,247,370,440,370,196,294,392,494,247,330,440,294][beat%16],-24)
		beat+=1
		if live and s.jam.value>18 and beat%6==0: play("horn",-19)
	if live:
		if not motor.playing: motor.play()
		motor.pitch_scale=0.9+sin(s.elapsed*2)*0.14+s.cars.size()*0.008
		if siren<=0 and s.cars.any(func(v):return v.emergency() and v.pos.length()<14):
			play("siren",-23)
			siren=3.2
	else: motor.stop()

