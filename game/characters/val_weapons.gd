extends RefCounted

# Coordinates here are for an actor facing LEFT. Mirroring the complete
# mesh, including the flat of each blade, keeps the grip and the ridges locked.
const HEIGHT:=472.0
const SABER:=HEIGHT*0.68
const RAPIER:=HEIGHT*0.65
const INK:=Color("180f15")
const DARK:=Color("4e3430")
const BRONZE:=Color("9f6d39")
const GOLD:=Color("dcb674")
const IVORY:=Color("fff0b7")
const WHITE:=Color("fffbd9")
const LEATHER:=Color("33191d")
static var cache:={}
static var outlines:={}
var vertices:=PackedVector2Array()
var colors:=PackedColorArray()
var indices:=PackedInt32Array()
var body_ratio:=1.0

func tri(a:Vector2,b:Vector2,c:Vector2,col:Color)->void:
	var i:=vertices.size()
	vertices.append(a)
	vertices.append(b)
	vertices.append(c)
	colors.append(col)
	colors.append(col)
	colors.append(col)
	indices.append_array(PackedInt32Array([i,i+1,i+2]))

func quad(a:Vector2,b:Vector2,c:Vector2,d:Vector2,col:Color)->void:
	var i:=vertices.size()
	vertices.append_array(PackedVector2Array([a,b,c,d]))
	colors.append_array(PackedColorArray([col,col,col,col]))
	indices.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))

func stroke(a:Vector2,b:Vector2,w:float,col:Color)->void:
	var n:=(b-a).orthogonal().normalized()*(w/2.0)
	quad(a+n,b+n,b-n,a-n,col)

func grip(h:Vector2,d:Vector2,saber:bool,full:bool)->void:
	var n:=d.orthogonal()
	# h is the guard. Keep the wrapped grip behind the closed fingers.
	var hand:=h-d*(29 if saber else 52)
	if full or not saber:
		var end:=hand-d*(58 if saber else 19)
		stroke(end,h,14,INK)
		stroke(end+d*3,h,9,LEATHER)
		for i in (6 if saber else 1):
			var p:=end+d*(6+i*7)
			stroke(p-n*4,p+d*5+n*4,1.7,Color("985343"))
		stroke(end-n*7,end+n*7,6,INK)
		stroke(end-n*5,end+n*5,3,GOLD)
		# Four folds of the black glove wrap OVER the tang.
		stroke(hand-d*15,hand+d*15,27,INK)
		for i in 4:
			var knuckle:=hand+d*(i*7-10)
			stroke(knuckle-n*10,knuckle+n*8+d*2,5.6,Color("30272b"))
			stroke(knuckle+n*3,knuckle+n*8+d*2,2.4,Color("665756"))
		stroke(hand+d*11-n*8,hand-d*4-n*12,8,INK)
		stroke(hand+d*11-n*8,hand-d*4-n*12,3,Color("504047"))
	if saber:
		stroke(h-n*21,h+n*21,12,INK)
		stroke(h-n*18,h+n*18,7,BRONZE)
		stroke(h-n*17+d,h+n*17+d,3.5,IVORY)
		stroke(h-d*9,h-d*5,15,GOLD)
		return
	# Revolver: squared D guard, fluted brass cylinder, pointed crosspiece.
	var hinge:=h-d*13
	var rail:=hinge-n*21
	stroke(hinge,rail,9,INK)
	stroke(rail,h-d*65-n*21,9,INK)
	stroke(h-d*65-n*21,h-d*70-n*7,9,INK)
	stroke(hinge,rail,4,LEATHER)
	stroke(rail,h-d*65-n*21,5,Color("8a4441"))
	stroke(h-d*65-n*21,h-d*70-n*7,4,BRONZE)
	stroke(h-d*36,h,34,INK)
	stroke(h-d*32,h-d*5,27,BRONZE)
	for i in [-9,0,9]:
		stroke(h-d*30+n*i,h-d*8+n*i,5.5,DARK)
		stroke(h-d*30+n*(i+3),h-d*8+n*(i+3),2,IVORY)
	stroke(h-d*31-n*12,h-d*31+n*12,2.5,GOLD)
	stroke(h-n*27,h+n*27,11,INK)
	stroke(h-n*27,h+n*27,6,GOLD)
	stroke(h-n*27,h+n*27,2,DARK)
	for sign_y in [-1,1]:
		var p:Vector2=h+n*sign_y*27
		quad(p-d*9,p+n*11,p+d*9,p-n*11,INK)
		quad(p-d*5,p+n*7,p+d*5,p-n*7,GOLD)
		tri(p-n*4,p+d*4,p+n*4,IVORY)

