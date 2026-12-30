extends RefCounted
const GOLD=Color("ffd976")
const INK=Color("080819")
const ICE=Color("a7dfff")
const PAPER=Color("fff6d8")
const SFX={
	"ink":preload("res://audio/guoshi/ink.wav"), "fist":preload("res://audio/guoshi/fist.wav"),
	"shard":preload("res://audio/guoshi/shard.wav"),"wing":preload("res://audio/guoshi/wing.wav"),
	"twin":preload("res://audio/guoshi/twin.wav")
}
static func glyphs(s,p:Vector2,r:float,angle:float,col:Color)->void:
	for j in [0,9,23]: s.draw_arc(p,r-j,0,TAU,80,Color(col,0.8),2,true)
	for i in 16:
		var v:=Vector2.from_angle(angle+TAU*i/16.0)
		var u:=v.orthogonal()
		var q:=p+v*(r-16)
		s.draw_polyline(PackedVector2Array([q-u*6-v*5,q+u*3+v*5,q+u*6-v*4]),col,2,true)
		s.draw_line(q+v*16,q+v*(26 if i%4 else 39),col,3,true)

static func slash(s,p:Vector2,angle:float,length:float,color:Color,fade:float)->void:
	var v:=Vector2.from_angle(angle)
	var u:=v.orthogonal()
	for i in 3:
		var c:=Color([INK,color,PAPER][i],fade)
		var a:=v*length*(1.0-0.08*i)
		var b:Vector2=u*[19.0,8.0,3.0][i]
		s.draw_colored_polygon(PackedVector2Array([p-a,p-b,p+a,p+b]),c)
	for j in 11:
		var dot:=p+v*length*cos(j*12.73)+u*(1.0-fade+0.25)*sin(j*41.2)*107
		s.draw_line(dot,dot+v*(9+j*3),Color(color,fade),2,true)

static func stage(s,sim,f,pos:Vector2)->void:
	var t:int=sim.frame
	if f.bound:
		for n in 3:
			var angle:=t*0.12+TAU*n/3
			s.glint(pos+Vector2(64*cos(angle),-248+sin(angle)*13),16,angle,GOLD,0.94)
	if f.splash: draw_summon(s,Vector2(f.drop_at),12+15-f.splash)
	if f.id!=5: return
	if f.dragon:
		var rank:int=sim.Twins.blood_rank(f)
		var embers:=GOLD.lerp(Color("ff3730"),0.29*rank)
		for i in 3+rank*3:
			s.draw_line(pos+Vector2(sin(i*4.5)*95,-posmod(t*2+i*41,245)),pos+Vector2(sin(i*4.5)*95+3,-posmod(t*2+i*41,245)-14),Color(GOLD if f.dragon_defense and i%2==0 else embers,0.74),2,true)
	if f.act<0: return
	var m=sim.move_of(f)
	var age:int=f.age
	match m.kind:
		"summon","call":
			if age<12: return
			var hand:=pos+Vector2(52*f.dir,0)
			if age<25:
				s.world(hand,0,Vector2(1,0.22))
				glyphs(s,Vector2.ZERO,85+6*(age-12),age*0.082,GOLD)
				s.world()
				s.ground_sparks(hand,-f.dir,(age-12)/13.0,true)
			if m.kind=="summon" and age<m.start:
				var foe=sim.target(f)
				draw_summon(s,Vector2(foe.x,foe.y),age-12)
		"ink_cut","specter":
			var origin:=Vector2(f.cut_origin)+Vector2(365*f.cut_dir,-117)
			s.world(origin,0,Vector2(-f.cut_dir,1))
			horizontal_cut(s,age+26)
			s.world()
		"descent":
			if not f.ground:
				s.world(pos-Vector2(0,284),0,Vector2(1,0.22))
				glyphs(s,Vector2.ZERO,161,age*0.075,GOLD)
				s.world()
				for j in 11:
					var q:=pos+Vector2(sin(j*1.8)*167,-290)
					s.draw_line(q,q+Vector2(0,184+cos(j)*90),Color(GOLD,0.6),3,true)
			else:
				var u:=clampf((age-28)/26.0,0,1)
				slash(s,pos,0,166+320*u,GOLD,1-u)
				for j in 22:
					var a:=Vector2.from_angle(j*2.4)
					var q:=pos+Vector2(a.x*380*u,-(165+124*a.y)*sin(PI*u))
					s.draw_line(q,q+Vector2(16,7).rotated(j+u*5),Color(PAPER,1-u),5,true)
		"twins":
			if age<33 and not f.connected:
				# The swordsman steps out of the back-to-back stance for the opening thrust.
				var advance:=smoothstep(18,26,age)
				var distance:=clampf((sim.fighters[1-f.seat].x-f.x)*f.dir-167,-45,220)
				var root:Vector2=pos+Vector2(lerpf(-116,distance,advance)*f.dir,0)
				var cel:=88 if age<12 else (89 if age<18 else (36 if age<22 else 37))
				if not f.dragon: cel=88+mini(age/6,3)
				var opacity:=smoothstep(0,5,age)*smoothstep(33,26,age)
				s.Actors.draw_actor(s,s.roster[f.id],cel,root,s.Actors.FIGHT_SCALE,-f.dir if age<16 else f.dir,Color(1,1,1,opacity),not f.dragon)
				if age>=22: slash(s,root+Vector2(f.dir*135,-115),-0.07*f.dir,122,ICE,opacity*0.52)
		_:
			var dt:int=age-m.start
			if dt<0 or dt>10: return
			var center:=pos+Vector2(f.dir*m.reach*0.55,-105 if f.act!=5 else -48)
			if f.dragon:
				s.draw_arc(center,29+dt*10,0,TAU,48,Color(GOLD,1-dt*0.097),6,true)
			else:
				slash(s,center,f.dir*(-1.1 if f.act in [4,14] else 0.21*(1-2*(f.act%2))),m.reach*0.61,ICE,1-dt*0.09)


