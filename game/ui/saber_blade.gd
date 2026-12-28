extends RefCounted

# Coordinates are measured in source-sheet pixels. Atlas scaling applies to
# the guard anchor only. The steel and the wind use the same world-space edge.
const Wind=preload("res://characters/saber_wind.gd")
const Steel=preload("res://characters/saber_edges.gd")
const LENGTH:=300.0
const WIDTH:=11.5

static func line_for(form:int,cel:int)->Array:
	var lines:Array=Steel.LINES if form==2 else Wind.LINES
	return lines[cel] if cel>=0 and cel<lines.size() else []

# The midpoint describes a bend in the discarded paint, never the new blade.
static func bend(line:Array,normal:Vector2)->float:
	if line.size()<6: return 0.0
	var mid:=Vector2(line[4],line[5])
	return normal.dot(mid-Vector2(line[0],line[1]))

static func sample(pic:Image,pos:Vector2)->Color:
	var v:=Vector2i(pos.round())
	if v.x<0 or v.x>=pic.get_width() or v.y<0 or v.y>=pic.get_height():
		return Color.TRANSPARENT
	return pic.get_pixelv(v)

# Offline only. Scan across the original paint. Erase free-standing sections
# where the blade meets transparency, never cut an opening through a silhouette.
# Blue highlights over fabric inherit neighbouring fabric instead of losing alpha.
static func old_glint(c:Color)->bool:
	return (c.b>0.61 and c.g>0.48 and c.b>c.r+0.052) or (c.r>0.87 and c.b>0.95 and c.g>0.90)

# Continue nearby seams and pleats through a trace. Prefer matching colours
# on opposite sides of the trace, avoiding any transparent pixels.
static func restore_ink(source:Image,pt:Vector2,u:Vector2,v:Vector2,ink:Color,d:float)->Color:
	var best:=8.0
	var replacement:=ink
	for slope in [0.0,1.0,-1.0,0.5,-0.5,1.75,-1.75]:
		var axis:Vector2=(v+u*slope).normalized()
		var left:=Color.TRANSPARENT
		var right:=Color.TRANSPARENT
		var li:=0
		var ri:=0
		var speed:=axis.dot(v)
		for n in range(1,19):
			if not li and d-speed*n< -3.8:
				var c:=sample(source,pt-axis*n)
				if c.a<0.4 or not old_glint(c):
					li=n
					left=c
			if not ri and d+speed*n>3.8:
				var c:=sample(source,pt+axis*n)
				if c.a<0.4 or not old_glint(c):
					ri=n
					right=c
			if li and ri: break
		if li and ri and left.a<0.35 and right.a<0.35 and slope==0.0: return Color.TRANSPARENT
		if not li or not ri: continue
		if left.a<0.4 or right.a<0.4:
			if best>4:
				replacement=left if left.a>right.a else right
				best=4.0
			continue
		var cost:=absf(left.r-right.r)+absf(left.g-right.g)+absf(left.b-right.b)+(li+ri)*0.031
		if cost<best:
			best=cost
			replacement=left.lerp(right,float(li)/(li+ri))
			if best<0.11: break
	replacement.a=ink.a
	return replacement

