extends RefCounted

# Sixteen small, two-tone engravings. Coordinates are local to a 72px seal.
const PAPER=Color("fff2cf")
const DARK=Color("101924")
var _canvas:CanvasItem
var _ink:Color

func points(coords:Array)->PackedVector2Array:
	var v:=PackedVector2Array()
	for i in range(0,coords.size(),2):
		v.append(Vector2(coords[i],coords[i+1]))
	return v

func fill(coords:Array,c:Color=PAPER)->void:
	_canvas.draw_colored_polygon(points(coords),c)

func path(coords:Array,c:Color=PAPER,w:float=2)->void:
	_canvas.draw_polyline(points(coords),c,w,true)

func ring(x:float,y:float,r:float,c:Color=PAPER,w:float=2)->void:
	_canvas.draw_arc(Vector2(x,y),r,0,TAU,48,c,w,true)

func flare(x:int,y:int,r:int,c:Color=PAPER)->void:
	fill([x,y-r,x+2,y-2,x+r,y,x+2,y+2,x,y+r,x-2,y+2,x-r,y,x-2,y-2],c)

func blade(x:int,y:int,w:int,span:int,c:Color=PAPER)->void:
	fill([x-w,y,x-w,y-span+7,x,y-span,x+w,y-span+7,x+w,y],c)
	path([x,y-span+8,x,y],DARK,1)
	path([x-w-5,y-3,x,y+1,x+w+5,y-3],_ink,3)
	path([x,y+1,x,y+11],_ink,3)