const SUMMON=preload("res://art/motions/guoshi/summon.png")
const DROP_FRAMES=[
	Rect2(49,33,449,450),Rect2(570,45,391,418),Rect2(1074,78,414,405),
	Rect2(34,631,464,340),Rect2(558,603,424,376),Rect2(1048,559,455,423)]
static func draw_summon(s,at:Vector2,t:int)->void:
	var cel:=0 if t<5 else (1 if t<9 else (2 if t<12 else (3 if t<16 else (4 if t<21 else 5))))
	var fall:=clampf((t-3)/9.0,0,1)
	var fade:=smoothstep(-1,3,t)*smoothstep(27,17,t)
	var altitude:=clampf((s.rig.project(at).y-166)/s.rig.zoom-279,242,464)
	var dist:=altitude*(1.0-fall*fall)+16*sin(PI*clampf((t-15)/9.0,0,1))
	var feet:=at-Vector2(0,dist)
	var src:Rect2=DROP_FRAMES[cel]
	var size:=src.size*0.645
	if t<12:
		s.world(at,0,Vector2(1,0.19))
		glyphs(s,Vector2.ZERO,158-37*fall,t*0.13,GOLD)
		s.world()
		for i in 13:
			var p:=feet+Vector2(sin(i*7.12)*136,-75-absf(cos(i))*124)
			s.lance(p,Vector2(0,-(63+19*(i%5))*fall),3+i%4,Color(GOLD,fade*fall))
	else:
		var u:=(t-12)/15.0
		for dir in [-1,1]:
			s.ground_sparks(at,dir,u,true)
			s.lance(at-Vector2(0,9),Vector2(dir*(170+u*242),-8),18*(1-u),Color(GOLD,1-u))
		s.world(at,0,Vector2(1,0.19))
		s.draw_arc(Vector2.ZERO,111+u*244,0,TAU,60,Color(PAPER,1-u),13*(1-u),true)
		s.world()
	s.draw_texture_rect_region(SUMMON,Rect2(feet-Vector2(size.x*0.5,size.y),size),src,Color(1,1,1,fade),false,true)
	if t<4: s.glint(feet-Vector2(0,120),190-t*36,0.09,GOLD,(4-t)/4.0)
	if t>=12: s.glint(at-Vector2(0,20),119,0.12,PAPER,fade*0.86)

