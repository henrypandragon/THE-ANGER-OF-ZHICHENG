extends "res://ui/tong_fx.gd"

const PAPER_SFX=preload("res://audio/seal06.wav")
const ACID_SFX=preload("res://audio/acid06.wav")
const BEAM_SFX=preload("res://audio/excalibur06.wav")
const ROYAL_SFX=preload("res://audio/awaken06.wav")
const VITRIOL=Color("c5ff43")
const SUN=Color("ffbd23")
const HALO=Color("fffbb4")

# Curled folios. All corners, ruling and red marks share the same local axes.
func exam(at:Vector2,angle:float,k:float,phase:float,alpha:=1.0)->void:
	var u:=Vector2.from_angle(angle)*k
	var v:=-u.orthogonal()*(0.78+0.21*cos(phase))
	var a:=at-u*19-v*26
	var bend:=v*6*sin(phase)
	var b:=a+u*38+bend
	var c:=b+v*52
	var d:=a+v*52
	poly([a,b,c,d],Color("fff6d9",alpha))
	draw_polyline(PackedVector2Array([a,b,c,d,a]),Color("926047",alpha),1.6,true)
	draw_line(a.lerp(d,0.14)+u*5,b.lerp(c,0.14)-u*6,Color("303647",alpha),2.4,true)
	for j in 6:
		var h:=0.28+j*0.105
		draw_line(a.lerp(d,h)+u*4,b.lerp(c,h)-u*(4+j%3*4),Color("5b606c",alpha*0.79),1.1,true)
	draw_polyline(PackedVector2Array([at+v*7,at+u*6+v*14,at+u*16-v*9]),Color("da2519",alpha),2.7,true)
	poly([c-u*8,c-v*8,c],Color("ceab79",alpha))

func toxic_foam(origin:Vector2,t:int,w:float,h:float,n:int,alpha:float)->void:
	for i in n:
		var r:=fposmod(i*0.719+t*(0.013+i%4*0.004),1)
		var q:=origin+Vector2(sin(i*83.41+r*0.9)*w,-r*h)
		var radius:float=(3+i%8)*(1-r*0.53)
		draw_circle(q,radius,Color(VITRIOL,(1-r)*alpha*0.49))
		draw_arc(q,radius,-2.9,1,12,Color(HALO,(1-r)*alpha),1.7,true)

func conditions(f:Dictionary,pos:Vector2,t:int,front:bool)->void:
	if f.seal:
		for i in 24:
			var a:float=t*0.069+i*2.4
			if (cos(a)>0)!=front: continue
			var y:float=-14-i*7.5+9*cos(a)
			if front and y< -129 and absf(sin(a))<0.86: continue
			var q:=pos+Vector2(111*sin(a),y)
			exam(q,0.34*sin(a+0.8)+0.14,0.92+0.14*cos(a),a)
		if front:
			var p:=pos-Vector2(0,104)
			draw_arc(p,40,0,TAU,32,Color("8c2119"),4,true)
			diamond(p.x,p.y,40,Color("ba251b"))
			diamond(p.x,p.y,35,Color("fff4cd"))
			label("封",p.x,p.y+12,31,Color("aa1514"),true)
	if front: return
	if f.poison: toxic_foam(pos,t,88,238,mini(10*f.stacks,24+2*f.stacks),1)
	if f.form_ticks or f.boost or (f.act==21 and f.id==4 and not f.barrage):
		var tone:=SUN if f.id==4 else ICE
		var release:bool=f.act==21 and f.id==4 and not f.barrage
		var rays:=38 if release else 15
		for i in rays:
			var r:=fposmod(t*0.022+i*0.61,1)
			var q:=pos+Vector2(cos(i*6.82+r)*112,-r*(401 if release else 254))
			lance(q,Vector2(1,-(129 if release else 20)),7 if release else 2.5,Color(tone,0.6*(1-r)))
			if i%4==0: glint(q,14,0.2,tone,1-r)
		if release and f.age>=30:
			var u:=clampf((f.age-30)/22.0,0,1)
			for i in 28:
				var d:=Vector2.from_angle(i*2.4)
				lance(pos+Vector2(0,-120)+d*(88+230*u),d*(112+220*u),7,Color(HALO,1-u))
			glint(pos-Vector2(0,144),480*(1-u),0.15,SUN,1-u)

