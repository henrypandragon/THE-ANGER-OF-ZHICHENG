extends "res://ui/blade_trails.gd"
const Motion=preload("res://ui/fighter_motion.gd")
var display_roots:=[Vector2.ZERO,Vector2.ZERO]

func sight(origin:Vector2,angle:float,age:float)->void:
	var ring:=PackedVector2Array()
	for i in 49:
		var v:=Vector2.from_angle(TAU*i/48.0)
		ring.append(origin+(v*Vector2(8.5,34)).rotated(angle))
	var a:=smoothstep(0,0.16,age)*smoothstep(0,0.22,1.0-age)
	draw_polyline(ring,Color("ff8926",a*0.34),9,true)
	draw_polyline(ring,Color("ffd04d",a),4,true)
	draw_polyline(ring,Color("fff4ba",a),1.4,true)

func salvo(y:float,age:float,weight:float)->void:
	var pulse:=1.0-age
	var start:=Vector2(77+age*45,y)
	var tip:=Vector2(352+age*290,y)
	var v:=tip-start
	var p:=start+v*0.40
	for side in [-1,1]:
		var edge:=p+Vector2(0,side*11*weight*pulse)
		poly([start,edge,tip],Color("a0122b",pulse*0.92))
		poly([start,edge.lerp(p,0.46),tip],Color("ff4551",pulse))
		poly([start,edge.lerp(p,0.82),tip],Color(CORE,pulse))
		for j in 7:
			var q:Vector2=start+v*(0.11+j*0.09)+Vector2(0,side*(j%3+3))
			lance(q,Vector2(63,-side*(2+j%4)),3.7,Color("620c26",pulse))
	glint(tip,23*weight,0,BLOOD,pulse)

