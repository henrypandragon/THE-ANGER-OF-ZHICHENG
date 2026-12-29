extends "res://ui/sword_dance.gd"

const THUMP=preload("res://audio/tong/thump.wav")
const WOOD=preload("res://audio/tong/crack.wav")
const CHEST=preload("res://audio/tong/chest.wav")
const ROAR=preload("res://audio/tong/roar.wav")
const FLAME=preload("res://audio/tong/blaze.wav")
const PVC=preload("res://audio/tong/pipe.wav")
const AMBER=Color("ff9919")
const FISTS=[0,1,4,6,8,9,11,16,19,22]

func pipe_tip(tip:Vector2,direction:Vector2,size:float,trail:float)->void:
	var h:=direction.normalized()
	var v:=h.orthogonal()
	var tail:=tip-h*size
	var w:=size*0.055
	if trail>0:
		lance(tip,-h*size*3.1,w*2.7,Color(AMBER,0.36*trail))
		for j in [-1,1]:
			lance(tip+v*j*w*1.2,-h*size*2.4,w*0.42,Color(CORE,0.83*trail))
	var edge:=v*w
	for layer in [[1.2,-1.2,"120f1d"],[1.0,-1.0,"93a1b5"],[0.98,-0.44,"e7e6df"],[0.82,0.46,"ffffff"],[0.15,0.01,"2571c1"]]:
		var a:Vector2=edge*layer[0]
		var b:Vector2=edge*layer[1]
		poly([tail+a,tail+b,tip+b,tip+a],Color(layer[2]))
	for i in [0.11,0.145,0.18,0.91]:
		var c:Vector2=tail.lerp(tip,i)
		draw_line(c-edge*1.13,c+edge*1.13,Color("354159") if i!=0.145 else Color.WHITE,w*0.33,true)
	for layer in [[1.29,"171927"],[1.08,"fffce9"],[0.79,"202635"],[0.57,"0b0a12"]]:
		var ring:=PackedVector2Array()
		for n in 18:
			var phi:=TAU*n/18
			ring.append(tip+(h*cos(phi)*0.50+v*sin(phi))*w*layer[0])
		draw_colored_polygon(ring,Color(layer[1]))

func pipe_fan(origin:Vector2,face:int,spread:float,zoom:float,launched:bool)->void:
	if spread<0.05: return
	for n in 12:
		if launched and n==6: continue
		var phi:float=lerpf(-1.52,0.35,n/11.0)*spread
		var ray:=Vector2(-face*cos(phi),sin(phi))
		var at:=origin+ray*(78+45*spread)*zoom
		var aim:=Vector2(face*1.0,-ray.y*0.85).normalized()
		pipe_tip(at,aim,zoom*(134+23*(n%2))*spread,0)
		glint(at,zoom*11,phi,AMBER,1-spread*0.78)

func tong_aura(f:Dictionary,at:Vector2)->void:
	if not f.roar: return
	var age:int=360-f.roar
	var p:=at-Vector2(0,102)
	if age<21:
		for n in 3:
			var r:=float(age-n*3)/19
			if r>0 and r<1: draw_arc(p,70+180*r,0,TAU,64,Color(AMBER,1-r),10*(1-r),true)
	for n in 22:
		var t:=fposmod(age*0.019+n*0.137,1)
		var q:=at+Vector2((76+sin(n*3.7+age*0.11)*23)*(1 if n%2 else -1),-251*t)
		lance(q,Vector2(sin(n)*7,-15-17*(n%4)),3+n%4,Color(AMBER,0.83*sin(PI*t)))
		glint(q,5,age*0.05,CORE,sin(PI*t))

func fire_wave(f:Dictionary,m:Dictionary,t:int)->void:
	if t<0 or t>=m.active: return
	var front:=Sim.front(f,m)
	var back:=32*t
	if back>=front: return
	var span:=float(front-back)
	var alpha:=minf(1,span/90)
	for i in 18:
		var u:=i/18.0
		var foot:=Vector2(back+span*u,-2)
		var height:=alpha*(44+80*u+22*sin(i*31.3+t*1.1))
		var wind:=Vector2(-minf(57,span*u)*absf(sin(i*2.4+t*0.33)),-height)
		for layer in [[1.22,39,"ac2306",0.47],[1.0,24,"ff5209",0.91],[0.77,16,"ffb419",1.0],[0.44,11,"fffac2",1.0]]:
			var tip:Vector2=foot+wind*layer[0]
			var width:float=minf(span*minf(u,1.0-u),layer[1])
			if width>0.5:
				poly([foot-Vector2(width,0),tip,foot+Vector2(width,0)],Color(layer[2],layer[3]*alpha))
		var ember:=foot+wind*(1.4+0.35*sin(i+t))
		lance(ember,Vector2(-11,-22),3,Color(CORE,alpha))
	draw_line(Vector2(back,0),Vector2(front,0),Color(CORE,alpha),6,true)

