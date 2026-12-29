extends "res://tests/showcase.gd"
# Each beat starts from the real positions and resources left by the last one.
# No writes to either fighter, the camera or the match clock.
const BOOK=[
	["air","blade","eye","hunt","step","sword","mark","air","dance"],
	["summon","launch","hunt","step","blade","clash","eye","pierce","land","box","gun","pierce","gun","duet","rage"],
	["step","sword","eye","mark","summon","blade","air","land","pierce","gun","rage","dance"]
]
var plan:Array
var act:=""
var tick:=0
var idx:=-1
var shots:={}
var result_ticks:=0
var lines:=[]
var round_id:=0
var change:=false

func voice(_seat,cue,clip)->void:
	lines.append(clip)
	print(frame," voice ",cue," ",clip," ",app.speech.remaining)

func ready(f)->bool:
	return f.act<0 and not f.lock and not f.stun and not f.dash and not f.down and f.ground

func duo(sim)->Vector2i:
	if sim.freeze or not sim.dance.is_empty(): return Vector2i.ZERO
	var v=sim.fighters[0]
	var g=sim.fighters[1]
	var x:=B.RIGHT if g.x>=v.x else B.LEFT
	var y:=B.LEFT if x==B.RIGHT else B.RIGHT
	var gap:int=absi(g.x-v.x)
	var r:int=app.duel.round_no
	if act=="" or change:
		if not (ready(v) and ready(g)):
			if ready(v) and gap>407: return Vector2i(x,0)
			if ready(g) and gap>407: return Vector2i(0,y)
			return Vector2i.ZERO
		change=false
		idx+=1
		act=plan[idx] if idx<plan.size() else ("rage" if r==2 else "dance")
		if act=="land" and not sim.can_transform(g): act="gun"
		if act=="dance" and v.power<300: act="pierce"
		if act=="duet" and g.power<300: act="box"
		tick=-1
		print(frame," ",r,".",idx," ",act," ",v.hp,"/",g.hp,"  ",v.power,"/",g.power," d",gap," eye",v.eye_cd)
	if tick<0:
		var reach:int={"eye":415,"pierce":560,"gun":712,"sword":159,"hunt":163,"blade":420,"step":392,"launch":147,"air":152,"clash":159,"mark":421,"pair":157,"box":157,"duet":435,"dance":466}.get(act,5000)
		if gap>reach: return Vector2i(x,y)
		tick=0
	var n:=tick
	tick+=1
	var a:=0
	var b:=0
	match act:
		"eye":
			if n<26: a=B.O
			if n==4: b=y|B.U
			if v.window and ready(v): a=x|B.U
			if v.act==22 and v.connected and v.confirm==0: a=B.U
			if n>29: change=true
		"mark":
			if n==0: a=B.I
			if n<=10: b=y
			if v.chase and v.act==19: a=B.J
			if v.crossing and v.age>=13 and v.act>=0: a=B.J
			if v.act==0 and v.connected and not v.confirm: a=B.DOWN|B.U
			if n>=44: change=true
		"summon":
			if n==1: b=B.I
			if n>=2 and n<25: a=x
			if n==35: b=B.J
			if r==3 and n>=45 and n<49: a=B.O
			if n>=63: change=true
		"hunt","sword","box","pair","clash":
			var lead= v if act in ["hunt","clash"] else g
			var m:=B.J if n==1 else 0
			if lead.act in [0,1,2] and lead.connected and not lead.confirm:
				m=B.HEAVY if act=="hunt" and lead.act==1 else B.J
			if act=="pair" and lead.act==1:
				m=0
				change=true
			if lead.act==2 and act=="sword" and lead.connected and not lead.confirm: m=B.UP|B.U
			if act in ["hunt","clash"]: a=m
			else: b=m
			if act=="clash" and n==1: b=B.J
			if n>6 and (ready(lead) or lead.act in [3,20,14] or lead.stun): change=true
		"launch","air":
			var m:=B.LAUNCH if n==0 else 0
			var lead=v if act=="launch" else g
			if lead.act==4 and lead.connected: m=B.K
			if not lead.ground and lead.act<0 and n>15: m=B.J
			if lead.act in [8,9] and lead.connected and not lead.confirm: m=B.J
			if act=="launch": a=m
			else: b=m
			if n>45: change=true
		"pierce","gun","blade":
			if n==0:
				if act=="pierce": a=x|B.U
				elif act=="gun": a=B.U
				else: b=y|B.U
			if n<10:
				if act=="blade": a=x
				else: b=y
			if n>15: change=true
		"step":
			if n==0: b=B.SPEC
			if n==12: b=y|B.U
			if n<6: a=x
			if n>=20: change=true
		"land","dance","duet","rage":
			if n==2:
				if act=="dance": a=B.DOWN|B.I
				else: b=B.I if act=="rage" and g.power>=100 else (B.DOWN|B.I if act!="rage" else y|B.U)
			if act=="land" and r==3 and n>=10: a=B.O
			if act=="land" and r==2: a=B.O
			if act=="rage" and r==3 and n>=15: a=B.O
			if act=="duet" and n<17: a=x
			if n>26: change=true
	return Vector2i(a,b)

func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	if frame==0:
		app.data.music_level=0
		app.data.voice_level=10
		app.data.levels[0]=7
		app.silent=false
		app.speech.line_started.connect(voice)
		app.mode=Match.LOCAL
		app.picks=[1,5]
		app.new_match()
	if app.duel.done:
		result_ticks+=1
		if result_ticks>=135 and not app.speech.remaining:
			print("RESULT ",frame," ",app.duel.wins," ",shots," ",lines)
			verify(shots.get("impact",0)==2 and shots.get("slam",0)==2,"summon and transformation in both rounds")
			verify(app.duel.wins==[2,1] and shots.get("eye",0)>=4 and shots.get("finish",0)==3,"2-1 / four reads and three ultimates")
			for clip in ["08","BR4-2","BR5-2-01","06-1","06-3","07-1","07-2"]: verify(clip in lines,"missing "+clip)
			app.shutdown()
			done=true
		return false
	if frame>=6500:
		print("TIMEOUT ",app.duel.wins)
		quit(1)
		return false
	var r:int=app.duel.round_no
	if round_id!=r:
		round_id=r
		plan=BOOK[r-1]
		act=""
		idx=-1
	var input:=Vector2i.ZERO
	if not app.duel.intro and not app.duel.outro: input=duo(app.duel.sim)
	app.advance_match(input.x,input.y)
	for e in app.duel.events:
		if e.type=="parry" and e.tag=="预知眼": shots["eye"]=shots.get("eye",0)+1
		if e.type in ["parry","finish","impact","palm","escape","slam","hit"]:
			shots[e.type]=shots.get(e.type,0)+1
			print(frame," ",e.who," ",e.type," ",e.tag," ",e.n)
	frame+=1
	return false
