extends "res://ui/royal_fx.gd"
const OracleFX=preload("res://ui/oracle_fx.gd")
const TwinFX=preload("res://ui/twin_fx.gd")
var realm_vortex:=preload("res://ui/realm_vortex.gd").new()
var poses:=[Motion.new(),Motion.new()]
var traces:Array=[]
var cut_art:Dictionary={}
var impacts:Array=[]
var recoil:=0.0
var focus:=0
var dramatic:=false
var focus_who:=0
var fire:=0
var hp_lag:=[0.0,0.0]
var afterimages:Array=[]
var move_names:=["",""]
var move_at:=[-99,-99]
const CameraRig=preload("res://ui/duel_camera.gd")
const SPARK=preload("res://audio/spark.wav")
const CANNON=preload("res://audio/cannon.wav")
var rig=CameraRig.new()

var online_seat:=-1

func world(at:=Vector2.ZERO,angle:=0.0,stretch:=Vector2.ONE)->void:
	draw_set_transform(rig.project(at),angle,stretch*rig.zoom)

func ground_shadow(feet:Vector2)->void:
	world(feet,0,Vector2(1,0.10))
	draw_circle(Vector2.ZERO,105,Color("080811ad"))
	world()

func reset_stage()->void:
	realm_vortex.reset()
	poses=[Motion.new(),Motion.new()]
	traces.clear()
	impacts.clear()
	afterimages.clear()
	hp_lag=[0.0,0.0]
	if duel!=null:
		for f in duel.sim.fighters:
			hp_lag[f.seat]=float(roster[f.id].stats.hp)
			if f.id==6:
				OracleFX.prepare()
				Sim.Oracle.prepare_primes(8191)
			if f.id in [5,6]:
				var art_id:int=7 if f.id==5 else 8
				if not cut_art.has(art_id): cut_art[art_id]=load("res://art/dossiers/%d.png"%art_id)
	recoil=0
	focus=0
	fire=0
	move_names=["",""]
	move_at=[-99,-99]
	rig=CameraRig.new()

func trace_attack(f:Dictionary,pack:Dictionary,m:Dictionary)->void:
	if m.kind in ["shot","bolt","counter"] or (m.kind=="air" and f.act==18): return
	var kind:String=Motion.action_key(pack,f.act)
	if m.kind=="low" or m.kind=="ring": kind="low"
	if m.kind=="rise": kind="rise"
	if m.kind=="storm": kind="cross"
	if pack.trait=="ammo":
		if f.act==3: kind="orbit"
		if f.act==19: kind="stab"
		if f.act==15: kind="orbit"
	if kind=="" or (kind=="cross" and pack.trait=="mark" and f.act in [2,19]): kind="stab"
	var duration:=18 if m.cost>0 else (13 if m.kind!="low" else 11)
	traces.append({"kind":kind,"pos":Vector2(f.x,f.y),"dir":f.dir,"life":duration,"span":duration,"warm":pack.trait=="ammo" or f.form_ticks>0,"reach":m.reach,"strong":m.cost>0 or f.act in [3,12]})

func tick_dance(sim)->void:
	var d:Dictionary=sim.dance
	if d.is_empty(): return
	if d.tick==0:
		traces.clear()
		impacts.clear()
		afterimages.clear()
	if d.get("twins",false):
		if d.tick==33: sfx(SLASH,-8,0.71)
		if d.tick==38: sfx(PARRY,-10,0.78)
		if d.tick in Sim.Twins.CUES:
			sfx(TwinFX.SFX.twin if d.index==6 else (TwinFX.SFX.fist if d.index%2 else SLASH),-6,1.1)
		return
	if d.get("acid",false):
		if d.tick==14: sfx(ACID_SFX,-4,0.93)
		if d.tick==126: sfx(HEAVY,-3,0.56)
		return
	if d.get("pipes",false):
		if d.tick in [13,29,44,61,77,95,116]: sfx(PVC,-10,1.2+0.08*(d.index%3))
		if d.tick==126:
			sfx(PARRY,-5,0.71)
			sfx(HEAVY,-5,0.65)
			sfx(PVC,-5,0.76)
		return
	if d.tick in [10,22,38,52,64,68]:
		sfx(SLASH,-9,1.18+0.11*(d.tick%5))
	if d.tick in [55,60,64,73]:
		sfx(CANNON,-10,1.21+(d.tick%3)*0.12)
	if d.tick==72:
		sfx(PARRY,-6,0.71)
		sfx(HEAVY,-5,0.68)