# Local origin at the sole, +X forward.
func tong_attack(f:Dictionary,m:Dictionary)->void:
	var t:int=f.age-m.start
	if f.act==21:
		if f.connected and not f.blocked: return
		var spread:=smoothstep(0,18,f.age)*smoothstep(19,10,t)
		pipe_fan(Vector2(0,-134),1,spread,1,t>=0)
		if t>=0 and t<m.active and not f.connected:
			pipe_tip(Vector2(Sim.front(f,m),-132),Vector2.RIGHT,138,1)
		return
	if f.act==15:
		fire_wave(f,m,t)
		if t==0: glint(Vector2(125,-6),86,0.3,AMBER,1)
		return
	if f.act not in FISTS and t<0:
		glint(Vector2(49,-155),35,0.5+f.age*0.2,AMBER,1-smoothstep(0,7,f.age))
	if t<0 or t>=m.active+3: return
	var u:float=float(t+1)/(m.active+4)
	var power:=1.0-u
	var y:float=-42 if f.act in [5,11] else -144
	if f.act==18:
		var at:=Vector2(105+307*minf(1,(t+2)/8.0),-116+t*5)
		var axis:=Vector2.from_angle(t*0.87)*61
		var side:=axis.normalized().orthogonal()*8
		for layer in [[1.22,"20111b"],[1.0,"d48639"],[0.64,"ffcc70"]]:
			var w:Vector2=side*layer[0]
			poly([at-axis-w,at-axis+w,at+axis+w,at+axis-w],Color(layer[1]))
		for n in 16:
			var tick:=at+axis*(n/8.0-1)
			draw_line(tick-side,tick-side*0.36,INK,1.4)
		glint(at+axis,24,0.4,AMBER,power)
	elif f.act in FISTS:
		var tip:=Vector2(125,y)
		var ray:=Vector2.LEFT
		if f.act==4:
			tip=Vector2(50,-234)
			ray=Vector2.DOWN
		if f.act==11: tip=Vector2(72,-9)
		for n in 6:
			var offset:=ray.orthogonal()*(n-3)*8
			lance(tip+offset,ray*(83+30*(n%3)),6,Color(AMBER if n%2 else CORE,power))
		glint(tip,49 if f.act!=19 else 114,u,AMBER,power)
	else:
		var up:bool=f.act in [14,20]
		var radius:float=205 if m.cost else 165
		for n in 3:
			var angle:float=(1.65 if up else -1.65)+0.12*n
			crescent(Vector2(13,y),Vector2(radius+9*n,36 if f.act==5 else radius*0.69),0,angle,-3.12 if up else 3.12,u,14 if n==0 else 5,true,0.87)
		glint(Vector2(radius,y),43,0.6,AMBER,power)

func pipe_screen(sim,camera,poses:Array,intensity:float)->void:
	var d=sim.dance
	var t:int=d.tick
	var a=sim.fighters[d.who]
	var b=sim.fighters[d.victim]
	var face:int=a.dir
	var zoom:float=camera.zoom
	var blend:=smoothstep(0,10,t)*smoothstep(150,135,t)
	var pulse:=pow(maxf(0,1-(t-Sim.PIPE_CUES[d.index])/10.0),2)
	var shake:=sin(t*14.7)*pulse*float(data.levels[1])*4
	var left:Vector2=camera.project(Vector2(a.x,a.y))
	var right:Vector2=camera.project(Vector2(b.x,b.y))
	left.x=lerpf(left.x,960-295*face,blend)+shake
	right.x=lerpf(right.x,960+295*face,blend)+shake
	display_roots[d.who]=left
	display_roots[d.victim]=right
	var center:=right-Vector2(0,119*zoom)
	box(CANVAS,Color("170e1b",blend*0.77))
	for n in 54:
		var ray:=Vector2.from_angle(n*2.4)*Vector2(1290,730)
		var q:=center+ray*(0.33+fposmod(n*0.13-t*0.033,1))
		lance(q,ray*(0.12+pulse*0.33),1+n%6,Color(AMBER,blend*(0.16+0.38*pulse)))
	for n in 3:
		var start:=n*2.09+t*0.025
		draw_arc(center,zoom*(143+4*n),start,start+1.91,48,Color(GOLD,0.53*blend),2,true)
	pipe_fan(left-Vector2(0,130*zoom),face,smoothstep(22,0,t),zoom,true)
	for seat in [d.who,d.victim]:
		var fighter=sim.fighters[seat]
		var pos:Vector2=display_roots[seat]
		var tint:=Color.WHITE if seat==d.who else Color.WHITE.lerp(Color(2.4,1.8,1.2),pulse*intensity)
		Actors.draw_actor(self,roster[fighter.id],poses[seat].cel,pos,zoom*Actors.FIGHT_SCALE,poses[seat].facing,tint,fighter.form_ticks>0 or fighter.dragon)
	for n in Sim.PIPE_CUES.size():
		var delta:int=t-Sim.PIPE_CUES[n]
		if delta< -14 or delta>14: continue
		var last:bool=n==7
		for j in (12 if last else (1 if n==0 else 2)):
			var angle:float=(j-5.5)*0.137 if last else (0 if n==0 else (0.29+0.16*(n%4))*(1 if j else -1))
			var dir:=Vector2(face*cos(angle),sin(angle))
			if n in [2,4,6]: dir.x=-dir.x
			var tip:=center+dir*(delta*69+23)*zoom
			if last: tip.y+=(j-5.5)*13*zoom
			pipe_tip(tip,dir,(168 if last else 183)*zoom,1)
	if pulse>0:
		for i in 32:
			var dir:=Vector2.from_angle(i*2.41+t*0.04)
			lance(center+dir*(1-pulse)*140,dir*(63+i%7*20)*pulse,3+i%5,Color(CORE if i%2 else AMBER,pulse))
		glint(center,(249 if t>=126 else 138)*pulse,0.21,AMBER,pulse)
		box(CANVAS,Color(1,0.83,0.53,pulse*intensity*(0.32 if t>=126 else 0.11)))
