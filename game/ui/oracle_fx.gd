extends RefCounted
const SPACE=preload("res://art/sage/realm.png")
const BLUE=Color("60dfff")
const WARM=Color("ffdb97")

# Low-cost fallback warps only the static sky. No screen copy, dynamic shader or per-cast render target.
const GRID=Vector2i(48,27)
const STEPS=18
const SIZE=Vector2(1920,1080)
static var warps:Array[ArrayMesh]=[]

static func prepare()->void:
	if not warps.is_empty(): return
	var points:=PackedVector2Array()
	var indices:=PackedInt32Array()
	var weights:=PackedFloat32Array()
	var stride:=GRID.x+1
	for y in GRID.y+1:
		for x in GRID.x+1:
			var p:=Vector2(x,y)*40.0
			points.append(p)
			weights.append(1.0-smoothstep(0.0,530.0,p.distance_to(SIZE/2)))
			if x<GRID.x and y<GRID.y:
				var i:=y*stride+x
				indices.append_array(PackedInt32Array([i,i+1,i+stride,i+1,i+stride+1,i+stride]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_INDEX]=indices
	for frame in range(1,STEPS+1):
		var uv:=PackedVector2Array()
		var t:=float(frame)/STEPS
		for i in points.size():
			var q:=points[i]-SIZE/2
			var w:=weights[i]
			uv.append(Vector2(0.5,0.5)+q.rotated(6.4*t*w*w)*(1.0-0.47*t*w)/SIZE)
		arrays[Mesh.ARRAY_TEX_UV]=uv
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		warps.append(mesh)

static func transition(sim)->float:
	var strength:=0.0
	for f in sim.fighters:
		if f.id!=6: continue
		if f.act==21 and f.age<sim.profile(f).moves[21].start:
			strength=maxf(strength,smoothstep(0,sim.profile(f).moves[21].start,f.age))
		elif f.reveal_ticks:
			strength=maxf(strength,smoothstep(0,sim.Oracle.REVEAL,f.reveal_ticks))
		elif f.realm and f.realm<15:
			strength=maxf(strength,1.0-smoothstep(0,15,f.realm))
		elif f.warp_exit:
			strength=maxf(strength,smoothstep(0,24,f.warp_exit))
	return strength

static func sky(page,strength:float,opacity:float)->void:
	var step:=roundi(strength*STEPS)
	if step==0:
		page.draw_texture_rect(SPACE,Rect2(Vector2.ZERO,SIZE),false,Color(Color.WHITE,opacity))
	else:
		if warps.is_empty(): prepare()
		page.draw_mesh(warps[step-1],SPACE,Transform2D.IDENTITY,Color(Color.WHITE,opacity))

static func realm(page,sim,lightweight:bool)->void:
	sky(page,transition(sim) if lightweight else 0.0,1.0)
	var floor_y:float=page.rig.project(Vector2(0,sim.FLOOR)).y
	page.draw_line(Vector2(0,floor_y),Vector2(1920,floor_y),Color(BLUE,0.42),2)
	for j in (48 if lightweight else 96):
		var p:=Vector2(fposmod(j*739+sim.frame*0.42,1920),fposmod(j*217-sim.frame*(0.35+j%6*0.13),1080))
		page.draw_circle(p,1.2+j%3,Color(BLUE,0.45+0.35*cos(sim.frame*0.06+j)))
	for f in sim.fighters:
		if f.realm:
			var touch_lab:bool=sim.training and page.data.touch.enabled and (OS.has_feature("web") or page.test_mode)
			var y:int=478 if touch_lab else (408 if sim.training else 363)
			var x:int=960 if not (sim.fighters[0].realm and sim.fighters[1].realm) else (813+294*f.seat)
			page.label("数  域   /   %.1f s"%(f.realm/60.0),x,y,31,WARM,true)
			page.label("%d 次真伤"%f.true_hits,x,y+29,21,BLUE,true)

static func wheel(page,p:Vector2,f:Dictionary)->void:
	page.draw_circle(p,24,Color("07142bf5"))
	page.draw_arc(p,22,-PI/2,-PI/2+TAU*f.bead_clock/210.0,48,WARM,2,true)
	for i in 8:
		var center:=p+Vector2.from_angle((i-2)*PI/4)*15
		page.draw_circle(center,4.7,Color("287ee8") if i<f.beads else Color("34425a"))
		if i<f.beads:
			page.draw_circle(center,3.5,BLUE)
			page.draw_circle(center-Vector2.ONE,1.6,Color.WHITE)
	page.label(str(f.beads),p.x,p.y+6,16,BLUE,true)

static func orb(page,t:int)->void:
	for j in 8:
		var line:=PackedVector2Array()
		for k in 33:
			var a:=k/32.0
			line.append(Vector2(-a*(350+j*13),sin(a*5.5+t*0.27+j*2.5)*(8+j*2)*(1.0-a)+a*(j-4)*7))
		page.draw_polyline(line,Color(WARM if j==1 else BLUE,0.58 if j%2 else 0.25),1+j%4,true)
	for j in 30:
		var a:=fposmod(j*0.127+t*0.023,1.0)
		page.draw_circle(Vector2(-425*a,sin(j*7.5)*(20+57*a)),3.6*(1.0-a),Color(WARM if j%3==0 else BLUE,1.0-a))
	for i in 16:
		page.draw_circle(Vector2.ZERO,70-3*i,Color("1084f51a"))
	page.draw_arc(Vector2.ZERO,33,t*0.3,t*0.3+5.2,32,WARM,3,true)
	page.draw_circle(Vector2.ZERO,23,BLUE)
	page.draw_circle(Vector2.ZERO,17,Color.WHITE)
	page.draw_line(Vector2(-226,0),Vector2(57,0),Color.WHITE,3,true)
	page.draw_line(Vector2(0,-52),Vector2(0,52),Color.WHITE,2,true)

static func sigils(page,p:Vector2,f:Dictionary,sim)->void:
	if f.invert:
		for side in [-1,1]:
			var pos:=p+Vector2(side*(39+sin(sim.frame*0.12)*8),-205)
			page.draw_polyline(PackedVector2Array([pos+Vector2(12*side,-10),pos,pos+Vector2(12*side,10)]),WARM,4,true)
	if f.id!=6: return
	if f.grace or f.act in [13,19,21]:
		var center:=p-Vector2(0,120)
		for i in 7:
			var a:float=sim.frame*0.04+i*TAU/7
			var dot:=center+Vector2(cos(a)*106,sin(a*2)*47+i*16-48)
			page.draw_circle(dot,7,Color(BLUE,0.34))
			page.draw_circle(dot,3,BLUE)
		if f.act in [13,19,21] and f.age<sim.move_of(f).start:
			var q:=center+Vector2(96*f.dir,-20)
			for i in 3:
				var start:float=i*TAU/3+sim.frame*0.15
				page.draw_arc(q,22+f.age,start,start+1.8,24,WARM,2,true)
			page.draw_circle(q,4+f.age*0.46,BLUE)
	if sim.crossing(f) and f.age<16:
		var t:=float(f.age)/16
		for j in 5:
			var streak:=PackedVector2Array()
			for i in 29:
				var a:=float(i)/28
				streak.append(p+Vector2((a*850-530)*f.dir,-115+(a-0.5)*j*13+sin(a*PI)*j*8-40*t))
			page.draw_polyline(streak,Color(Color.WHITE if j==0 else BLUE,1-t),10-j*2,true)
