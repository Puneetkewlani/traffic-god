extends RefCounted
var mesh=SurfaceTool.new()
func _init():
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
func quad(a,b,c,d,col):
	mesh.set_color(Color(col))
	mesh.set_normal((c-a).cross(b-a).normalized())
	for p in [a,b,c,a,c,d]: mesh.add_vertex(p)
func box(x,y,z,w,h,d,col):
	var p=Vector3(x-w/2.0,y,z-d/2.0)
	var r=Vector3(w,0,0)
	var u=Vector3(0,h,0)
	var f=Vector3(0,0,d)
	quad(p+u,p+r+u,p+r+u+f,p+u+f,col)
	quad(p,p+r,p+r+u,p+u,col)
	quad(p+f,p+f+u,p+r+f+u,p+r+f,col)
	quad(p,p+u,p+u+f,p+f,col)
	quad(p+r,p+r+f,p+r+f+u,p+r+u,col)
func disc(x,y,z,r,h,t,col,n=8):
	var p=Vector3(x,y,z)
	var q=p+Vector3.UP*h
	for i in n:
		var a=Vector3.RIGHT.rotated(Vector3.DOWN,TAU*i/n)
		var b=Vector3.RIGHT.rotated(Vector3.DOWN,TAU*(i+1)/n)
		quad(p+a*r,q+a*t,q+b*t,p+b*r,col)
		mesh.set_color(Color(col))
		mesh.set_normal(Vector3.UP)
		for v in [q,q+a*t,q+b*t]: mesh.add_vertex(v)
func finish(mat):
	mesh.set_material(mat)
	mesh.index()
	return mesh.commit()