func flying_skill(shot:Dictionary,t:int,debug:bool)->void:
	var k:String=shot.kind
	var origin:=Vector2.ZERO
	if debug:
		var h:=21 if k=="chalk" else 69
		var width:int=Sim.PROJECTILE_SPEED[k]
		draw_rect(Rect2(-width,-h,width,h*2),Color("ff5d50"),false,3)
	match k:
		"seal":
			for i in 13:
				var a:float=i*2.4+t*0.22
				exam(Vector2(-i*12,58*sin(a)),a,1.17-0.025*i,a)
		"chalk":
			lance(origin,Vector2(-171,0),10,Color("fff6dd84"))
			line(-51,0,0,0,IVORY,11)
			for i in 9:
				draw_circle(Vector2(-i*15,sin(t+i*11)*i*2),3,Color.WHITE)
		"acid":
			toxic_foam(Vector2(-60,85),t,75,175,44,1)
			for i in 7:
				lance(Vector2(-5,i*18-42),Vector2(-130-i*8,62),14,Color(VITRIOL,0.76))
			glint(origin,86,0.25,VITRIOL,1)
		"excalibur","barrage":
			var single:=k=="excalibur"
			var tilt:float=0.0 if single else (0.44 if shot.index%2 else -0.44)
			var span:=177 if single else 118
			for i in 17:
				var r:=fposmod(i*0.876+t*0.07,1)
				var start:=Vector2(-r*305,cos(i*4.41)*span*0.54)
				lance(start,Vector2(-91-i%4*32,0),2+i%5,Color(SUN if i%2 else HALO,1-r))
			var blade:=PackedVector2Array()
			for j in 41:
				var y:float=(j-20)*0.05
				blade.append(Vector2(-y*y*span*0.74-12,y*span).rotated(tilt))
			for width in [85,48,23,11,4]:
				var ink:=Color("ff911622") if width>50 else (Color("ffbf284d") if width>30 else (SUN if width>16 else (HALO if width>6 else Color.WHITE)))
				draw_polyline(blade,ink,width,true)
			for i in [0,1]:
				var q:=blade[i*40]
				lance(q,Vector2(-148,(-1 if i==0 else 1)*45),6,HALO)
			lance(Vector2(-14,0),Vector2(-453,0),21,Color("ffb220a8"))
			lance(Vector2(-14,0),Vector2(-367,0),9,HALO)
			glint(Vector2(-16,0),199 if single else 117,0.02,SUN,1)

func skill_flare(f:Dictionary,m:Dictionary)->void:
	if f.id==4 and f.act==21 and not f.barrage: return
	var u:=clampf(float(f.age)/m.start,0,1)
	var origin:=Vector2(97,-116)
	if m.kind=="seal":
		for i in 8:
			var a:float=f.age*0.26+TAU*i/8
			exam(origin+Vector2(cos(a)*49,sin(a)*83),a*0.66,0.75,a,1-u*0.55)
	elif m.kind=="acid":
		toxic_foam(Vector2(83,-11),f.age,66,194,28,1-u*0.55)
	elif f.id==4:
		var col:=SUN if f.form_ticks or f.act in [19,21] else ICE
		if f.act in [19,21]:
			glint(origin,119*u,0.13,col,0.88)
			draw_arc(origin,41+u*49,-PI,PI,46,Color(col,0.65),2,true)
		if m.kind=="wind" and f.age>=m.start:
			var r:=clampf(float(f.age-m.start)/m.active,0,1)
			for i in 5:
				var q:=Vector2(m.reach*(0.38+0.62*r),-105+(i-2)*17)
				lance(q,Vector2(-m.reach*0.77,0),8,Color(ICE,1-r))
				glint(q,35,0,ICE,1-r)