func process_combat()->void:
	var sim=duel.sim
	if sim.frame<=1 and not duel.outro: reset_stage()
	focus=maxi(0,focus-1)
	fire=maxi(0,fire-1)
	recoil*=0.81
	var push_in:=0.0
	if not sim.dance.is_empty():
		var tick:int=sim.dance.tick
		var end:int=Sim.Twins.LENGTH if sim.dance.get("twins",false) else Sim.ACID_FRAMES if sim.dance.get("acid",false) else (Sim.PIPE_FRAMES if sim.dance.get("pipes",false) else Sim.DANCE_FRAMES)
		push_in=smoothstep(0,17,tick)*smoothstep(end-1,end-21,tick)
	rig.follow(sim.fighters[0],sim.fighters[1],focus>0 and not dramatic,push_in)
	if sim.dance.get("twins",false):
		# Give the airborne pair headroom over high platforms without swapping stages.
		var feet:float=rig.project(Vector2(0,sim.fighters[sim.dance.victim].y)).y
		rig.origin.y+=maxf(0,CameraRig.LOW_SPACE-feet)*push_in
		var victim_x:float=rig.project(Vector2(sim.fighters[sim.dance.victim].x,0)).x
		rig.origin.x+=(960-victim_x)*push_in*0.85
	for list in [afterimages,impacts,traces]:
		for i in range(list.size()-1,-1,-1):
			list[i].life-=1
			if list[i].life<=0: list.remove_at(i)
	for f in sim.fighters:
		var motion=poses[f.seat]
		var before:int=motion.step_phase
		motion.update(f,roster[f.id],sim,f.seat)
		if motion.step_phase!=before and motion.step_phase in [1,5] and sim.dance.is_empty():
			impacts.append({"e":{"type":"step","at":Vector2(f.x,f.y),"dir":f.dir},"life":12,"maxlife":12,"color":GOLD})
			sfx(HEAVY,-30,1.88 if motion.step_phase==1 else 1.65)
		hp_lag[f.seat]=move_toward(hp_lag[f.seat],f.hp,6)
		if (f.dash or absi(f.vx)>=16 or (f.act>=0 and f.age==sim.move_of(f).start-1)) and not sim.freeze and sim.frame%2==0:
			afterimages.append({"id":f.id,"pos":Vector2(f.x,f.y),"form":f.form_ticks>0 or f.dragon,"cel":motion.cel,"dir":motion.facing,"life":7})
	tick_dance(sim)
	for e in duel.events:
		var n:int=e.who
		var pack=sim.profile(sim.fighters[n])
		var col:Color=pack.accent
		var keep:=16
		match e.type:
			"heal":
				keep=39
				col=Color("82ffba")
			"palm","inkstep","wings","pounce","impact","slam":
				var sound={"palm":"ink","inkstep":"ink","wings":"wing","pounce":"fist","impact":"fist","slam":"fist"}[e.type]
				sfx(TwinFX.SFX[sound],-5)
				if e.type=="palm":
					sfx(THUMP,-5,0.78)
					recoil=6
				if e.type in ["impact","slam"]:
					recoil=16
					fire=2
					keep=30
				else: continue
			"move":
				if pack.trait=="guoshi" and e.n==21 and not sim.fighters[n].descent: sfx(TwinFX.SFX.twin,-5)
				move_names[n]=e.tag
				move_at[n]=duel.serial
				if e.n==21 and (pack.trait=="oracle" or sim.fighters[n].descent):
					move_at[n]=-99
					sfx(ROYAL_SFX if pack.trait=="oracle" else HEAVY,-8,0.73)
				if pack.trait=="saber" and e.n==21:
					focus=19
					dramatic=true
					focus_who=n
					sfx(ROYAL_SFX,-6)
				if pack.trait=="shengjun" and e.n==19: sfx(PAPER_SFX,-5,0.81)
				if e.n in [19,20,21]: sfx(PARRY,-13,0.58)
				continue
			"transform":
				sfx(BEAM_SFX,-7,0.79)
				recoil=11
				fire=3
				continue
			"invert","realm_start","realm_end":
				sfx(SPARK,-6,1.38 if e.type=="invert" else 0.61)
				if e.type!="invert": sfx(HEAVY,-8,0.64)
				continue
			"launch":
				match e.tag:
					"meteor": sfx(SPARK,-5,1.16)
					"excalibur": sfx(BEAM_SFX,-4)
					"barrage": sfx(BEAM_SFX,-11,1.14+e.n*0.08)
					"chalk": sfx(WOOD,-11,1.55)
					"acid": sfx(ACID_SFX,-8,1.35)
					"seal": sfx(PAPER_SFX,-5,1.25)
				continue
			"seal":
				sfx(PARRY,-6,0.81)
				sfx(PAPER_SFX,-3,0.63)
				continue
			"poison","unseal","revert":
				continue
			"toxin":
				col=VITRIOL
				keep=22
			"drum":
				sfx(CHEST,-8,1.0+0.012*sim.fighters[n].lock)
				continue
			"beat","roar":
				sfx(CHEST if e.type=="beat" else ROAR,-4,1.0)
				move_names[n]=e.tag
				move_at[n]=duel.serial
				if e.type=="roar": recoil=11
				continue
			"ignite":
				continue
			"swing":
				var m=pack.chase if Sim.crossing(sim.fighters[n]) else pack.moves[e.n]
				if pack.trait=="guoshi":
					if m.kind in ["ink_cut","specter"]: sfx(PARRY,-9,0.78)
					if m.kind not in ["summon","call","specter"]: sfx(TwinFX.SFX.fist if sim.fighters[n].dragon else SLASH,-8,1.08+e.n%3*0.08)
					continue
				if m.kind in Sim.PROJECTILE_SPEED or m.kind in ["release","invert","realm"]: continue
				if pack.trait=="oracle":
					sfx(WOOD,-6,1.12 if e.n!=3 else 0.82)
					if m.kind=="crossing": sfx(SLASH,-4,0.75)
				if pack.trait=="shengjun":
					sfx(THUMP if e.n in [0,1,5,6,8,9,11,16] else WOOD,-7,1.04+0.07*(e.n%5))
					continue
				if pack.trait=="roar":
					if e.n==21: sfx(PVC,-6,1.13)
					elif e.n==15:
						sfx(WOOD,-6,0.86)
						sfx(FLAME,-4,1.02)
					else: sfx(THUMP if e.n in FISTS else WOOD,-6,0.95+(e.n%4)*0.08)
					continue
				if sim.dance.is_empty(): trace_attack(sim.fighters[n],pack,m)
				if m.kind=="shot" or (m.kind=="counter" and pack.trait=="ammo"):
					sfx(CANNON,-5,0.95+(e.n%3)*0.08)
					sfx(HEAVY,-14,1.22)
				elif pack.trait=="mark" and (m.effect=="mark" or m.kind in ["thrust","storm","counter"]):
					sfx(SPARK,-9,1.13)
					sfx(SLASH,-17,1.44)
				else:
					sfx(SLASH,-12,1.14+(e.n%4)*0.12)
				continue
			"flurry":
				sfx(HEAVY,-10,1.32-(sim.dance.index%3)*0.19)
				if sim.dance.get("acid",false):
					sfx(ACID_SFX,-11,1.15+0.15*(sim.dance.index%3))
					continue
				sfx(PVC if sim.dance.get("pipes",false) else SLASH,-6,0.96+(sim.dance.index%3)*0.12,0.04)
				continue
			"hit","detonate","pet_hit":
				var attacker=sim.fighters[1-n]
				col=roster[attacker.id].accent
				var strong:bool=e.get("crit",false) or e.n>66 or e.type=="detonate"
				sfx(HEAVY,-8 if strong else -14,0.94 if strong else 1.56)
				if roster[attacker.id].trait!="roar": sfx(SLASH,-9,0.9 if strong else 1.36,0.064)
				recoil=14.0 if strong else 7.0
				fire=2 if strong else 0
				keep=30
			"parry","finish":
				if e.type=="finish" and sim.fighters[n].barrage: continue
				hush()
				dramatic=e.type=="finish"
				focus=21 if dramatic else 12
				focus_who=n
				if not dramatic:
					# Sparks belong at the crossed weapons in front of the defender.
					e=e.duplicate()
					e.at+=Vector2(sim.fighters[n].dir*86,-13)
				col=GOLD
				fire=3
				recoil=23.0 if dramatic else 14.0
				keep=39
				sfx(PARRY,-3,0.65 if dramatic else 1.0)
				sfx(HEAVY,-7 if dramatic else -10,0.56)
				sfx(PARRY,-11,1.56)
				if dramatic and pack.trait in ["mark","ammo"]: sfx(SPARK if pack.trait=="mark" else CANNON,-7,0.72)
			"block","load","break":
				sfx(PARRY,-11,1.3 if e.type=="block" else 0.84)
				if e.type=="break": recoil=10
			"wall","floor","land":
				sfx(HEAVY,-24 if e.type=="land" else -14,1.78)
				keep=10
			"dash","warp","escape","tech","jump":
				sfx(SLASH,-12 if e.type!="jump" else -21,1.91)
				keep=14
			"hint":
				keep=53
			_:
				keep=28
		if sim.dance.is_empty(): impacts.append({"e":e,"life":keep,"maxlife":keep,"color":col})