func seal(canvas:CanvasItem,pos:Vector2,idx:int,c:Color,scale_factor:float=1)->void:
	_canvas=canvas
	_ink=c
	canvas.draw_set_transform(pos,0,Vector2.ONE*scale_factor)
	fill([0,8,8,0,72,0,72,64,64,72,0,72],DARK.lerp(c,0.22))
	fill([0,8,8,0,64,0,0,64],Color(DARK,0.47))
	path([0,22,0,8,8,0,37,0],c,2)
	path([72,50,72,64,64,72,36,72],c,2)
	ring(36,36,29,Color(c,0.24),1)
	match idx:
		22:
			ring(36,36,20,c)
			for i in 8:
				var v:=Vector2(36,36)+Vector2.from_angle(i*PI/4)*20
				_canvas.draw_circle(v,4,PAPER)
			flare(36,36,10,c)
		23:
			path([12,54,40,24,21,54,52,28],c,3)
			ring(48,25,11,c,3)
			flare(48,25,7)
		24:
			ring(36,36,15,c,4)
			path([6,43,20,36,65,29,51,37,6,43])
			ring(36,36,22,c,1)
		0: # Bolt through a seal.
			ring(36,36,20,c)
			ring(36,36,24,Color(c,0.5),1)
			fill([43,7,19,40,34,38,27,65,53,30,38,33])
			flare(15,23,6,c)
		1: # Lightning arc.
			fill([8,51,17,38,51,18,34,34,64,19,50,33,20,53,39,34])
			path([11,32,28,26,26,21,50,11],c,2)
			path([24,62,41,49,46,51,63,36],c,2)
		2: # Breaking sky.
			path([9,48,21,44,30,48,36,43,43,49,62,47],c,3)
			fill([17,10,36,21,31,26,38,30,37,43,24,30,28,24])
			fill([51,7,38,24,43,28,39,40,55,24,49,23])
			for i in [17,36,55]: flare(i,54,7,c)
		3: # Foresight.
			path([7,36,19,25,29,21,43,21,53,25,65,36,51,46,43,50,29,50,19,46,7,36],PAPER,3)
			ring(36,35,11,c,3)
			flare(36,35,9)
			for x in [17,36,55]: path([x,18,x+(x-36)*0.17,11],c)
			path([33,55,36,61,39,55],c)
		4: # Cartridge.
			fill([21,44,44,21,58,15,52,29,29,52])
			path([37,27,46,36],DARK,3)
			path([17,44,29,56],c,4)
			path([10,40,27,23],c)
			path([35,61,54,42],c)
			flare(55,17,9,c)
		5: # Crossed sabres.
			for s in [-1,1]:
				canvas.draw_set_transform(pos+Vector2(36,36)*scale_factor,s*0.74,Vector2.ONE*scale_factor)
				fill([-4,14,-3,-11,-1,-21,4,-31,3,-11,3,14])
				path([-10,11,0,15,10,11],c,3)
				path([0,14,0,27],c,4)
			canvas.draw_set_transform(pos,0,Vector2.ONE*scale_factor)
			flare(36,33,10,c)
		6: # Wooden ruler and impact.
			fill([17,47,49,15,57,23,25,55],c)
			for i in 5: path([26+i*5,39-i*5,30+i*5,43-i*5],DARK,1.5)
			flare(20,52,12)
			path([12,28,17,37,19,24,25,30],PAPER)
		7: # Gauntlet.
			fill([16,24,22,18,47,18,55,24,55,39,48,48,26,48,16,38])
			for x in [26,35,44]: path([x,18,x,31],DARK,2.5)
			path([55,32,35,32,30,37,40,41],DARK,3)
			path([26,53,48,53],c,5)
			path([15,17,12,12,18,13],c,2)
		8: # Splayed lengths of pipe.
			for i in [-1,0,1]:
				canvas.draw_set_transform(pos+Vector2(36,59)*scale_factor,i*0.39,Vector2.ONE*scale_factor)
				var y:int=-45+absi(i)*6
				fill([-5,y,5,y,3,-6,-3,-6],PAPER if not i else c)
				ring(0,y,5,DARK,3)
				ring(0,y,6,PAPER,2)
				path([1,y+6,1,-13],DARK,1)
		9: # Three drops.
			for v in [Vector2(22,37),Vector2(40,25),Vector2(48,48)]:
				var x:float=v.x
				var y:float=v.y
				fill([x,y-16,x+8,y-1,x+8,y+4,x+4,y+9,x-4,y+9,x-8,y+4,x-8,y-1],PAPER if x==40 else c)
				path([x-4,y,x-4,y+3,x-1,y+5],DARK,2)
			path([14,53,30,58,36,57],PAPER,2)
		10: # Examination papers and a cinnabar stamp.
			path([22,20,16,17,9,47,20,50],c,3)
			fill([22,13,51,13,51,57,22,57])
			for i in 4: path([27,20+i*6,45 if i<3 else 36,20+i*6],DARK,2)
			fill([34,46,50,30,66,46,50,62],Color("8c3027"))
			path([41,47,47,52,58,40],PAPER,3)
		11: # Falling liquid.
			path([12,29,37,12,54,34,28,52,12,29],PAPER,3)
			fill([20,31,49,31,27,45],c)
			path([47,31,56,33,61,41,61,45],c,3)
			for x in [39,47,55]: path([x,49,x-3,56],PAPER)
			flare(16,18,7)
		12: # Dragon furnace.
			fill([13,18,29,23,41,8,39,21,54,14,49,28,61,39,51,39,40,30,31,36,42,50,37,61,25,57,16,45,29,50,21,34,31,27],c)
			fill([43,25,50,26,47,30])
			flare(49,49,9)
		13: # Beam of light.
			fill([9,51,62,10,28,48,19,58])
			fill([27,55,63,23,41,49],c)
			path([12,40,44,16],c,2)
			flare(24,42,13,c)
			flare(53,49,6)
		14: # Crown and sword.
			fill([11,28,24,37,36,21,48,37,61,28,53,49,19,49],c)
			path([21,54,51,54],PAPER,3)
			flare(36,36,10,DARK)
			flare(36,36,6)
			for i in [12,36,60]: flare(i,20 if i!=36 else 13,5)
		16,19:
			ring(36,36,23,c,3)
			path([14,36,36,23,58,36,36,49,14,36])
			ring(36,36,7,PAPER,4)
		17:
			path([36,9,56,44,16,44,36,9,36,62],c,4)
			flare(36,33,9)
		18:
			for s in [-1,1]:
				for j in 3: path([36,51-j*6,36+16*s,47-j*8,36+(22+j*3)*s,34-j*9],c,4)
			flare(36,23,10)
		20:
			for j in 4: path([17+j*9,39,16+j*9,21,22+j*9,18,24+j*9,36],c,3)
			path([17,37,24,53,47,53,56,32,37,38,32,45],PAPER,4)
		21:
			path([14,13,58,58,41,53],c,4)
			path([58,13,14,58,31,53],PAPER,4)
			flare(36,36,12)
		15: # Salvo.
			blade(19,46,3,28,c)
			blade(53,46,3,28,c)
			blade(36,50,4,42)
			flare(35,32,8)
	canvas.draw_set_transform(Vector2.ZERO)
	_canvas=null
