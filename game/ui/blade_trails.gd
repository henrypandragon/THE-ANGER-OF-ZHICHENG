extends "res://ui/ink.gd"

# All curves use the attacker's local axes (+X toward the target). Every
# layer is submitted through the same transform as the fighter's weapon hand.
const BLOOD:=Color("d9183d")
const COPPER:=Color("ff9150")
const CORE:=Color("fff9d7")
const ICE:=Color("a2f6ff")
const AZURE:=Color("1265e2")

func lance(p:Vector2,v:Vector2,width:float,c:Color)->void:
	if width<0.12 or v.length_squared()<1: return
	var n:=v.normalized().orthogonal()*width
	poly([p+n,p+v,p-n],c)

func glint(center:Vector2,size:float,tilt:float,hot:Color,a:float)->void:
	if a<0.02: return
	draw_circle(center,size*0.34,Color(hot,a*0.15))
	draw_circle(center,size*0.15,Color(CORE,a*0.7))
	for i in 4:
		var ray:=Vector2.from_angle(tilt+i*PI*0.5)*size*(1.0 if i%2==0 else 0.57)
		lance(center,ray,size*0.118,Color(hot,a*0.6))
		lance(center,ray*0.86,size*0.050,Color(CORE,a))

func blade_strip(path:PackedVector2Array,normals:PackedVector2Array,colors:PackedColorArray,offset:float,width:float,opacity:float)->void:
	var points:=PackedVector2Array()
	var indices:=PackedInt32Array()
	var shades:=PackedColorArray()
	for i in path.size():
		var edge:=path[i]+normals[i]*offset
		points.append(edge)
		points.append(edge+normals[i]*width)
		var ink:=colors[i]
		shades.append(Color(ink,ink.a*opacity))
		shades.append(Color(ink,ink.a*opacity*0.32))
		if i:
			var b:=i*2
			indices.append_array(PackedInt32Array([b-2,b-1,b,b-1,b+1,b]))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,points,shades)

# At contact the leading edge is white-gold, the back of the saber stroke
# breaks up into crimson shavings. The two ellipses can move independently.
func crescent(center:Vector2,radii:Vector2,rotation:float,angle:float,sweep:float,age:float,wide:float,warm:bool,alpha:=1.0)->void:
	if age<0 or age>=1: return
	var arc_start:=angle+sweep*0.77*pow(age,1.4)
	var arc_end:=angle+sweep*(0.32+0.68*(1.0-pow(maxf(0,1.0-age*2.8),3.0)))+sweep*0.11*age
	var ink:=BLOOD if warm else AZURE
	var gold:=CORE if warm else ICE
	var fade:=alpha*(1.0-smoothstep(0.37,1.0,age))
	var path:=PackedVector2Array()
	var normals:=PackedVector2Array()
	var film:=PackedColorArray()
	var flare:=PackedColorArray()
	var edge:=PackedColorArray()
	var taper:float=wide*(1.0-0.76*age)
	for j in 49:
		var u:=j/48.0
		var p:=Vector2.from_angle(lerpf(arc_start,arc_end,u))
		var point:=(p*radii).rotated(rotation)
		var normal:=Vector2(p.x*radii.y,p.y*radii.x).normalized().rotated(rotation)
		var k:=pow(maxf(0,sin(PI*u)),0.72)*(0.66+0.56*u)
		var flame:=clampf(1.55-2.7*age+0.91*(u-0.5),0,1) if warm else clampf(1.15-1.7*age+0.66*(u-0.5),0,1)
		path.append(center+point)
		normals.append(normal*taper*k)
		film.append(Color(ink,fade*k))
		flare.append(Color(ink.lerp(Color("ffcd49") if warm else ICE,flame),fade*sqrt(k)))
		edge.append(Color(ink.lerp(gold,clampf(flame*1.38,0,1)),fade*(0.38+0.61*k)))
	blade_strip(path,normals,film,0.09,0.68,0.31)
	blade_strip(path,normals,film,0.08,-1.6,0.84)
	blade_strip(path,normals,flare,0.07,-1.0,1.0)
	blade_strip(path,normals,edge,0.022,-0.52,1.0)
	blade_strip(path,normals,edge,0.01,-0.14,1.0)
	if warm:
		blade_strip(path,normals,edge,-0.14,-0.38,0.92)
		blade_strip(path,normals,film,-0.9,-0.53,0.31)
		for i in range(4,46,2):
			var r:Vector2=normals[i]
			var d:Vector2=(path[i+1]-path[i-1]).normalized()
			var p:Vector2=path[i]
			var c:=Color("731329",0.68*fade)
			draw_polyline(PackedVector2Array([p-r*0.38,p-r*0.73-d*5,p-r*0.91-d*2]),c,2.0,true)
			if i%4==0:
				var q:=p-r*(1.0+age*0.66)-d*age*32
				var tip:=q+d*(11+i%7)+r*0.14
				poly([q,tip,q-d*6-r*0.12,q-d*13-r*0.04],Color(BLOOD,fade*0.76))
	draw_polyline_colors(path,edge,2.4,true)
	for i in range(5,44,3):
		var v:Vector2=normals[i]
		var p:Vector2=path[i]
		var along:Vector2=(path[i+1]-path[i-1]).normalized()
		if warm:
			var color:=Color("601329",fade*0.4)
			draw_line(p-v*0.26,p-v*0.77-along*8,color,1.6,true)
			draw_line(p-v*0.77-along*8,p-v*0.99-along*5,color,1.2,true)
		var shard:=p+v*(0.14+age*0.68+(i%5)*0.12)
		lance(shard,along*(10+i%9+9*age)+v*0.16,(1+i%4)*fade,Color(gold if i%2 else ink,fade*0.86))
		if i%4==0 and age<0.66:
			glint(shard,13+i%11,0.52+i,ink,fade*(1-age))
	for k in [1.08,1.13,0.81]:
		var fine:=PackedVector2Array()
		for i in range(33):
			var step:float=arc_start+(arc_end-arc_start)*(i/40.0)+k*0.26*signf(sweep)
			fine.append(center+(Vector2.from_angle(step)*radii*k).rotated(rotation))
		draw_polyline(fine,Color(ink,fade*0.63),1.1,true)

