extends RefCounted
# Seven contacts use the live bridge camera. Distances below are stage units
# relative to the target, positive in the direction of the first lunge.
const FX=preload("res://ui/twin_fx.gd")
const RULES=preload("res://combat/twins.gd")
const MOTION=preload("res://data/actors.gd")
const SWORD=[
	[0,-167,0,38],[4,-108,0,39],[9,232,0,7],[14,302,0,16],[19,318,0,88],
	# Load the rear leg, then cut across the entire lane. Hold the blade in
	# contact for two frames before the slide, timed to the third damage cue.
	[22,339,0,100],[25,375,0,101],[28,389,0,108],[32,401,0,109],
	[34,379,0,110],[36,274,0,110],[37,188,0,111],[38,96,0,112],[40,82,0,112],
	[41,-73,0,113],[43,-316,0,113],[46,-407,0,114],[51,-427,0,114],
	[55,-415,0,115],[60,-381,0,102],[64,-339,0,8],[69,-293,123,9],
	[74,-237,213,104],[79,-172,207,105],[82,-125,181,106],[86,-58,152,107],
	[91,214,109,50],[98,290,0,95],[108,309,0,18],[118,350,0,96],[127,335,0,97],
	[132,298,0,96],[136,232,0,97],[139,152,0,98],[142,122,0,99],
	[150,203,0,15],[157,237,0,16],[168,237,0,88]]
const DRAGON=[
	[0,-253,0,91],[6,-281,0,92],[12,-258,0,93],[16,-203,0,93],[19,-118,0,94],
	[24,-112,0,95],[27,-166,0,8],[31,-171,127,9],[36,-57,231,10],
	[40,85,223,10],[45,243,118,11],[50,302,0,16],[53,252,0,40],
	[56,182,0,41],[59,110,0,42],[62,91,44,43],[68,155,98,10],[74,207,64,11],
	[79,237,0,8],[84,271,0,9],[91,183,178,96],[98,93,222,97],
	[103,31,176,97],[108,0,82,98],[111,-68,0,99],[117,-210,0,7],[123,-319,0,16],
	[130,-324,0,92],[135,-248,0,93],[139,-125,0,94],[143,-113,0,95],
	[150,-208,0,18],[157,-219,0,3],[163,-192,0,16],[168,-192,0,16]]

static func sample(track:Array,t:int)->Vector3:
	var index:=0
	while index+1<track.size()-1 and track[index+1][0]<=t: index+=1
	var a=track[index]
	var b=track[index+1]
	var u:=smoothstep(a[0],b[0],t)
	return Vector3(lerpf(a[1],b[1],u),lerpf(a[2],b[2],u),b[3] if u>=1 else a[3])

static func root_at(track:Array,t:int,base:Vector2,source:Vector2,side:int,dragon:bool)->Vector2:
	var key:=sample(track,t)
	var pos:=base+Vector2(key.x*side,-key.y)
	if dragon:
		pos=source.lerp(pos,smoothstep(0,12,t))
		pos=pos.lerp(source,smoothstep(158,168,t))
	return pos

static func facing(dragon:bool,t:int,side:int)->int:
	if dragon: return -side if t in range(44,116) else side
	return -side if t in range(12,57) or t>=94 else side

static func figure(s,pack,track:Array,t:int,base:Vector2,source:Vector2,side:int,dragon:bool)->void:
	var pos:=root_at(track,t,base,source,side,dragon)
	var color:=FX.GOLD if dragon else FX.ICE
	var alpha:=1.0 if dragon else smoothstep(164,146,t)
	for j in range(3,0,-1):
		var past:=maxi(0,t-j*2)
		var prior:=root_at(track,past,base,source,side,dragon)
		if pos.distance_squared_to(prior)<1600: continue
		MOTION.draw_actor(s,pack,int(sample(track,past).z),prior,MOTION.FIGHT_SCALE,facing(dragon,past,side),Color(color,alpha*(4-j)*0.075),dragon)
	MOTION.draw_actor(s,pack,int(sample(track,t).z),pos,MOTION.FIGHT_SCALE,facing(dragon,t,side),Color(1,1,1,alpha),dragon)
	if not dragon and t>146:
		for n in 28:
			var u:=clampf((t-146-n%7)/15.0,0,1)
			var q:=pos+Vector2(side*(sin(n*2.4)*63-130*u),-n*8-60*u)
			s.lance(q,Vector2(-side*(9+u*39),-6),5*(1-u),Color(FX.INK,1-u))

