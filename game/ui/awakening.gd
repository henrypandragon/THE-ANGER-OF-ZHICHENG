extends RefCounted

# Driven solely by the recorded simulation, including training pause and frame advance.
static func paint(page,sim)->void:
	if sim.result>=0 or not sim.dance.is_empty(): return
	var slots:=0
	for f in sim.fighters:
		if f.act!=21 or (not f.descent and f.id!=6): continue
		var length:int=sim.Twins.INTRO if f.descent else sim.Oracle.INTRO
		var elapsed:int=length-f.intro_ticks+f.age
		if elapsed>=length+10: continue
		var x:=0 if not slots else 1080
		var y:=206 if not sim.training else 318
		strip(page,f,elapsed,length,Vector2(x,y))
		slots+=1

static func strip(page,f:Dictionary,t:int,length:int,origin:Vector2)->void:
	var sage:bool=not f.descent
	var accent:=Color("75e5ff") if sage else Color("ffc258")
	var edge:=Color("2f80ca") if sage else Color("de7125")
	var arrive:=smoothstep(0,10,t)
	var exit:=smoothstep(length-2,length+10,t)
	var phase:=float(t)/length
	var offset:float=-835*pow(1.0-arrive,2)-855*exit
	var id:=8 if sage else 7
	if not page.cut_art.has(id): page.cut_art[id]=load("res://art/dossiers/%d.png"%id)
	var art:Texture2D=page.cut_art[id]
	page.draw_set_transform(origin+Vector2(offset,0))
	var corners:=PackedVector2Array([Vector2(0,23),Vector2(839,0),Vector2(746,236),Vector2(0,267)])
	var uv:=PackedVector2Array()
	var width:float=(1340 if sage else 1220)+90*phase
	for p in corners:
		uv.append(Vector2((0.474 if sage else 0.50)+(p.x-218-28*phase)/width,(0.258 if sage else 0.21)+(p.y-120)/(width*0.5625)))
	# Offset brush strokes lead the moving edge.
	for i in 13:
		var y:=i*19+6
		var x:=838-y*0.39
		page.draw_line(Vector2(x-55,y),Vector2(x+17+(i*37)%69,y-4),Color(edge,0.54),1+i%5)
	page.draw_polygon(corners,PackedColorArray([Color.WHITE]),uv,art)
	var dark:=Color("061023f9") if sage else Color("180d08fb")
	var shade:=PackedVector2Array([Vector2(297,15),corners[1],corners[2],Vector2(297,254)])
	page.draw_polygon(shade,PackedColorArray([Color(dark,0),dark,dark,Color(dark,0)]))
	page.poly([Vector2(423,12),corners[1],corners[2],Vector2(347,252)],Color(dark,0.65))
	page.draw_line(corners[0],corners[1],accent,3,true)
	page.draw_line(corners[2],corners[3],accent,3,true)
	page.draw_line(corners[1],corners[2],accent,6,true)
	page.line(440,89,732,79,Color(accent,0.74),1.5)
	page.diamond(437,89,6,accent)
	page.label("神算子" if sage else "国师",461,71,30,accent)
	var shift:=roundi(56*(1-smoothstep(4,16,t)))
	if sage:
		page.label("领域展开：",398+shift,175,41,page.IVORY)
		page.label("数域",596+shift,181,77,accent)
	else:
		page.label("王从天降",422+shift,181,78,page.IVORY)
	# Sweep a bright seam across the image, then leave the lettering still.
	if t<17:
		var edge_x:=t*48
		page.poly([Vector2(edge_x-100,22),Vector2(edge_x,22),Vector2(edge_x-84,236),Vector2(edge_x-182,236)],Color(accent,0.32))
	for i in 8:
		var a:=i*TAU/8+t*0.036
		if sage:
			var pos:=Vector2(222+201*cos(a),138+103*sin(a)-34*cos(a))
			page.draw_circle(pos,12,Color(edge,0.35))
			page.draw_circle(pos,6,edge)
			page.draw_circle(pos-Vector2.ONE,4,accent)
			page.draw_circle(pos-Vector2(2,2),1.9,Color.WHITE)
		else:
			var pos:=Vector2(25+i*55,252-fposmod(t*3.2+i*71,216))
			page.draw_line(pos,pos+Vector2(-14,13),Color(accent,0.7),2,true)
			page.diamond(pos.x,pos.y,4,accent)
	page.draw_set_transform(Vector2.ZERO)