func piercing(start:Vector2,end:Vector2,age:float,warm:bool,weight:=1.0)->void:
	if age<0 or age>=1: return
	var hue:=BLOOD if warm else AZURE
	var tip:=CORE if warm else ICE
	var a:=1.0-age*age
	var delta:=end-start
	var main:=delta.normalized()
	var normal:=main.orthogonal()
	var p:=start+delta*age*0.37
	var q:=start+delta*(0.79+0.21*minf(1,age*4))
	var blade:=q-p
	lance(p,blade,19*weight,Color(hue,0.38*a))
	lance(p,blade,8*weight,Color(hue,a))
	lance(p,blade,3.4*weight,Color(tip,a))
	draw_line(p,q,Color(tip,a),1.7,true)
	for i in 9:
		var point:=p+blade*((i*7)%10)*0.091+normal*(i-4)*8*weight
		lance(point,main*(63+i*6),1.3,Color(hue if i%2 else tip,a*0.77))
	glint(q,53*weight*a,0.18,hue,a)
	var origin:=p+blade*0.37
	var hoop:=PackedVector2Array()
	for i in 43:
		hoop.append(origin+Vector2(cos(i*TAU/42)*14,sin(i*TAU/42)*55).rotated(0.16)*weight*(age+0.55))
	draw_polyline(hoop,Color(COPPER if warm else ICE,a*0.8),2,true)

func sword_arc(kind:String,progress:float,warm:bool,reach:float,strong:=false)->void:
	var r:=minf(reach+26,265)
	var width:=53.0 if strong else (35.0 if warm else 25.0)
	var origin:=Vector2(21,-122)
	match kind:
		"orbit":
			crescent(origin,Vector2(r,114),-0.26,3.15,-5.9,progress,48,warm)
			crescent(origin,Vector2(r*0.91,117),0.51,-3.03,4.8,progress-0.08,28,warm)
		"low":
			crescent(Vector2(10,-53),Vector2(r,44),0.01,2.9,-3.58,progress,width,warm)
		"reverse","rise":
			crescent(origin,Vector2(r,172),-0.49,1.30,-3.06,progress,width,warm)
		"cross","break":
			crescent(origin,Vector2(r,162),-0.52,-1.42,3.37,progress,width,warm)
			crescent(origin,Vector2(r*0.96,164),0.74,1.21,-3.6,progress-0.10,width*0.78,warm)
		"air","slam":
			crescent(Vector2(18,-55),Vector2(r,152),0.67,-2.15,3.47,progress,width,warm)
		"stab":
			piercing(Vector2(52,-119),Vector2(reach+37,-139),progress,warm)
		_:
			crescent(origin,Vector2(r,151),0.33,-2.12,2.97,progress,width,warm)

func ground_sparks(pos:Vector2,dir:int,t:float,hot:=false)->void:
	var c:=Color("ffa648") if hot else Color("e8d6bf")
	for i in 10:
		var k:=t*(1.0+i%3*0.20)
		if k>=1.0: continue
		var side:=dir if dir!=0 else (-1 if i%2 else 1)
		var p:=pos+Vector2(-side*(26+k*(70+i*11)), -4-sin(PI*k)*(6+i%5*8))
		lance(p,Vector2(-side*(18+i*5),-7+i*0.4),1.0+3*(1-k),Color(c,0.55*(1-k)))
		if i%3==0: draw_circle(p,5+12*k,Color(c,0.18*(1-k)),12)