# Local +X is the swordsman's takeoff side. The sweep travels right to left
# even when the entire performance is mirrored for the other player.
static func horizontal_cut(s,t:int)->void:
	var charge:=smoothstep(28,34,t)*smoothstep(38,34,t)
	if charge>0:
		s.glint(Vector2(536,0),112*charge,0.09,ICE,charge)
		for n in 8:
			var ray:=Vector2.from_angle(n*TAU/8.0+0.15)
			var p:=Vector2(536,0)+ray*(139-89*charge)
			s.lance(p,-ray*57,3,Color(ICE,charge))
	if t<34: return
	var sweep:=smoothstep(34,45,t)
	var fade:=smoothstep(59,43,t)
	var hot:=smoothstep(34,38,t)*fade
	var tip:=lerpf(464,-609,sweep)
	# Low dust kicked out from both ends of the slide.
	s.ground_sparks(Vector2(379,116),1,(t-34)/17.0,false)
	if t>=44: s.ground_sparks(Vector2(-386,116),1,(t-44)/15.0,false)
	for n in 14:
		var flow:=fposmod((t-34)*0.063+n*0.373,1.0)
		var p:=Vector2(lerpf(465,tip,flow),sin(n*31.8)*(46+flow*33))
		s.lance(p,Vector2((69+n*9)*sweep,-6),1.8+n%4,Color(INK if n%3 else ICE,fade*0.69))
	if t<36: return
	# A shallow curved blade with a trailing ink edge. Draw the flash through
	# the contact, leaving both the face and the silhouette above it clear.
	var edge:=PackedVector2Array()
	var normals:=PackedVector2Array()
	var ink:=PackedColorArray()
	var frost:=PackedColorArray()
	for j in 53:
		var p:=j/52.0
		var x:=lerpf(562-139*(1-fade),tip,p)
		var y:=13-0.00017*x*x+0.036*x+16*(1-fade)
		var a:=pow(maxf(0,sin(PI*p)),0.46)*hot
		edge.append(Vector2(x,y))
		normals.append(Vector2(0.00034*x-0.036,1).normalized())
		ink.append(Color(INK,a))
		frost.append(Color(ICE,a))
	s.blade_strip(edge,normals,ink,0,-47*fade,0.95)
	s.blade_strip(edge,normals,frost,0,21*fade,0.62)
	s.blade_strip(edge,normals,frost,0,-13*fade,1.0)
	s.draw_polyline(edge,Color(PAPER,hot),4.6*fade,true)
	s.glint(edge[-1],102*hot,-0.13,ICE,hot)
	if t>=38:
		var p:=(t-38)/21.0
		var cut:=Vector2(438-272*p,-12+9*p)
		for dir in [-1,1]:
			var ray:=Vector2(-627,21)-cut if dir<0 else Vector2(647,-19)-cut
			s.lance(cut,ray,20*fade,Color("1669dd",0.42*fade))
			s.lance(cut,ray,8*fade,Color("64cfff",0.91*fade))
			s.lance(cut,ray,3*fade,Color(PAPER,fade))
		s.glint(Vector2(-623,21),62*fade,-0.04,ICE,fade)
		s.crescent(Vector2(-16,-3),Vector2(486,79),-0.036,0.18,3.09,p,29,false,0.90)
		for j in 16:
			var q:=Vector2(-62-p*(194+19*j),-9+sin(j*13.7)*p*133+44*p*p)
			s.lance(q,Vector2(23+6*j,-q.y*0.13),3+(j%5),Color(INK if j%2 else ICE,fade))
