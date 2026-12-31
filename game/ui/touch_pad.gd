extends RefCounted
const B=preload("res://combat/buttons.gd")
const ACTIONS=[B.J,B.U,B.K,B.L,B.O,B.SPEC,B.I,B.DOWN|B.I,B.L|B.O]
const NAMES=["攻","技","跳","闪","防","专属","特殊","大招","脱困"]
const CENTERS=[Vector2(1622,788),Vector2(1803,698),Vector2(1802,865),Vector2(1438,837),Vector2(1450,660),Vector2(1570,531),Vector2(1734,518),Vector2(1811,355),Vector2(1386,490)]
const RADII=[96,79,75,73,77,65,71,70,65]
const LAB=["假人","判定","复位","录制","循环","暂停","单帧","能量"]
const STICK=Vector2(258,737)
const COLOR=Color("ffce84")
var touches:={}
var stick_id:=-1
var delta:=Vector2.ZERO
var pulse:=0
var mirrored:=false
var scale_factor:=1.0
var opacity:=0.65

func configure(opts:Dictionary)->void:
	mirrored=opts.mirror
	scale_factor=[0.84,1.0,1.1][opts["size"]]
	opacity=[0.42,0.66,0.88][opts.alpha]
	clear()

func clear()->void:
	touches.clear()
	stick_id=-1
	delta=Vector2.ZERO
	pulse=0

func flip(pos:Vector2)->Vector2:
	return Vector2(1920-pos.x,pos.y) if mirrored else pos

func center(i:int)->Vector2:
	var anchor:=Vector2(1720,710)
	return flip(anchor+(CENTERS[i]-anchor)*scale_factor)

func direction()->int:
	if delta.length()<27*scale_factor: return 0
	var axis:=delta.normalized()
	var mask:=0
	if absf(axis.x)>0.39: mask|=B.LEFT if axis.x<0 else B.RIGHT
	if absf(axis.y)>0.39: mask|=B.UP if axis.y<0 else B.DOWN
	return mask

func press(id:int,pos:Vector2)->void:
	if flip(pos).x<651 and pos.y>407 and stick_id<0:
		stick_id=id
		drag(id,pos)
		return
	var index:=-1
	var best:=1.15
	for i in ACTIONS.size():
		var d:float=pos.distance_to(center(i))/(RADII[i]*scale_factor)
		if d<best:
			best=d
			index=i
	if index<0: return
	var code:int=ACTIONS[index]
	var pending:=code==B.J or code==B.U
	touches[id]={"origin":pos,"index":index,"mask":code,"delay":4 if pending else 0,"dir":direction()}
	if not pending: pulse|=code|(direction() if code!=B.I else 0)

func drag(id:int,pos:Vector2)->void:
	if stick_id==id:
		delta=(pos-flip(STICK)).limit_length(129*scale_factor)
	elif touches.has(id):
		var t=touches[id]
		if not t.delay: return
		var travel:Vector2=pos-t.origin
		if travel.length()<48*scale_factor: return
		if absf(travel.y)>absf(travel.x):
			if travel.y>0: t.mask|=B.DOWN
		elif travel.x>0 and t.index==0: t.mask=B.HEAVY
		else: t.mask|=B.LEFT if travel.x<0 else B.RIGHT
		t.delay=0
		pulse|=t.mask

func release(id:int)->void:
	if stick_id==id:
		stick_id=-1
		delta=Vector2.ZERO
	elif touches.has(id):
		var t=touches[id]
		if t.delay: pulse|=t.mask|t.dir
		touches.erase(id)

func sample()->int:
	var manual_ult:=bool(pulse&B.I and pulse&B.DOWN)
	var mask:=pulse|direction()
	pulse=0
	for t in touches.values():
		if t.index==7: manual_ult=true
		if t.delay:
			t.delay-=1
			if t.delay: continue
			mask|=t.dir
		mask|=t.mask
	if mask&B.I:
		mask&=~B.UP
		if not manual_ult: mask&=~B.DOWN
	if (mask&(B.J|B.U))==(B.J|B.U): mask&=~B.UP
	return mask

func handle(page,e:InputEvent)->void:
	if e is InputEventScreenDrag:
		drag(e.index,e.position)
		return
	if not e.pressed:
		if e.canceled and touches.has(e.index): touches.erase(e.index)
		else: drag(e.index,e.position)
		release(e.index)
		return
	var pos:Vector2=e.position
	if Rect2(800,957,320,123).has_point(pos):
		page.back()
		return
	if page.duel.intro:
		page.press(KEY_ENTER)
		return
	if page.mode==page.Match.REPLAY or page.duel.spectator: return
	if page.mode==page.Match.LAB and page.picks[0]==5 and Rect2(1536,364,144,82).has_point(pos):
		page.press(KEY_F9)
		return
	if page.mode==page.Match.LAB and Rect2(384,364,1152,82).has_point(pos):
		page.press(KEY_F1+int((pos.x-384)/144))
		return
	press(e.index,pos)