static func erase(pic:Image,form:int,cel:int,source:Array,pad:int)->void:
	if form!=1 and form!=2: return
	var line:=line_for(form,cel)
	if line.size()<4: return
	if form==1:
		# Four source attacks include painted trailing curls beyond the tip.
		# Remove just that paint, preserving the lifted shoe and the hem.
		if cel>=81:
			# Last page arrived with a diffuse matte around the old wind.
			# Keep the opaque paint and the dark anti-aliased ink contour.
			var p:=Vector2(line[0]-source[0]+pad,line[1]-source[1]+pad)
			var q:=Vector2(line[2]-source[0]+pad,line[3]-source[1]+pad)
			var region:=Rect2i(Vector2i(p),Vector2i.ZERO).expand(Vector2i(q)).grow(97).intersection(Rect2i(Vector2i.ZERO,pic.get_size()))
			for y in range(region.position.y,region.end.y):
				for x in range(region.position.x,region.end.x):
					var c:=pic.get_pixel(x,y)
					if c.a>0 and c.a<0.95 and (c.r>0.38 or c.a<0.22):
						pic.set_pixel(x,y,Color.TRANSPARENT)
		var margin:=Vector2i(source[0]-pad,source[1]-pad)
		var bounds:=Rect2i(Vector2i.ZERO,pic.get_size())
		for rect in TRAILS.get(cel,[]):
			var target:=Rect2i(rect.position-margin,rect.size).intersection(bounds)
			if target.has_area(): pic.fill_rect(target,Color.TRANSPARENT)
		if cel==68:
			erase_segment(pic,form,cel,source,pad,[930,626,1191,589,1065,624])
	erase_segment(pic,form,cel,source,pad,line)

const TRAILS={
	64:[Rect2i(806,352,45,50),Rect2i(722,379,89,25)],
	65:[Rect2i(1160,3,80,55)],
	68:[Rect2i(1180,542,65,72),Rect2i(1218,525,52,30)],
	70:[Rect2i(762,1140,38,84)],
}
static func erase_segment(pic:Image,form:int,cel:int,source:Array,pad:int,line:Array)->void:
	var start:=Vector2(line[0]-source[0]+pad,line[1]-source[1]+pad)
	var ray:=Vector2(line[2]-line[0],line[3]-line[1])
	var length:=ray.length()
	if length<60: return
	var u:=ray/length
	var v:=u.orthogonal()
	var drift:=bend(line,v)
	var original:Image=pic.duplicate()
	var bounds:=Rect2i(Vector2i.ZERO,pic.get_size())
	# Iterate in pixel coordinates to avoid subpixel gaps at shallow slopes.
	var margin:=ceili(absf(drift))+26
	var region:=Rect2i(Vector2i(start),Vector2i.ZERO).expand(Vector2i(start+ray)).grow(margin).intersection(bounds)
	for y in range(region.position.y,region.end.y):
		for x in range(region.position.x,region.end.x):
			var ink:=original.get_pixel(x,y)
			if not ink.a: continue
			var q:=Vector2(x,y)-start
			var t:=q.dot(u)
			if t<3.0 or t>length+9: continue
			var k:=clampf(t/length,0.0,1.0)
			var mid:=4.0*k*(1-k)*drift
			var d:=q.dot(v)-mid
			# Leave the quillons and the ornament over the ricasso intact.
			var width:=minf(18.0,t+1.0)
			if absf(d)>width: continue
			if form==2 and t<15 and absf(d)>t*0.58: continue
			var center:=start+u*t+v*mid
			var left:=sample(original,center-v*(width+2))
			var right:=sample(original,center+v*(width+2))
			var before:=left.a>0.48
			var after:=right.a>0.48
			if form==1 and cel==11:
				# The blade skirts the sole in this low strike. These limits
				# match the original boot, which is narrower than the scan.
				var sx:int=x+source[0]-pad
				var sy:int=y+source[1]-pad
				if sx>=1163 and sx<1212 and sy>=358 and sy<=384 and sx<=1180+1.36*(sy-358):
					if old_glint(ink):
						var toe:=sample(original,Vector2(x-6,y-6))
						if toe.a>0.8 and not old_glint(toe): pic.set_pixel(x,y,toe)
					continue
			if form==1 and absf(d)>6 and ink.a>0.9 and not old_glint(ink):
				# A narrow boot edge or a hanging ribbon can be slimmer than
				# the scan width. Keep it when backed by coloured fabric.
				var material:=sample(original,center+v*(d+signf(d)*3))
				if material.a>0.95 and not old_glint(material): continue
			if not before and not after:
				pic.set_pixel(x,y,Color.TRANSPARENT)
				continue
			if before!=after:
				# If a clear gap separates the blade from the body contour,
				# retain everything on the body's side of that gap.
				var sign_side:=1.0 if after else -1.0
				var gap:=false
				for n in range(ceili(maxf(0,d*sign_side))+1,ceili(width)+2):
					if sample(original,center+v*sign_side*n).a<0.15:
						gap=true
						break
				if gap or d*sign_side< -8:
					pic.set_pixel(x,y,Color.TRANSPARENT)
					continue
			if form==1 and t>=9.0 and absf(d)<8:
				var trace:=old_glint(ink)
				if not trace and absf(d)<3.7:
					for n in range(-4,5):
						if old_glint(sample(original,center+v*n)):
							trace=true
							break
				if trace: pic.set_pixel(x,y,restore_ink(original,Vector2(x,y),u,v,ink,d))