static func render(s,sim,intensity:float)->void:
	var d=sim.dance
	var caster=sim.fighters[d.who]
	var target=sim.fighters[d.victim]
	var t:int=d.tick
	var i:int=d.index
	var age:int=t-RULES.CUES[i]
	var side:int=caster.dir
	var pulse:=pow(1.0-clampf(age/9.0,0,1),2.0)
	var shake:=pulse*sin(12.3*t)*float(s.data.levels[1])*(4 if i==6 else 2)
	var base:=Vector2(target.x+shake,target.y)
	var source:=Vector2(caster.x+shake,caster.y)
	var launch:=clampf((t-59)/49.0,0,1)
	var arc:=4.0*launch*(1.0-launch)
	var rise:=minf(193,(s.rig.project(base).y-198)/s.rig.zoom-249)
	var recoil:float=[1,1,-1,-1,1,0,-1][i]*sin(PI*minf(1,age/16.0))*27
	var victim:=base+Vector2(side*recoil,-maxf(rise,0)*arc)
	var human:=root_at(SWORD,t,base,source,side,false)
	var frog:=root_at(DRAGON,t,base,source,side,true)
	var center:=victim-Vector2(0,117)
	s.display_roots[caster.seat]=s.rig.project(frog)
	s.display_roots[target.seat]=s.rig.project(victim)
	if caster.ground and target.ground:
		for pt in [human,base,frog]:
			if pt==human and t>156: continue
			if base.y!=RULES.Stage.FLOOR and RULES.Stage.fire_limit(roundi(pt.x),roundi(base.y),1,1)==0: continue
			var reach:=clampf(1.0-(base.y-pt.y)/310,0.24,1.0)
			s.shadow(s.rig.project(Vector2(pt.x,base.y)),s.rig.zoom*83*reach)
	s.world()
	var pack=s.roster[caster.id]
	var first:bool=i%2==0
	if i!=6: figure(s,pack,DRAGON if first else SWORD,t,base,source,side,first)
	var hurt:int=s.poses[target.seat].cel
	if target.id==caster.id: hurt=14 if arc>0 else 12+i%2
	MOTION.draw_actor(s,s.roster[target.id],hurt,victim,MOTION.FIGHT_SCALE,-side,Color(1,1-pulse*0.49*intensity,1-pulse*0.31*intensity),target.dragon or target.form_ticks>0)
	if i==6: figure(s,pack,DRAGON,t,base,source,side,true)
	if t>=41 and t<59:
		s.world(center,0,Vector2(side,1))
		FX.horizontal_cut(s,t)
		s.world()
	figure(s,pack,SWORD if first else DRAGON,t,base,source,side,not first)
	# Only local ribbons and particles are composited over the stage.
	s.world(center,0,Vector2(side,1))
	if t>=28 and t<41: FX.horizontal_cut(s,t)
	var u:=clampf(age/16.0,0,1)
	var hot:=FX.ICE if first and i!=6 else FX.GOLD
	match i:
		0:
			s.piercing(Vector2(-279,12),Vector2(316,-16),u,false,1.12)
			s.crescent(Vector2(-80,0),Vector2(207,85),-0.18,2.65,-4.57,u,27,false)
		1,3:
			var tilt:=0.04 if i==1 else 1.16
			s.crescent(Vector2.ZERO,Vector2(134,68),tilt,2.35,-4.7,u,29,true)
			FX.slash(s,Vector2.ZERO,tilt,247,FX.GOLD,1-u)
			s.draw_arc(Vector2.ZERO,33+u*178,0,TAU,48,Color(FX.GOLD,0.74*(1-u)),5,true)
		2: pass # Timed independently to show the wind-up before impact.
		4:
			var tilt:=0.72
			s.crescent(Vector2(-69,6),Vector2(219,101),tilt,-0.65,5.64,u,42,false)
			FX.slash(s,Vector2.ZERO,tilt,368,FX.ICE,1-u)
			s.crescent(Vector2(-34,0),Vector2(218,92),-0.62,0.1,-5.78,(age-2)/16.0,28,false)
		5:
			FX.slash(s,Vector2(0,-47),1.68,210,FX.GOLD,1-u)
			s.ground_sparks(Vector2(0,117),0,u,true)
			for sign_x in [-1,1]:
				s.lance(Vector2(0,102),Vector2(sign_x*470*u,-16),19*(1-u),Color(FX.GOLD,1-u))
		6:
			var fade:=smoothstep(23,2,age)
			s.crescent(Vector2(-39,0),Vector2(214,129),0.76,-2.2,5.48,age/21.0,49,false)
			s.crescent(Vector2(39,0),Vector2(217,129),-0.76,-0.9,-5.48,age/21.0,49,true)
			for sign_y in [-1,1]:
				FX.slash(s,Vector2.ZERO,sign_y*0.63,443+u*114,FX.ICE if sign_y>0 else FX.GOLD,fade)
	for n in (32 if i==6 else 15):
		var ray:=Vector2.from_angle(n*2.4+0.2*i)
		var dist:=60+u*(103+n%7*23)
		s.lance(ray*dist,ray*(91+18*sin(n)),(1-u)*4,Color(hot,1-u))
	s.glint(Vector2.ZERO,14+pulse*(192 if i==6 else 112),0.21*i,hot,(1-u)*(0.51+0.49*intensity))
	s.draw_set_transform(Vector2.ZERO)