const DECKS=preload("res://art/menu/pier_ledges.png")
const TILES=[Rect2(26,251,1202,158),Rect2(26,540,1202,242),Rect2(26,856,1202,204)]
const PLANKS=Rect2(0,792,1672,149)

func skyline()->void:
	# Distant city scrolls only a fraction of the player's displacement.
	# The ground is a separate world-space surface and never floats in the sky.
	draw_set_transform(Vector2.ZERO)
	var climb:=clampf((Sim.FLOOR-rig.anchor_y)/1590.0,0,1)
	var w:float=2600.0+280.0*rig.zoom
	var h:=w*791/1672.0
	var x:float=(1920-w)*0.5-(rig.center-960)*0.176
	var y:=lerpf(1090.0-h,-4.0,climb)
	draw_texture_rect_region(STAGE,Rect2(x,y,w,h+8),Rect2(0,0,1672,791),Color("d7dbe0"))
	box(CANVAS,Color(0.08,0.105,0.16,0.12+0.12*climb))
	embers(duel.serial/60.0)
	leaves(duel.serial/60.0)

func bridge()->void:
	if rig.project(Vector2(0,Sim.FLOOR-20)).y>1090: return
	var floor_y:=Sim.FLOOR
	box(Rect2(-2300,floor_y+85,6600,550),Color("080f1a"))
	for i in range(-2,3):
		var x:=i*1344+288
		draw_texture_rect_region(STAGE,Rect2(x,floor_y-21,1345,157),PLANKS,Color("dacec8"))
		for j in 7:
			var post:=x+192*j
			line(post,floor_y+135,post+128,floor_y+276,Color("2b2121"),18)
			line(post,floor_y+133,post,floor_y+450,Color("211d20"),28)
			line(post-10,floor_y+135,post-10,floor_y+430,Color("473234"),3)
	for side in [-1,1]:
		var boundary:=Sim.MIN_X-86 if side<0 else Sim.MAX_X+86
		for i in 4:
			var edge:int=boundary+side*58*i
			line(edge,floor_y+5,edge+side*33,floor_y-19,Color("ffc27e"),8)

func platform(r:Rect2i)->void:
	var l:Vector2=rig.project(r.position)
	if l.x>1950 or l.y>1090 or l.x+r.size.x*rig.zoom< -20 or l.y+190*rig.zoom<0: return
	var tier:int=(Sim.FLOOR-r.position.y)/Sim.Stage.STEP
	var variant:int=[0,0,1,2,1][tier]
	var width:=float(r.size.x)+12
	var src:Rect2=TILES[variant]
	var ht:=clampf(width*src.size.y/src.size.x,65,123)
	var y:float=r.position.y-[0,0.155,0.12,0.13,0.12][tier]*ht
	draw_texture_rect_region(DECKS,Rect2(r.position.x-6,y,width,ht),src)

