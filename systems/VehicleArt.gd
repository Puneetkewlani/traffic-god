extends RefCounted
const Geo=preload("res://systems/Geometry.gd")
const Types=preload("res://systems/VehicleController.gd").TYPES
const paints=["ff574d","ffc335","42cbdf","795fe5","f5f1de","35ce97"]
static func create(k,variation,skin,mat):
	var g=Geo.new()
	var length=Types[k][0]
	var color=paints[variation]
	if skin>0: color=["","ff799d","44eee1","ffae27"][skin]
	var width=1.13
	if k in [4,5,8]: width=1.35
	if k==3: width=0.46
	if k==9: width=0.89
	if k in [6,7]: color="f7faf7"
	if k==8: color="ee3844"
	if k==9: color="ffbc20"
	if k==11: color="4ddfd3"
	g.box(0,0.15,0,width,0.44,length,color)
	g.box(0,0.11,0,width*0.93,0.12,length+0.01,"273245")
	var high=k in [4,5,6,8,10]
	var roof=1.21 if high else (1.02 if k in [2,9] else 0.89)
	var cabin=length*(0.84 if high else 0.58)
	var back=-length*0.06
	g.box(0,0.59,back,width*0.94,roof-0.59,cabin,"203958")
	g.box(0,roof,back,width*0.96,0.1,cabin*0.93,color)
	for side in [-1,1]:
		for end in [-1,1]:
			g.box(side*width*0.46,0,end*length*0.31,0.16,0.39,0.44,"19283f")
			g.box(side*width*0.55,0.11,end*length*0.31,0.02,0.16,0.19,"acbbcb")
		g.box(side*width*0.31,0.33,length/2,0.21,0.13,0.04,"fff5ab")
		g.box(side*width*0.31,0.33,-length/2,0.2,0.14,0.04,"ff333c")
		for i in (5 if k==4 else 1):
			g.box(side*width*0.47,0.59,back+i*0.62-(1.24 if k==4 else 0.0),0.05,roof-0.59,0.075,color)
	if k in [5,6,8,10]:
		g.box(0,0.55,-length*0.16,width+0.02,1.02,length*0.68,"dedfe4" if k==5 else color)
	if k in [6,7,8]:
		g.box(-0.22,roof+0.11,length*0.29,0.44,0.17,0.19,"ff2333")
		g.box(0.22,roof+0.11,length*0.29,0.44,0.17,0.19,"247aff")
	if k==6:
		g.box(0,1.58,-0.46,0.86,0.04,0.27,"f43840")
		g.box(0,1.58,-0.46,0.27,0.04,0.86,"f43840")
	if k==7: g.box(0,0.34,-0.13,width+0.04,0.26,1.3,"234575")
	if k==8:
		for side in [-1,1]: g.box(side*0.24,1.58,-0.5,0.12,0.09,2.3,"eeeeee")
		for i in 6: g.box(0,1.58,-1.45+i*0.38,0.52,0.09,0.07,"e4e8ef")
	if k==3: g.disc(0,1.0,0,0.26,0.31,0.18,"ffefcc")
	if k==9: g.box(0,0.31,0,width+0.03,0.27,length,"17824c")
	return g.finish(mat)