func acid_screen(sim,camera,motions:Array,intensity:float)->void:
	var d:Dictionary=sim.dance
	var t:int=d.tick
	var face:int=sim.fighters[d.who].dir
	var blend:=smoothstep(0,15,t)*smoothstep(138,126,t)
	var power:=pow(maxf(0,1-(t-Sim.ACID_CUES[d.index])/11.0),2)
	var shake:float=sin(57.1*t)*power*data.levels[1]*4
	var target:=Vector2(960+305*face,832)
	var source:=Vector2(960-315*face,832)
	var impact:=target-Vector2(0,54)
	box(CANVAS,Color("061718",blend*0.79))
	for foot in [target,source]:
		draw_set_transform(foot,0,Vector2(1,0.11))
		draw_circle(Vector2.ZERO,178,Color("061016",0.8*blend))
		draw_arc(Vector2.ZERO,175,0,TAU,67,Color(VITRIOL,0.55*blend),4,true)
	draw_set_transform(Vector2.ZERO)
	for i in 63:
		var ray:=Vector2.from_angle(i*2.4)*Vector2(1340,822)
		lance(impact+ray*(0.14+fposmod(i*0.53-t*0.029,1)),ray*0.29,2+i%5,Color(VITRIOL,blend*(0.12+0.41*power)))
	var tilt:float=smoothstep(3,36,t)*1.29
	var lip:=Vector2(960+face*40,365)
	var scale_factor:=maxf(blend,0.001)
	draw_set_transform(lip,face*tilt,Vector2(face,1)*scale_factor)
	var vessel:=PackedVector2Array([Vector2(0,0),Vector2(-24,36),Vector2(-24,238),Vector2(-36,250),Vector2(-208,250),Vector2(-220,238),Vector2(-220,0),Vector2(0,0)])
	draw_colored_polygon(vessel,Color("a2ffff34"))
	var empty:=smoothstep(89,121,t)
	var h:=lerpf(45,240,empty)
	poly([Vector2(-214,lerpf(149,240,empty)),Vector2(-30,h),Vector2(-30,245),Vector2(-214,245)],Color("d1ff53cb"))
	draw_polyline(vessel,Color("dcffff"),5,true)
	line(-210,9,-210,217,Color("ffffff8f"),8)
	for i in 9:
		line(-33,39+i*21,-59-(i%2)*19,39+i*21,IVORY,4)
	label("H₂SO₄",-123,153,32,Color("244136"),true)
	draw_set_transform(Vector2.ZERO)
	var spill:=smoothstep(14,29,t)*smoothstep(130,111,t)
	if spill>0.001:
		for k in 6:
			var stream:=PackedVector2Array()
			for j in 26:
				var u:=j/25.0
				var point:=lip.lerp(impact,u)
				point.y-=sin(u*PI)*109
				point.x+=face*((k-3)*17+sin(t*0.55-u*9+k)*9)*spill
				stream.append(point)
			draw_polyline(stream,Color(VITRIOL if k%3 else HALO,spill*0.77),32*spill,true)
	for seat in [d.who,d.victim]:
		var f=sim.fighters[seat]
		var root:Vector2=camera.project(Vector2(f.x,f.y)).lerp(source if seat==d.who else target,blend)
		root.x+=shake
		display_roots[seat]=root
		var shade:=Color.WHITE if seat==d.who else Color.WHITE.lerp(Color(2,2,0.58),power*intensity)
		Actors.draw_actor(self,roster[f.id],motions[seat].cel,root,lerpf(camera.zoom,1.44,blend)*Actors.FIGHT_SCALE,motions[seat].facing,shade,f.form_ticks>0 or f.dragon)
	if t>19:
		toxic_foam(target,t,198,368,77,blend)
		for i in 50:
			var a:=fposmod(t*0.035+i*0.771,1)
			var dir:=Vector2(cos(i*7.13)*(280+i%5*41),-sin(a*PI)*(196+i%6*44))
			var q:=target+Vector2(dir.x*a,dir.y)
			lance(q,Vector2(dir.x*0.21,-cos(a*PI)*74),8,Color(VITRIOL,(1-a)*blend))
		glint(impact,390*power,0.34,VITRIOL,power)
		box(CANVAS,Color(0.89,1,0.44,power*intensity*(0.39 if t>=126 else 0.13)))