func draw_arena()->void:
	var sim=duel.sim
	var offset:Vector2=Vector2(sin(duel.serial*51.3),cos(duel.serial*3.113+duel.serial%2))*recoil*data.levels[1]*0.38
	var realm:bool=Sim.Oracle.active(sim)
	if realm:
		OracleFX.realm(self,sim,realm_vortex.lightweight or data.levels[2]==0)
		world()
	else:
		skyline()
		world()
		bridge()
	var intensity:float=data.levels[2]/3.0
	if focus>0 and sim.dance.is_empty():
		draw_set_transform(Vector2.ZERO)
		box(CANVAS,Color(0.015,0.018,0.04,0.45+0.32*intensity))
		world()
	if not realm:
		for r in Sim.LEDGES: platform(r)
	if not realm and sim.dance.is_empty() and (realm_vortex.lightweight or data.levels[2]==0):
		var swirl:=OracleFX.transition(sim)
		if swirl>0.0:
			draw_set_transform(Vector2.ZERO)
			OracleFX.sky(self,swirl,swirl)
			world()
	if not sim.dance.is_empty():
		draw_set_transform(Vector2.ZERO)
		if sim.dance.get("twins",false):
			preload("res://ui/twin_duet.gd").render(self,sim,intensity)
		elif sim.dance.get("acid",false):
			acid_screen(sim,rig,poses,intensity)
			if focus>0: cut_in()
		elif sim.dance.get("pipes",false):
			pipe_screen(sim,rig,poses,intensity)
			if focus>0: cut_in()
		else: dance_screen(sim,rig,poses,intensity)
		for cut in sim.dance.cuts:
			if sim.fighters[cut.victim].critical:
				label("暴击",960+320*(2*cut.victim-1),324,53,Color("ffb542"),true,true)
		hud()
		return
	for f in sim.fighters:
		if f.ground: ground_shadow(Vector2(f.x,f.y+2))
	for a in sim.allies:
		if a.is_empty(): continue
		var at:=Vector2(a.x,a.y)
		if a.ground: ground_shadow(at)
		var sprite:int=preload("res://ui/twin_motion.gd").pose(a,sim)
		Actors.draw_actor(self,roster[5],sprite,at,Actors.FIGHT_SCALE*sim.Allies.SCALE,a.dir,Color(1,0.55,0.42) if a.stun else Color.WHITE,true)
	for ghost in afterimages:
		Actors.draw_actor(self,roster[ghost.id],ghost.cel,ghost.pos,Actors.FIGHT_SCALE,ghost.dir,Color(1.1,0.8,0.8,ghost.life*0.053),ghost.form)
	for f in sim.fighters:
		var pack=roster[f.id]
		var pos:Vector2=Vector2(f.x+offset.x,f.y+(0.0 if f.ground else offset.y))
		display_roots[f.seat]=rig.project(pos)
		var face:int=poses[f.seat].facing if sim.frame>0 else f.dir
		var color:Color=pack.accent
		var cel:int=poses[f.seat].cel
		var zoom:=Actors.FIGHT_SCALE
		if f.defend or f.window or f.mark:
			var glow:=GOLD if f.window else color
			draw_arc(pos+Vector2(0,-115),139,-2,2,36,Color(glow,0.67),4,true) if face==1 else draw_arc(pos+Vector2(0,-115),139,PI-2,PI+2,36,Color(glow,0.67),4,true)
		if f.eye and f.parry:
			var center:=pos+Vector2(98*face,-175)
			for side in [-1,1]:
				draw_arc(center+Vector2(0,28*side),45,-side*PI/2-0.87,-side*PI/2+0.87,16,GOLD,3,true)
			draw_circle(center,9,IVORY)
			draw_circle(center,5,Color("d55318"))
			draw_arc(pos+Vector2(0,-115),147,-PI/2,-PI/2+TAU*f.parry/60,60,Color(GOLD,0.72),3,true)
		conditions(f,pos,sim.frame,false)
		if f.roar: tong_aura(f,pos)
		var mod:=Color.WHITE
		if f.glow>0: mod=Color(1+0.55*intensity,1-0.3*intensity,1-0.3*intensity)
		if f.invul: mod.a=0.62
		if f.down and f.id not in [5,6] and not pack.sequences.has("hurt"):
			world(pos+Vector2(-40*face,-68),-1.21*face)
			Actors.draw_actor(self,pack,cel,Vector2(0,107),zoom,face,mod,f.form_ticks>0 or f.dragon)
			world()
		else:
			Actors.draw_actor(self,pack,cel,pos,zoom,face,mod,f.form_ticks>0 or f.dragon)
		TwinFX.stage(self,sim,f,pos)
		OracleFX.sigils(self,pos,f,sim)
		if f.act>=0:
			weapon(f,pack,pos)
			if f.ground and pack.has("weapon_layer") and f.act==5 and f.age>=pack.moves[5].start:
				var scrape:=float(f.age-pack.moves[5].start)/10
				if scrape<1: ground_sparks(pos+Vector2(face*(115+scrape*63),0),face,scrape,true)
		conditions(f,pos,sim.frame,true)
		if duel.box_view:
			draw_rect(Rect2(sim.hurtbox(f)),Color("49ebbd"),false,3)
			var rect:=Rect2(sim.hitbox(f))
			if rect.has_area():
				box(rect,Color("fa372655"))
				draw_rect(rect,Color("ff5732"),false,3)
	for caller in sim.fighters:
		if caller.dragon and caller.act==19 and caller.age<=20:
			var at:=Vector2(Sim.Twins.echo_at(caller,caller.age))
			var fade:=clampf(minf(caller.age/3.0,(21-caller.age)/3.0),0,1)
			var tail:=Vector2(Sim.Twins.echo_at(caller,caller.age-3))
			for j in 4:
				draw_line(tail-Vector2(0,85+j*9),at-Vector2(-175*caller.cut_dir,85+j*9),Color(0.65,0.9,1,fade*0.62),4-j)
			Actors.draw_actor(self,roster[5],108+mini(7,caller.age*8/21),at,Actors.FIGHT_SCALE,caller.cut_dir,Color(0.90,0.96,1,fade),false)
	for shot in sim.projectiles:
		world(Vector2(shot.x,shot.y),0,Vector2(shot.dir,1))
		if shot.kind=="meteor": OracleFX.orb(self,sim.frame)
		else: flying_skill(shot,sim.frame,duel.box_view)
	for item in traces:
		world(item.pos+Vector2(offset.x,0),0,Vector2(item.dir,1))
		sword_arc(item.kind,(item.span-item.life+1.5)/(item.span+1.5),item.warm,item.reach,item.strong)
	world()
	for point in impacts: burst(point)
	draw_set_transform(Vector2.ZERO)
	if not focus and not duel.outro: overhead(sim)
	if fire>0: box(CANVAS,Color(1.0,0.9,0.82,0.075*fire*intensity))
	if focus and dramatic: cut_in()
	hud()
	preload("res://ui/awakening.gd").paint(self,sim)
	if duel.intro or (duel.outro and not focus): round_banner()