func blade(h:Vector2,axis:Vector2,sag:float,saber:bool,full:bool)->void:
	var d:=axis.normalized()
	var normal:=Vector2(-d.y,d.x)
	var length:=SABER if saber else RAPIER
	var w:=7.4 if saber else 5.4
	var divs:=23 if saber else 19
	# Blade length is measured from the crosspiece, independent of pose.
	# A curved edge uses a fixed chord, with a small variable sagitta.
	var original:=length
	var bend:=sag if saber else 0.0
	var prev:=h
	var prev_n:=normal
	var prev_w:=w
	for i in range(1,divs+1):
		var t:=float(i)/divs
		var u:=t*length/original
		var displacement:float=4*bend*(u*(1-u) if u<=1 else 1-u)
		var p:=h+d*(length*t)+normal*displacement
		var tangent:Vector2=(p-prev).normalized()
		var n:=Vector2(-tangent.y,tangent.x)
		var width:=w*(1.0-(0.19 if saber else 0.57)*t)
		if i==divs: width=0.0
		var x:=n*width
		var y:=prev_n*prev_w
		quad(prev-y-n*0.7,p-x,p+x,prev+y+n*0.7,INK)
		quad(prev-y*0.68,p-x*0.68,p+x*0.68,prev+y*0.68,BRONZE)
		quad(prev-y*0.39,p-x*0.39,p+x*0.42,prev+y*0.42,GOLD)
		quad(prev+y*0.04,p+x*0.04,p+x*0.67,prev+y*0.67,IVORY)
		quad(prev-y*0.58,p-x*0.58,p-x*0.4,prev-y*0.4,WHITE)
		if i<divs:
			# Oblique cuts repeat along the spine and change angle with the saber.
			var v:=minf(6,width)
			stroke(p-tangent*v-x*0.71,p+tangent*1.2+x*0.68,2.2 if saber else 1.8,DARK)
			stroke(p-tangent*(v-2.0)-x*0.7,p+tangent*3+x*0.55,1.4,WHITE)
		prev=p
		prev_n=n
		prev_w=width
	grip(h,(d+normal*(4*bend/original)).normalized(),saber,full)

func from_fists(cel:Array)->void:
	var sockets:Array=cel[5]
	for j in [4,0]:
		if j>=sockets.size() or sockets[j]==0: continue
		var fist:Vector2=(Vector2(sockets[j],sockets[j+1])-cel[2])*float(cel[3])*body_ratio
		var axis:=Vector2.from_angle(deg_to_rad(sockets[j+2]))
		var sag:=float(sockets[3]) if j==0 else 0.0
		var tangent:=axis.rotated(atan(4.0*sag/SABER))
		blade(fist+tangent*(29 if j==0 else 52),axis,sag,j==0,true)

static func render(surface:CanvasItem,actor:Dictionary,index:int,at:Vector2,scale:float,face:int,tint:Color)->void:
	if not cache.has(index):
		var mesh=actor.weapon_layer.new()
		mesh.body_ratio=actor.body_ratios[index]
		var cel:Array=actor.cels[index]
		if cel.size()>5: mesh.from_fists(cel)
		else: mesh.from_art(index)
		cache[index]=mesh
	var data=cache[index]
	if data.vertices.is_empty(): return
	var matrix:=Transform2D(Vector2(-face*scale,0),Vector2(0,scale),at)
	var shades:PackedColorArray=data.colors
	if tint!=Color.WHITE:
		shades=shades.duplicate()
		for i in shades.size(): shades[i]=shades[i]*tint
	RenderingServer.canvas_item_add_triangle_array(surface.get_canvas_item(),data.indices,matrix*data.vertices,shades)