# The optional source metadata lives on the atlas record. No filesystem
# access, pixel manipulation, or CanvasItem transform changes while drawing.
static func basis(art:Array,line:Array,at:Vector2,zoom:float,facing:int)->Transform2D:
	var crop:Vector4=art[4]
	var point:=Vector2(line[0]-crop.x+crop.z,line[1]-crop.y+crop.z)
	if crop.w<0: point.x=art[1].size.x-point.x
	var delta:Vector2=point-art[2]
	var root:Vector2=at+delta*Vector2(facing,1)*art[3]*zoom
	var axis:=Vector2(line[2]-line[0],line[3]-line[1])
	var normal:=axis.normalized().orthogonal()
	# Interpolate towards the tangent near the crossguard when the source
	# had an arcing blade. A single unit axis defines both edges and the tip.
	axis=(axis+normal*bend(line,normal)*1.5).normalized()
	var flip:=Vector2(crop.w*facing,1)
	return Transform2D(axis*flip*zoom,-axis.orthogonal()*flip*zoom,root)

static func render(surface:CanvasItem,art:Array,cel:int,at:Vector2,zoom:float,facing:int,tint:Color,royal:bool)->void:
	if art.size()<5 or tint.a<=0 or zoom<=0: return
	var line:=line_for(2 if royal else 1,cel)
	if line.size()<4: return
	var tr:=basis(art,line,at,zoom,facing)
	if royal: steel(surface,tr,tint)
	else: wind(surface,tr,tint,cel)

static func fill(surface:CanvasItem,tr:Transform2D,tint:Color,color:Color,points:PackedVector2Array)->void:
	surface.draw_colored_polygon(tr*points,tint*color)

static func stroke(surface:CanvasItem,tr:Transform2D,tint:Color,color:Color,a:Vector2,b:Vector2,thickness:float)->void:
	surface.draw_line(tr*a,tr*b,tint*color,maxf(0.45,thickness*tr.x.length()),true)

static func wash(surface:CanvasItem,tr:Transform2D,tint:Color,a:Vector2,b:Vector2,alpha:float,width:float)->void:
	# One refracted highlight, brightest near a single point and feathered
	# towards both ends. Draw the facets along the straight edge only.
	var center:=a.lerp(b,0.42)
	var normal:=-a.direction_to(b).orthogonal()*width
	var cold:=Color("b9efff",alpha)*tint
	var clear:=Color("53dadf",0.0)*tint
	for sign_y in [-1,1]:
		var outer:Vector2=normal*sign_y
		surface.draw_polygon(tr*PackedVector2Array([a,center,center+outer]),PackedColorArray([clear,cold,clear]))
		surface.draw_polygon(tr*PackedVector2Array([b,center,center+outer]),PackedColorArray([clear,cold,clear]))