func overhead(sim)->void:
	var used:Array[Vector2]=[]
	for f in sim.fighters+sim.allies:
		if f.is_empty() or f.hp<=0: continue
		var pet:bool=f.get("helper",false)
		var color:=Color("87ddff") if f.seat==0 else Color("ff9375")
		var w:=98 if pet else 146
		var p:Vector2=rig.project(Vector2(f.x,f.y-(240 if pet else CameraRig.MARKER_HEIGHT)))
		p.x=clampf(roundf(p.x),119,1786 if f.id==6 else 1810)
		p.y=clampf(roundf(p.y)-8,197,915)
		for j in 4:
			if not used.any(func(q): return absf(p.x-q.x)<238 and absf(p.y-q.y)<44): break
			p.y+=46 if p.y<330 else -46
		used.append(p)
		var x:float=p.x-w/2
		var y:float=p.y
		var hp:float=float(f.hp)/sim.stats(f).hp
		plate(Rect2(x-4,y-10,w+8,15 if pet else 24),Color("060b15df"),4)
		box(Rect2(x,y-6,w,7),Color("493538"))
		box(Rect2(x,y-6,w*hp,7),color)
		if pet:
			label("召",x-15,y+4,17,color,true)
			if sim.target(sim.fighters[1-f.seat])==f:
				var tip:=Vector2(p.x,y-15)
				draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(-9,-10),tip+Vector2(9,-10)]),GOLD)
			continue
		for i in 3:
			box(Rect2(x+i*50,y+5,46,5),Color("443d39"))
			box(Rect2(x+i*50,y+5,46*clampf(f.power/100.0-i,0,1),5),GOLD)
		var hub:=Vector2(x-19,y+1)
		draw_circle(hub,19,Color("090f1bf4"))
		draw_arc(hub,16,0,TAU,40,Color("514136"),4,true)
		if f.ring: draw_arc(hub,16,-PI/2,-PI/2+TAU*f.ring/1000.0,48,Color("ff9231"),4,true)
		label(str(f.seat+1),hub.x,hub.y+6,17,GOLD if f.ring==1000 else color,true)
		if f.id==6: OracleFX.wheel(self,Vector2(x+w+29,y+1),f)
		var caption:String="封印" if f.seal else ("反击" if f.window else ("装弹" if f.lock and f.status=="reload" else ("引火" if f.fuse else "")))
		if caption: label(caption,x+w+(77 if f.id==6 else 25),y+6,17,GOLD,true)

func lightning(a:Vector2,b:Vector2,phase:int,weight:float)->void:
	var normal:=(b-a).normalized().orthogonal()
	var bolts:=PackedVector2Array([a])
	var count:=clampi(ceili(a.distance_to(b)/25.0),5,28)
	for i in range(1,count):
		var u:=i/float(count)
		var h:=sin(31.7*i+phase*46.3)+sin(i*74.2+phase*1.7)*0.63
		var point:=a.lerp(b,u)+normal*h*18*weight
		bolts.append(point)
		if i%5==2 and weight>=0.8:
			var side:=1 if (i+phase)%2 else -1
			var d:=(b-a).normalized()*32
			var fork:=PackedVector2Array([point,point+d*0.64+normal*25*side,point+d*0.91+normal*19*side,point+1.8*d+normal*53*side])
			draw_polyline(fork,Color("249bffa0"),7,true)
			draw_polyline(fork,Color("d5ffff"),2,true)
	bolts.append(b)
	draw_polyline(bolts,Color("0c6bff47"),29*weight,true)
	draw_polyline(bolts,Color("0982ffd2"),13*weight,true)
	draw_polyline(bolts,Color("49dfff"),7*weight,true)
	draw_polyline(bolts,Color("f9ffff"),4*weight,true)

func weapon(f:Dictionary,p:Dictionary,pos:Vector2)->void:
	if p.trait in ["guoshi","oracle"]: return
	if p.trait in ["shengjun","saber"]:
		world(pos,0,Vector2(f.dir,1))
		skill_flare(f,p.moves[f.act])
		world()
		return
	if p.trait=="roar":
		world(pos,0,Vector2(f.dir,1))
		tong_attack(f,p.moves[f.act])
		world()
		return
	var m=duel.sim.move_of(f)
	var t:int=f.age-m.start
	if t<0 or t>=m.active+2: return
	var tint:Color=p.accent
	var face:int=f.dir
	var dir:=Vector2(face,0)
	var q:=pos+Vector2(0,-104)
	var reach:float=m.reach
	if m.kind=="crossing":
		var tail=q-dir*(220+29*t)
		poly([tail,q+Vector2(0,-18),q+dir*210,q+Vector2(0,16)],Color("ffa43a86"))
		draw_line(tail,q+dir*195,Color("fff4ba"),4,true)
		return
	if m.kind in ["shot","bolt","counter"] or (m.kind=="air" and f.act==18):
		var muzzle=q+Vector2(face*(120 if p.trait=="ammo" else 102),-18)
		if p.has("weapon_layer") and f.act!=18:
			muzzle=pos+Vector2(162*face,-113) if f.act==16 else pos+Vector2(108*face,-164)
		var tip=muzzle+dir*(reach-102)
		if p.trait=="ammo":
			world(muzzle,0,Vector2(face,1))
			var progress:float=(t+1.0)/(m.active+2)
			sight(Vector2(31,0),0,progress)
			piercing(Vector2.ZERO,Vector2(reach-120,0),progress,true)
			crescent(Vector2(-65,0),Vector2(184,93),0.29,-3.1,3.45,progress,25,true,0.95)
			world()
		else:
			lightning(muzzle,tip,t,1)
			lightning(muzzle,tip,t+17,0.47)
	elif m.kind in ["storm","ring","final"] and p.trait=="mark":
		for i in 3:
			var r:float=(t+2+i*2)*reach/(m.active+7.0)
			world(q,0,Vector2(1,0.4 if m.kind=="ring" else 0.78))
			draw_arc(Vector2.ZERO,r,0.0,TAU,48,Color(tint,0.69),3+i*3,true)
			world()
			var at=q+dir*(i*reach*0.4)
			if p.trait=="mark":
				lightning(at+Vector2(-face*130,-460),at+Vector2(face*48,52),i*5+t,0.86)
			else:
				line(at.x-68,at.y-310,at.x+72,at.y+45,Color(tint,0.3),33)
				line(at.x-68,at.y-310,at.x+72,at.y+45,IVORY,4)
	elif m.kind=="final" and p.trait=="ammo" and not f.connected:
		world(pos,0,Vector2(face,1))
		var progress:float=t/float(m.active+2)
		crescent(Vector2(0,-145),Vector2(reach,177),0.03,2.8,-5.7,progress,44,true)
		world()