func paint(page)->void:
	if page.mode==page.Match.REPLAY or page.duel.spectator or page.duel.intro or page.duel.outro: return
	if not page.duel.sim.dance.is_empty(): return
	if page.mode==page.Match.LAB:
		if page.picks[0]==5:
			page.plate(Rect2(1539,364,138,76),Color("0a111bce"),7)
			page.label("复原" if page.duel.sim.fighters[page.local_seat].low_lab else "残血",1608,414,30,COLOR,true)
		for i in 8:
			var x:=384+i*144
			page.plate(Rect2(x+3,364,138,76),Color("0a111bce"),7)
			page.label("继续" if i==5 and page.duel.paused_lab else LAB[i],x+72,414,30,COLOR,true)
	var base:=flip(STICK)
	var r:=147*scale_factor
	var edge:=Color(COLOR,opacity)
	page.draw_circle(base,r,Color(Color("08121e"),opacity*0.68))
	page.draw_arc(base,r,0,TAU,56,edge,4,true)
	for i in 8:
		var vector:=Vector2.from_angle(i*PI/4)
		page.draw_line(base+vector*r*0.78,base+vector*r*0.94,edge,7 if i%2==0 else 3,true)
	page.draw_circle(base+delta*0.68,r*0.42,Color(COLOR,opacity*0.74))
	var f=page.duel.sim.fighters[page.local_seat]
	for i in ACTIONS.size():
		var pos:=center(i)
		var radius:float=RADII[i]*scale_factor
		var pressed:=touches.values().any(func(t): return t.index==i)
		if i==8 and page.duel.sim.Oracle.trapped(page.duel.sim,f):
			page.draw_circle(pos,radius,Color(0.12,0.14,0.17,opacity))
			page.draw_arc(pos,radius-4,0,TAU,48,Color("66717f"),4,true)
			page.label("封锁",pos.x,pos.y+11,31*scale_factor,Color("aab9c7"),true)
			continue
		var cd:int=f.invert_cd if i==1 and f.id==6 else f.spec_cd if i==5 and f.id==6 else f.burst_cd if i==8 else (f.wrath_cd if i==1 and f.dragon else (f.summon_cd if i==6 and f.id==5 else 0))
		if cd>0:
			page.draw_circle(pos,radius,Color(0.12,0.14,0.17,opacity))
			page.draw_arc(pos,radius-4,-PI/2,-PI/2+TAU*(1.0-cd/(600.0 if i==5 else 480.0 if i==8 or f.id==6 else (300.0 if i==1 or f.dragon else 180.0))),48,Color("acb9c9"),6,true)
			page.label("%.1f"%(cd/60.0),pos.x,pos.y+11,32,Color("b6bac1"),true)
			continue
		var can_chase:bool=f.chase and (f.id!=6 or f.beads>0)
		var charged:bool=(i==7 and page.duel.sim.ultimate_ready(f)) or (i==8 and f.power>=100 and f.stun and f.combo) or (i==0 and can_chase)
		var lit:=pressed or charged
		var disabled:bool=(f.id==6 and (i==1 and f.beads<3 or i==6 and f.beads<1)) or (i==8 or i==6) and f.power<100 or i==7 and f.ring<1000 or i==1 and f.id==5 and not f.dragon and (f.power<300 or not page.duel.sim.allies[f.seat].is_empty())
		if i==6 and f.id==5 and not f.dragon:
			var foe=page.duel.sim.target(f)
			if not f.ground or not page.duel.sim.Twins.in_range(f,foe.x,foe.y): disabled=true
		if disabled: lit=false
		page.draw_circle(pos,radius,Color(Color("232834") if disabled else Color("ae3017") if lit else Color("0c1728"),opacity))
		page.draw_arc(pos,radius,0,TAU,48,Color(COLOR if lit or i>=6 else Color("d5e3eb"),opacity),6 if lit else 3,true)
		if i==7 and f.ring: page.draw_arc(pos,radius-8,-PI/2,-PI/2+TAU*f.ring/1000.0,48,Color("ff9634"),6,true)
		var title:String=NAMES[i]
		if i==0 and can_chase: title="追"
		if f.id==6 and i in [1,5,6,7]: title={1:"数牢",5:"聚珠",6:"投珠",7:"数域"}[i]
		if i==1 and f.id==5: title="冲拳" if f.dragon else "召唤"
		if i==6 and f.id==5: title="剑袭" if f.dragon else "通灵"
		var size:=int((50 if title.length()==1 else 33)*scale_factor)
		page.label(title,pos.x,pos.y+size*0.34,size,Color(Color('98a1ad') if disabled else Color.WHITE,minf(1,opacity+0.22)),true)