# Left-facing guard, painted tip and mid-blade deflection, in the same
# units as the feet. New sheets use explicit fist sockets instead.
const PATHS={
	13:[[119,-425,416,-397,-9]],
	14:[[-194,-372,-425,-450,9]],
	15:[[-228,-191,-453,-81,13]],
	16:[[-287,-69,-512,-3,-6]],
	17:[[159,-172,431,-19,9]],
	18:[[-106,-44,-387,-6,-9]],
	19:[[-203,-128,-462,-50,-12]],
	20:[[-128,-206,-425,-197,16]],
	21:[[-250,-253,-491,-291,-9]],
	22:[[-84,-344,-291,-450,6]],
	23:[[91,-431,328,-416,-16]],
	24:[[-53,-241,-187,-444,-16],[69,-262,219,-437,0]],
	25:[[-178,-341,-369,-425,6],[188,-212,384,-131,0]],
	26:[[-281,-262,-462,-384,-16],[-237,-153,-459,-34,0]],
	27:[[-244,-269,-416,-72,9],[-237,-181,-416,-353,0]],
	28:[[-178,-250,-403,-391,-19],[-194,-137,-428,-19,0]],
	29:[[-172,-247,-378,-372,-12],[184,-228,403,-300,0]],
	30:[[75,-375,-172,-462,16],[-81,-369,84,-466,0]],
	31:[[-194,-212,-397,-237,-9],[219,-312,403,-419,0]],
	32:[[-159,-81,-375,63,-12],[169,-234,347,-225,0]],
	33:[[-197,-166,-378,-6,-6],[184,-184,366,-50,0]],
	34:[[-6,-191,256,-22,13],[147,-153,356,-16,0]],
	35:[[-91,-434,209,-366,-19],[106,-212,341,-122,0]],
	36:[[-244,-191,-428,-41,9],[172,-312,363,-400,0]],
	37:[[-225,-56,-447,-6,-6],[125,-234,341,-294,0]],
	38:[[84,-206,328,-187,9],[159,-141,353,-122,0]],
	39:[[-175,-241,-397,-203,-3],[209,-241,409,-191,0]],
	40:[[-159,-366,-303,-453,9],[169,-203,341,-122,0]],
	41:[[-94,-381,-78,-537,-6],[91,-216,291,-72,0]],
	42:[[-181,-366,-362,-481,22],[138,-366,309,-475,0]],
	43:[[-250,-272,-459,-87,9],[-234,-203,-444,-387,-15]],
	44:[[-156,-203,-391,-200,0],[-109,-166,-362,-166,0]],
	45:[[78,-212,288,-278,16],[-306,-209,-487,-209,0]],
	46:[[22,-312,253,-434,-16],[166,-197,369,-50,0]],
	47:[[-216,-162,-447,-172,-12],[131,-334,350,-431,0]],
	48:[[78,-303,278,-381,-12],[78,-147,353,-125,0]],
	49:[[128,-191,344,-62,9],[-206,-322,-466,-322,0]],
	58:[[131,-156,234,-50,-9],[-122,-278,-250,-403,0]],
	59:[[141,-159,269,-53,-12],[-141,-253,-359,-253,0]],
	60:[[131,-162,278,-59,-12],[-206,-241,-431,-241,0]],
	61:[[-47,-166,-203,-59,13],[-94,-300,-219,-416,0]],
	62:[[-84,-328,125,-362,-12]],
	63:[[-56,-437,153,-472,-16]],
	64:[[-75,-462,128,-487,-12]],
	65:[[-72,-359,134,-381,-19]],
	66:[[-50,-466,131,-500,-9]],
	67:[[-81,-341,97,-381,-16]],
}

func from_art(index:int)->void:
	var paths:Array=PATHS.get(index,[])
	for j in paths.size():
		var path:Array=paths[j]
		var h:=Vector2(path[0],path[1])
		var end:=Vector2(path[2],path[3])
		var d:=(end-h).normalized()
		h*=body_ratio
		if j==1: h+=d*17
		# Only level the resting off-hand blade while firing. A live
		# follow-through keeps the wrist angle even below the foot plane.
		var reach:=SABER if j==0 else RAPIER
		if h.y+d.y*reach>0 and (index in [58,59,60,61] or (index==34 and j==1)):
			d.y=clampf((-h.y-4)/reach,0,1)
			d.x=signf(d.x)*sqrt(1-d.y*d.y)
		blade(h,d,clampf(path[4],-18,18),j==0,false)

# The first sheets have baked-on blades. Clip the old steel out of the
# textured polygon from guard to sheet edge, keeping the character layer.
# This is calculated once per cel, shared by ghosts and both orientations.
static func draw_body(surface:CanvasItem,index:int,cel:Array,at:Vector2,scale:float,face:int,tint:Color)->bool:
	if not PATHS.has(index): return false
	if not outlines.has(index):
		var r:Rect2=cel[1]
		var start:Vector2=(r.position-cel[2])*cel[3]
		var extent:Vector2=r.size*cel[3]
		var bits:Array=[PackedVector2Array([start,start+Vector2(extent.x,0),start+extent,start+Vector2(0,extent.y)])]
		for path in PATHS[index]:
			var h:=Vector2(path[0],path[1])
			var tip:=Vector2(path[2],path[3])
			var d:=(tip-h).normalized()
			var n:=Vector2(-d.y,d.x)
			var strip:=PackedVector2Array()
			for k in [1,-1]:
				var edge:=PackedVector2Array()
				for i in 9:
					var u:=i/8.0
					edge.append(h.lerp(tip,u)+n*(4*path[4]*u*(1-u)+(19 if index==43 else 13)*k))
				edge.append(tip+d*850+n*13*k)
				if k<0: edge.reverse()
				strip.append_array(edge)
			var pieces:=[]
			for bit in bits: pieces.append_array(Geometry2D.clip_polygons(bit,strip))
			bits=pieces
		var regions:=[]
		for bit in bits:
			if Geometry2D.triangulate_polygon(bit).is_empty(): continue
			var uv:=PackedVector2Array()
			for v in bit: uv.append((v/cel[3]+cel[2])/cel[0].get_size())
			regions.append([bit,uv])
		outlines[index]=regions
	var matrix:=Transform2D(Vector2(-face*scale,0),Vector2(0,scale),at)
	for region in outlines[index]:
		surface.draw_polygon(matrix*region[0],PackedColorArray([tint]),region[1],cel[0])
	return true