func cut_in()->void:
	var pack=roster[duel.sim.fighters[focus_who].id]
	var sway:int=focus*3
	var band:=PackedVector2Array([Vector2(0,244),Vector2(1920,167),Vector2(1920,559),Vector2(0,636)])
	var caster=duel.sim.fighters[focus_who]
	if caster.id>=3:
		var art_id:int=7 if caster.id==5 else (5 if caster.id==4 else 3)
		if not cut_art.has(art_id): cut_art[art_id]=load("res://art/dossiers/%d.png"%art_id)
		var portrait:Texture2D=cut_art[art_id]
		var uv:=PackedVector2Array()
		for p in band:
			uv.append(Vector2((p.x+217+sway)/2940.0,(p.y-139)/1654.0))
		draw_polygon(band,PackedColorArray([Color.WHITE]),uv,portrait)
		poly([band[0],Vector2(900,208),Vector2(715,605),band[3]],Color("090e1ec6"))
	elif pack.has("portrait"):
		var uv:=PackedVector2Array()
		for p in band:
			uv.append(Vector2((p.x+sway)/1990,(p.y-61)/676))
		draw_polygon(band,PackedColorArray([Color.WHITE]),uv,pack.portrait)
	else:
		draw_colored_polygon(band,INK)
		Actors.draw_actor(self,pack,17,Vector2(1330,584),0.84,-1)
	if pack.trait=="roar":
		poly([Vector2(0,247),Vector2(750,217),Vector2(557,610),Vector2(0,633)],Color("100b11c9"))
	label(pack.title,196+sway,369,33,pack.accent)
	label(pack.awakened.name if caster.barrage else pack.names[21],180+sway,498,105,IVORY)
	line(0,244,1920,167,pack.accent,4)
	line(0,636,1920,559,pack.accent,4)

func burst(item:Dictionary)->void:
	var e=item.e
	var p:Vector2=e.at
	var u:float=1.0-float(item.life)/item.maxlife
	var c=Color(item.color,1-u*0.85)
	if e.type=="step":
		ground_sparks(p,e.dir,u)
		return
	if e.type in ["land","floor","dash","jump"]:
		ground_sparks(p+Vector2(0,115),0,u,e.type=="dash")
		world(p+Vector2(0,116),0,Vector2(1,0.12))
		draw_arc(Vector2.ZERO,42+u*102,0,TAU,22,Color(IVORY,0.65-u*0.6),7,true)
		world()
		return
	if e.type in ["hit","pet_hit","block","parry","finish","detonate","escape","wall","warp"]:
		var count:=29 if e.type in ["parry","finish"] else 12
		var size_factor:=1.8 if count>15 else 1.0
		if e.type=="parry" and e.tag=="预知眼" and u<0.76:
			var strength:=smoothstep(0.76,0.42,u)
			var eye_at:=p-Vector2(0,163)
			world(eye_at)
			for side in [-1,1]:
				var rim=PackedVector2Array()
				for j in 31:
					var t:=j/30.0
					rim.append(Vector2((t-0.5)*(232+u*140),side*sin(t*PI)*(41-34*u)))
				draw_polyline(rim,Color(INK,strength),10,true)
				draw_polyline(rim,Color(GOLD,strength),4,true)
			draw_circle(Vector2.ZERO,32*strength,Color(INK,strength))
			draw_arc(Vector2.ZERO,28*strength,0,TAU,50,Color("ffb143",strength),4,true)
			draw_arc(Vector2.ZERO,17*strength,0,TAU,50,Color("ed4021",strength),10,true)
			draw_circle(Vector2(6,-9),6*strength,Color(IVORY,strength))
			world()
		if e.type=="parry":
			var fade:float=maxf(0,1.0-u*2.9)
			for angle in [-0.29,1.12]:
				var slash:=Vector2.from_angle(angle)
				for side in [-1,1]:
					var edge:Vector2=p+slash*side*415*(0.45+u*3)
					poly([p+slash.orthogonal()*7,edge,p-slash.orthogonal()*7],Color("ffa441",0.61*fade))
					draw_line(p,edge,Color(IVORY,fade),2,true)
			draw_arc(p,41+u*380,0,TAU,64,Color(GOLD,0.87*fade),3,true)
		world(p)
		for i in count:
			var d:=Vector2.from_angle(i*2.4+e.who*0.4)
			var length:float=(60+((i*31)%79))*size_factor
			var point:Vector2=d*length*(u+0.07*(i%4))
			var side:Vector2=d.orthogonal()*(1+i%4)*(1-u)
			if side.length_squared()>0.065:
				poly([point+side,point+d*length*(0.23+0.09*(i%4))*(1-u),point-side],c if i%2 else Color(IVORY,1-u))
		world()
		draw_circle(p,16*(1-u),Color(IVORY,1-u))
	var projected:Vector2=rig.project(p)
	if e.type=="heal":
		draw_set_transform(Vector2.ZERO)
		label("+%d"%e.n,clampf(projected.x-85,70,1850),maxf(223,projected.y-158-77*u),34,Color("89ffc0",1-u),true,true)
		world()
	elif e.type in ["hit","toxin","block","pet_hit","detonate"]:
		draw_set_transform(Vector2.ZERO)
		var crit:bool=e.get("crit",false)
		var tint:=Color("ffb542") if crit else (VITRIOL if e.type=="toxin" else IVORY)
		label(("暴击 " if crit else "")+str(e.n),clampf(projected.x+70,112,1808),maxf(217,projected.y-100-93*u),52 if crit else 42,Color(tint,1-u),true,not crit)
		world()
	elif e.tag!="" and e.type not in ["finish","slam"]:
		draw_set_transform(Vector2.ZERO)
		var x:=clampf(projected.x,205,1712)
		var centered:bool=e.type in ["parry","break","escape","finish"]
		if centered:
			x=960
		var y:float=401.0-u*42 if centered else maxf(265,projected.y-206)-u*36
		if e.type=="chase": y=clampf(y-94,232,784)
		var w:int=e.tag.length()*31+68
		plate(Rect2(x-w*0.5,y-37,w,56),Color("0e1219eb"))
		label(e.tag,x,y,29,c,true)
		world()