# Recompose the arena around the fighters for the six beats. Screen shake
# applies to the action plane only; the health, clock and meter stay stable.
func dance_screen(sim,rig,poses:Array,tint:float)->void:
	var d:Dictionary=sim.dance
	var a=sim.fighters[d.who]
	var b=sim.fighters[d.victim]
	var actor=roster[a.id]
	var victim=roster[b.id]
	var t:int=d.tick
	var beat:int=d.index
	var delta:int=t-Motion.CUES[beat]
	var face:int=a.dir
	var life:=clampf((86.0-t)/9,0,1)
	var blend:=smoothstep(0,5,t)*smoothstep(0,10,86-t)
	var pulse:=maxf(0.0,1-delta/7.0)
	var power:=pulse*pulse
	var skew:=0.0 if a.ground else float([0.035,-0.062,0.075,-0.047,0.0,-0.03][beat])*face*blend
	var backdrop:=Color("250d19").lerp(Color("7e1622"),power*0.35*tint)
	backdrop.a=0.63*blend
	box(CANVAS,backdrop)
	var focus_point:=Vector2(960,596)
	for n in 36:
		var ray:=Vector2.from_angle(n*2.4+0.06*sin(n))*Vector2(1070,530)
		var lead:=fposmod(n*0.093-t*0.041,1)
		var q:=focus_point+ray*(0.76+0.57*lead)
		lance(q,ray*(0.08+power*0.29),1+n%4,Color(COPPER,blend*(0.1+0.31*power)))
	var start:Vector2=rig.project(Vector2(a.x,a.y))
	var end:Vector2=rig.project(Vector2(b.x,b.y))
	var impact:=sin(t*12.9)*power*float(data.levels[1])*5
	# The stage owns the floor and ledges. Move the composition horizontally;
	# never interpolate a planted foot toward a fixed screen-space height.
	var base_y:=minf(start.y,end.y)
	var elevated:=base_y<808.0
	var mag:float=rig.zoom
	
	var offset:Vector2=Vector2(960+impact,start.y)
	var slot:float=[-122,-95,-121,-83,-116,-98][beat]
	var lead:float=lerpf(slot+17,slot-17,clampf(delta/11.0,0,1))
	var left:=start.lerp(offset+Vector2(lead*face,0)*mag,blend)
	var right:=end.lerp(Vector2(offset.x+(89+power*20)*face*mag,end.y),blend)
	if not b.ground and beat in [2,5]:
		right.y-=mag*blend*38.0*sin(PI*clampf(delta/14.0,0,1))
	if a.y!=Sim.FLOOR or b.y!=Sim.FLOOR:
		left.x=start.x
		right.x=end.x
	var strike_dir:=face
	if t>=37 and t<53 and a.y==Sim.FLOOR and b.y==Sim.FLOOR:
		# Cross on the backswing, then cut back through on the scissor strike.
		var pass_by:=smoothstep(37,42,t)*(1.0-smoothstep(48,53,t))
		left.x+=pass_by*face*335*mag
		if pass_by>0.63 and (t<45 or t>=49): strike_dir=-face
	if a.ground: shadow(left,mag*106)
	if b.ground: shadow(right,mag*106)
	display_roots[a.seat]=left
	display_roots[b.seat]=right
	var elbow:=Vector2(0,-128)
	draw_set_transform(left,skew,Vector2(strike_dir,1)*mag)
	# Amber light between the coat and the stage, not over the face.
	for i in 14:
		var x_flare:=76*sin(i*4.61+0.12*t)
		var bottom:=Vector2(x_flare,-42+i*2)
		var top:=Vector2(-x_flare*0.6+10*sin(2*i+t*0.11),-203-74*absf(cos(3*i+t*0.08)))
		lance(bottom,top,25,Color("ffba49",0.099*blend))
		lance(bottom,top,3,Color(CORE,0.23*blend))
	if t>=14 and t<27:
		crescent(elbow,Vector2(220,84),0.27,-2.9,4.2,(t-14)/17.0,27,true)
	for i in 4:
		var h:=float(t+3*i)*0.097
		var flank:=Vector2(-107,-102+i*12)
		lance(flank,Vector2(-178+sin(h)*53,54*sin(h+i)),2.2,Color(BLOOD,0.60*blend))
	if t>2 and t<80:
		var tail_age:=fposmod(t*0.028+0.32,1.0)
		crescent(elbow,Vector2(216,104),0.58,-1.0,-5.2,tail_age,21,true,0.56)
	# Character silhouettes stay visible against both the bright and dark sweeps.
	draw_set_transform(right,0.0 if b.ground else -face*0.064*power,Vector2.ONE*mag)
	var enemy_cel:int=poses[b.seat].cel if d.cuts.size()==1 else Motion.dance_cel(victim,t)
	Actors.draw_actor(self,victim,enemy_cel,Vector2.ZERO,Actors.FIGHT_SCALE,-face,Color(1,1-power*0.56*tint,1-power*0.42*tint),b.form_ticks>0 or b.dragon)
	draw_set_transform(left,skew,Vector2.ONE*mag)
	if beat in [1,2,3,4,5]:
		for j in range(3,0,-1):
			Actors.draw_actor(self,actor,Motion.dance_cel(actor,maxi(0,t-j*2)),Vector2(-strike_dir*j*(22+14*power),0),Actors.FIGHT_SCALE,strike_dir,Color(1,0.28,0.26,0.060*blend*(4-j)))
	Actors.draw_actor(self,actor,poses[a.seat].cel,Vector2.ZERO,Actors.FIGHT_SCALE,strike_dir)
	draw_set_transform(left,skew,Vector2(strike_dir,1)*mag)
	if t>=14 and t<20: sight(Vector2(24,-223),1.55,(t-13)/7.0)
	if t>=33 and t<37: sight(Vector2(24,-223),1.55,(t-32)/5.0)
	if t>=45 and t<49: sight(Vector2(-116,-183),-0.45,(t-44)/5.0)
	if t>=55 and t<62: sight(Vector2(178,-110),0.0,(t-54)/8.0)
	if t>=65: sight(Vector2(139,-164),0.0,(t-64)/22.0)
	if t>=41 and t<50:
		var scrape:=float(t-41)/9
		ground_sparks(Vector2(106+scrape*83,-1),1,scrape,true)
		glint(Vector2(129+scrape*45,0),34*(1-scrape),0.12,COPPER,1-scrape)
	# Keep the outgoing ribbon as the next arm takes over.
	for j in range(maxi(beat-1,0),beat+1):
		var age:=float(t-Motion.CUES[j])
		match j:
			0: crescent(elbow,Vector2(145,197),0.21,1.16,-5.55,(age+2)/15,58,true)
			1:
				crescent(elbow,Vector2(252,145),-0.11,3.27,-6.05,(age+2)/19,53,true)
			2: crescent(elbow,Vector2(205,185),-0.37,1.79,-4.77,(age+2)/19,45,true)
			3:
				crescent(elbow,Vector2(238,110),0.63,-2.25,4.4,(age+3)/20,42,true)
				crescent(elbow,Vector2(231,96),-0.69,2.4,-4.8,age/19,33,true)
			4:
				piercing(Vector2(162,-110),Vector2(492,-110),age/13,true,1.19)
				crescent(elbow,Vector2(305,72),0.09,3.49,-5.9,(age-6)/14,34,true)
			5:
				for i in 5:
					var y:float=[-164,-116,-211,-139,-164][i]
					var when:float=(age-2*i+3)/10.0
					if when<0 or when>=1: continue
					salvo(y,when,1.25 if i in [0,4] else 0.85)
	draw_set_transform(Vector2.ZERO)
	var center:=right+Vector2(0,-114)*mag
	glint(center,132*power+7,0.19*beat,BLOOD,life*(0.45+power*0.55))
	if beat in [3,4,5]:
		for angle in [-0.84,0.72]:
			var direction:=Vector2.from_angle(angle)
			for s in [-1,1]:
				lance(center,direction*158*s,6,Color("b01c27",life*0.87))
				lance(center,direction*133*s,1.4,Color(CORE,life*power))
	for n in 20:
		var vec:=Vector2.from_angle(n*2.4+beat)*Vector2(1.3,0.91)
		var pt:=center+vec*(24+delta*10+n*4)
		lance(pt,vec*(17+n*2),3,Color(COPPER if n%2 else CORE,life*maxf(0,1-delta/15.0)))
	if t<10:
		var flare:=left+Vector2(face*3,-182)*mag
		for s in [-1,1]:
			lance(flare,Vector2(s*510,0),3.5,Color(CORE,life*(1-t/10.0)))
	var edge:=39*blend
	if edge>0.1:
		poly([Vector2(0,0),Vector2(1920,0),Vector2(1920,edge*0.35),Vector2(0,edge*1.65)],INK)
		poly([Vector2(0,1080),Vector2(1920,1080),Vector2(1920,1080-edge*1.65),Vector2(0,1080-edge*0.35)],INK)
		line(0,1080-edge*0.35,1920,1080-edge*1.65,GOLD,2)
	var x:=1600 if face==1 else 320
	if elevated: x=1600 if left.x+right.x<1920 else 320
	stroke(x-218,233,418,132,Color("270c14ef"))
	label(actor.names[21],x,277,39,CORE,true)
	label("%02d   /   六式连斩"%(beat+1),x,336,29,GOLD,true)
	var total:int=d.cuts[0].total*(beat+1)/6
	label("%03d"%total,x,425,65,CORE,true,true)
	if power>0.3: box(CANVAS,Color(1.0,0.82,0.6,0.106*power*tint))