static func wind(surface:CanvasItem,tr:Transform2D,tint:Color,cel:int)->void:
	var shoulder:=LENGTH-24
	var mist:=Color("63dde9",0.034)
	fill(surface,tr,tint,mist,[Vector2(2,0),Vector2(8,-WIDTH),Vector2(shoulder,-WIDTH),Vector2(LENGTH,0),Vector2(shoulder,WIDTH),Vector2(8,WIDTH)])
	for side in [-1,1]:
		var y:float=side*WIDTH
		var offset:=float((cel*7+side*3)%14)
		for xpair in [[8,83],[103,147],[166,249]]:
			var a:=Vector2(xpair[0]+offset,y)
			var b:=Vector2(xpair[1]+offset,y)
			wash(surface,tr,tint,a,b,0.12,10.5)
			wash(surface,tr,tint,a,b,0.52,1.6)
		wash(surface,tr,tint,Vector2(220,y),Vector2(shoulder,y),0.21,1.8)
		wash(surface,tr,tint,Vector2(shoulder,y),Vector2(LENGTH,0),0.54,1.8)
		wash(surface,tr,tint,Vector2(shoulder,y),Vector2(LENGTH,0),0.105,9.5)
	wash(surface,tr,tint,Vector2(12,0),Vector2(74,0),0.18,1.45)
	wash(surface,tr,tint,Vector2(217,0),Vector2(LENGTH,0),0.28,1.5)

static func steel(surface:CanvasItem,tr:Transform2D,tint:Color)->void:
	# Symmetric double edge. One straight central ridge runs to the point.
	var shoulder:=LENGTH-24
	# Three abutting layers cross the opaque steel. Compensate alpha
	# for trailing ghosts so a fading pose does not leave a bright sword.
	if tint.a<1.0: tint.a=1.0-pow(1.0-tint.a,1.0/3.0)
	var ink:=Color("221924")
	var gold:=Color("ffcf65")
	var tip:=Vector2(LENGTH,0)
	var outer:=PackedVector2Array([Vector2(2,-WIDTH),Vector2(shoulder,-WIDTH),tip,Vector2(shoulder,WIDTH),Vector2(2,WIDTH)])
	fill(surface,tr,tint,ink,outer)
	for sign_y in [-1,1]:
		var y:float=sign_y*(WIDTH-2.45)
		var inside:=y*0.69
		var edge:=Color("ffe799") if sign_y<0 else Color("c47c38")
		var face:=Color("fffef2") if sign_y<0 else Color("ffda86")
		fill(surface,tr,tint,edge,[Vector2(3,0),Vector2(3,y),Vector2(shoulder-1,y),Vector2(LENGTH-5,0)])
		fill(surface,tr,tint,face,[Vector2(4,0),Vector2(4,inside),Vector2(shoulder-4,inside),Vector2(LENGTH-6,0)])
		stroke(surface,tr,tint,Color("fff9df"),Vector2(46,inside),Vector2(shoulder-4,inside),0.85)
		stroke(surface,tr,tint,ink,Vector2(2,sign_y*WIDTH),Vector2(shoulder,sign_y*WIDTH),1.15)
		stroke(surface,tr,tint,ink,Vector2(shoulder,sign_y*WIDTH),tip,1.15)
	stroke(surface,tr,tint,Color("f1b650"),Vector2(26,0),Vector2(LENGTH-4,0),2.0)
	stroke(surface,tr,tint,Color("ffffff"),Vector2(26,-0.7),Vector2(LENGTH-6,0),1.1)
	# Navy enamel and gold filigree at the neck of the blade. Keep the
	# painted guard and pommel as the connecting piece to the hand.
	for i in 3:
		var half:float=[10.0,8.2,5.2][i]
		var end:float=[49,45,38][i]
		var shade:Color=[ink,gold,Color("263263")][i]
		fill(surface,tr,tint,shade,[Vector2(2,-half),Vector2(21,-half*0.7),Vector2(end,0),Vector2(21,half*0.7),Vector2(2,half)])
	fill(surface,tr,tint,gold,[Vector2(12,0),Vector2(17,-3),Vector2(29,0),Vector2(17,3)])
	for n in 5:
		var x:=52+n*4
		stroke(surface,tr,tint,Color("995521"),Vector2(x,-3),Vector2(x+1,0),1.0)