func hud()->void:
	var sim=duel.sim
	var show_lab:bool=duel.mode==Match.LAB and not focus and sim.dance.is_empty()
	if show_lab:
		# Leave room for launchers and avoid drawing the action name under the panel.
		var top_y:=mini(sim.fighters[0].y,sim.fighters[1].y)-CameraRig.MARKER_HEIGHT
		show_lab=rig.project(Vector2(0,top_y)).y>=381
	for side in 2:
		var f=sim.fighters[side]
		var p=roster[f.id]
		var x:=75 if not side else 1143
		var cx:=x+361
		plate(Rect2(x-26,28,774,135),Color("0c101bec"),24)
		var name_x:int=x+12 if not side else x+720-p.title.length()*37
		label(p.title,name_x,75,36)
		var tag:="P%d"%(side+1)
		if duel.mode==Match.LAB and side: tag="假人"
		elif duel.drivers[side]>=0: tag="AI·"+Match.TIERS[duel.drivers[side]]
		label(tag,x+207 if not side else x+442,73,19,GOLD)
		for i in 2:
			var px:=x+666+i*37 if not side else x+18+i*37
			diamond(px,57,13,GOLD)
			diamond(px,57,10,RED if i<duel.wins[side] else INK)
		var hp:float=f.hp/float(p.stats.hp)
		plate(Rect2(x,89,702,28),Color("453137"),6)
		for target in [hp_lag[side]/float(p.stats.hp),hp]:
			var length:float=target*702
			var col:Color=Color("ff674d") if target>hp else (Color("7bd8d6") if not side else Color("ff9e61"))
			if hp<0.28 and target==hp: col=Color("f03924")
			if length>=2:
				plate(Rect2(x+(702-length if side else 0),89,length,28),col,minf(6,length*0.4))
		for i in range(1,10):
			line(x+70*i+4,89,x+70*i,117,Color("1419298c"),2)
		if sim.immortal(f): label("∞",cx,115,35,INK,true)
		else: label("%d / %d"%[f.hp,p.stats.hp],cx,113,23,IVORY,true,true)
		var g:float=f.guard*5.8
		box(Rect2(x+60,133,580,8),Color("443936"))
		box(Rect2(x+60+(580-g if side else 0),133,g,8),GOLD)
		label("防",x+25 if not side else x+675,143,17,IVORY,true)
		plate(Rect2(x-17,969,754,79),Color("060c15e8"))
		var charge:=x if not side else x+193
		var gauge:Color=p.accent
		for i in 3:
			var left_edge=charge+166*i
			var amount:=clampf((float(f.power)-100*i)*1.57,0,157)
			plate(Rect2(left_edge,998,157,21),Color("3c3740"),6)
			if amount>2:
				plate(Rect2(left_edge,998,amount,21),gauge,minf(6,amount*0.4))
			if amount>=157: line(left_edge+7,999,left_edge+156,999,IVORY,3)
		label("脱困封锁" if Sim.Oracle.trapped(sim,f) else "脱困 %.1f s"%(f.burst_cd/60.0) if f.burst_cd else ("脱困就绪" if f.power>=100 else "脱困需一格"),charge+244,1040,17,DIM,true)
		var rate:int=sim.crit_rate(f)
		label("暴击率 %d%%"%rate,charge+69,1040,17,GOLD if rate>p.stats.crit else DIM,true)
		var rx:=x+599 if not side else x+93
		var res: String
		if p.trait=="oracle":
			res="神算珠  %d / 8"%f.beads
			var text:String="数牢 "+("%.1fs"%(f.invert_cd/60.0) if f.invert_cd else ("就绪" if f.beads>=3 else "缺珠"))
			text+="   道法 "+("%.1fs"%(f.spec_cd/60.0) if f.spec_cd else "就绪")
			if f.chase and f.beads: text+="   J 追斩"
			label(text,x+(270 if side else 465),72,18,gauge,true)
		elif p.trait=="guoshi":
			if f.dragon:
				res="%s  攻+%d%%"%[Sim.Twins.BLOOD_NAMES[Sim.Twins.blood_rank(f)-1],Sim.Twins.blood_bonus(f)]
			else:
				var foe=sim.target(f)
				res="通灵 %.1fs"%(f.summon_cd/60.0) if f.summon_cd else ("通灵 · 过远" if not Sim.Twins.in_range(f,foe.x,foe.y) else ("通灵" if f.ground else "通灵 · 落地"))
			var state:String="扑进" if f.dragon else "墨步"
			state+=" %.1fs"%(f.spec_cd/60.0) if f.spec_cd else " 就绪"
			if f.dragon and f.summon_cd: state+="  剑袭 %.1fs"%(f.summon_cd/60.0)
			if f.dragon_defense and not f.chase: state+="  防+5%% %.1fs"%(f.dragon_defense/60.0)
			if f.chase: state+=("  J 崩拳 %.1fs" if f.dragon else "  J 横斩 %.1fs")%(f.chase/60.0)
			elif sim.ultimate_ready(f): state+="  合击"
			label(state,x+(270 if side else 465),72,17 if state.length()>19 else 20,gauge,true)
		elif p.ammo:
			var eye:String="预知眼  %.1fs"%(f.eye_cd/60.0) if f.eye_cd else ("预知中" if f.parry and f.eye else "预知眼  自动")
			if f.reads: eye+="  攻+%d%%"%(f.reads*7)
			if f.chase: eye+="  追斩 %.1fs"%(f.chase/60.0)
			label(eye,x+(282 if side else 438),72,17 if eye.length()>19 else 20,gauge,true)
			res="弹药   %d / %d"%[f.ammo,p.ammo]
		elif p.trait=="roar":
			res="战吼   就绪"
			if f.status=="roar": res="战吼   蓄力"
			elif f.roar: res="强化   %.1f s"%(f.roar/60.0)
			elif f.roar_cd: res="冷却   %.1f s"%(f.roar_cd/60.0)
		elif p.trait=="saber":
			res="解放 %.1fs"%(f.form_ticks/60.0) if f.form_ticks else "风王结界"
			if f.spec_cd and not f.form_ticks: res="疾步 %.1fs"%(f.spec_cd/60.0)
		elif p.trait=="shengjun":
			res="教案   就绪" if not f.spec_cd else "冷却 %.1fs"%(f.spec_cd/60.0)
			if f.status=="prepare": res="整理教案"
			elif f.prepared: res="粉笔强化"
		elif f.boost: res="增伤 %.1fs"%(f.boost/60.0)
		elif f.trail: res="追击 %.1fs"%(f.trail/60.0)
		else: res="雷印   "+("就绪" if f.mark else "未附着")
		label(res,rx,1018,21 if f.dragon else 24,gauge,true)
		var ailments:=PackedStringArray()
		if f.invert: ailments.append("倒错 · 左右互换 %.1fs"%(f.invert/60.0))
		if Sim.Oracle.trapped(sim,f): ailments.append("移速 40%")
		if f.bound: ailments.append("眩晕 %.1fs   横斩可防反"%(f.stun/60.0))
		if sim.armored(f): ailments.append("霸体")
		if f.poison: ailments.append("中毒 ×%d   %.1fs   攻击 −10%%"%[f.stacks,f.poison/60.0])
		if f.seal: ailments.append("封印 %.1fs"%(f.seal/60.0))
		elif f.immune_seal: ailments.append("封印免疫 %.1fs"%(f.immune_seal/60.0))
		if f.form_ticks and f.spec_cd: ailments.append("疾步 %.1fs"%(f.spec_cd/60.0))
		if not ailments.is_empty():
			plate(Rect2(x-6,916,708,45),Color("07141af4"))
			label("   /   ".join(ailments),x+346,947,23,VITRIOL if f.poison else IVORY,true)
		if not show_lab and duel.serial-move_at[side]<61 and not focus and sim.dance.is_empty():
			label(move_names[side],x+135+(130 if move_names[side].length()>16 else 0) if not side else x+577-(130 if move_names[side].length()>16 else 0),230,23 if move_names[side].length()>16 else 32,IVORY,true)
		if duel.last_combo[side]>1 and duel.combo_until[side]>duel.serial and not focus and sim.dance.is_empty():
			var count:=x+103 if not side else x+600
			label("%d 连击"%duel.last_combo[side],count,311,48,GOLD,true)
	plate(Rect2(853,25,222,140),Color("120f19f7"),14)
	var clock_text:=Sim.Endless.clock(sim.elapsed) if sim.endless else ("∞" if duel.mode==Match.LAB else str(ceili(sim.left/60.0)))
	label(clock_text,960,109,45 if sim.endless else 72,GOLD if sim.left>600 else Color("ff6153"),true)
	if sim.endless:
		label("无尽    LV.%02d"%(1+Sim.Endless.level(sim.elapsed)),960,146,21,GOLD,true)
		plate(Rect2(735,174,450,51),Color("0b121ced"))
		label("得分  %d    /    操作  %d"%[Sim.Endless.points(sim.score[0]),sim.score[0].tech],960,210,25,IVORY,true)
	else: label("第 %d 回合"%duel.round_no if duel.mode!=Match.LAB else "训练",960,146,20,IVORY,true)
	var mode_name="观战" if duel.spectator else Match.TIERS[duel.tier] if duel.mode==Match.SOLO else ["","训练","双人","回放","无尽"][duel.mode]
	plate(Rect2(820,969,280,79),Color("060c15e8"))
	if online_seat>=0:
		label("联机 P%d  /  离开"%(online_seat+1),960,1020,26,GOLD,true)
	elif OS.has_feature("web") and data.touch.enabled:
		label("暂停  /  "+mode_name,960,1020,29,GOLD,true)
	else:
		label(mode_name+"   /   Esc 暂停",960,1008,22,IVORY,true)
		if duel.mode!=Match.REPLAY: label("Tab  招式表",960,1036,19,GOLD,true)
	hot("pause",Rect2(821,959,279,93))
	if show_lab:
		var d=sim.fighters[1]
		var f=sim.fighters[0]
		var state="录制 2P   %d / 600"%duel.tape.size() if duel.recording else Match.DUMMIES[duel.dummy]
		var action:String="待机"
		if f.act>=0:
			var m=sim.move_of(f)
			action=m.name+"  F%d / %d"%[f.age+1,m.start+m.active+m.end]
		box(Rect2(405,192,1110,107),Color("070f19ec"))
		label("假人   %s      单击 %d     连段 %d     最高 %d     %s"%[state,sim.last_hit,d.combo_dmg,sim.best_string,action],960,232,23,IVORY,true)
		var meter:="自然" if sim.training_power<0 else "%d 格"%(sim.training_power/100)
		if sim.fighters[0].id==5: label("F9  残血 / 复原",520,338,21,GOLD,true)
		label("F1 假人   F2 判定   F3 复位   F4 录制   F5 循环   F6 %s   F7 单帧   F8 能量 %s   Tab 招式"%[("继续" if duel.paused_lab else "暂停"),meter],960,275,20,GOLD,true)
		if not duel.history.is_empty():
			plate(Rect2(635,308,650,48),Color("111827bf"))
			label("   ·   ".join(duel.history.slice(0,5)),960,340,21,IVORY,true)

func round_banner()->void:
	var title:=("第 %d 回合"%duel.round_no) if duel.intro>31 else "开 战"
	var sub:="P I E R    0 7"
	if duel.sim.endless and duel.intro>31: title="无 尽 挑 战"
	if duel.outro:
		var winner:int=duel.sim.result
		title="平 局" if winner==2 else roster[duel.ids[winner]].title+"   胜"
		sub="时 间 到" if duel.sim.left==0 else "K . O ."
	stroke(507,393,911,153,Color("0c1119ef"))
	label(title,960,474,65,IVORY,true)
	label(sub,960,522,25,GOLD,true)
