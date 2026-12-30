extends RefCounted
var lanes=[]
var nodes=[]
const Junction=preload("res://systems/IntersectionManager.gd")
class Lane:
	var axis:int
	var stops=[]
	var cars=[]
	var curve=Curve3D.new()
	var length=0.0
	func point(p):
		curve.add_point(Vector3(p.x,0,p.y))
		length=curve.get_baked_length()
	func pos(s):
		return curve.sample_baked(clampf(s,0,length))

func _init(count,ring):
	for n in count:
		nodes.append(Junction.new((n-(count-1)*0.5)*15,ring and n==count/2))
	for a in 2:
		for sign_dir in [-1,1]:
			var d=Vector2.RIGHT*sign_dir if a==0 else Vector2.DOWN*sign_dir
			var side=d.orthogonal()
			var order=nodes.duplicate()
			if sign_dir<0: order.reverse()
			for j in order:
				if a==1 and j!=order.front(): continue
				var l=Lane.new()
				l.axis=a
				l.point(j.center-d*32+side*1.28)
				for k in ([j] if a==0 else order):
					var edge=5.1 if k.ring else 3.8
					l.point(k.center-d*edge+side*1.28)
					var start=l.length
					if k.ring:
						for m in 25:
							var angle=lerpf(0.59,PI-0.59,m/24.0)
							l.point(k.center+(-d*cos(angle)+side*sin(angle))*3.38)
					l.point(k.center+d*edge+side*1.28)
					l.stops.append({"j":k,"start":start,"end":l.length})
				l.point((j if a==0 else order.back()).center+d*32+side*1.28)
				lanes.append(l)

