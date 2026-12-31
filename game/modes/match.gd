extends RefCounted
const Sim=preload("res://combat/simulation.gd")
const Session=preload("res://combat/session.gd")
const Brain=preload("res://combat/brain.gd")
const B=preload("res://combat/buttons.gd")
enum { SOLO, LAB, LOCAL, REPLAY, ENDLESS }
const CHUNK=600
const KEEP=30
const TIERS=["简单","普通","困难","大师"]
const DUMMIES=["木桩","防守","跳跃","反击","电脑","回放"]
var mode:int
var packs:Array
var ids:Array
var tier:int
var session
var sim
var brain
# -1 selects a human, 0..3 select the AI tier for that side.
const HUMAN=-1
var drivers:=[HUMAN,HUMAN]
var left_brain
var spectator:=false
var human_seat:=0
var wins:=[0,0]
var stats:=[]
var round_no:=0
var intro:=0
var outro:=0
var done:=false
var archive:Array=[]
var timeline:Array=[]
var dummy:=0
var box_view:=false
var paused_lab:=false
var recording:=false
var tape:Array=[]
var tape_i:=0
var history:Array=[]
var key_labels:Array=[]
var held:=0
var serial:=0
var trail:Array=[]
var player_masks:=[0,0]
var events:Array=[]
var seed_base:=0
var last_combo:=[0,0]
var combo_until:=[0,0]

func _init(roster:Array,pick:Array,difficulty:int,kind:int,source:Array=[],shared_seed:=0,seats:Array=[]):
	packs=roster
	ids=pick.duplicate()
	tier=2 if kind==ENDLESS else difficulty
	mode=kind
	if kind in [SOLO,ENDLESS,LAB]: drivers[1]=tier
	if kind==SOLO and not seats.is_empty():
		drivers=seats.duplicate()
		var humans:=drivers.count(HUMAN)
		spectator=humans==0
		if humans==1:
			human_seat=drivers.find(HUMAN)
			tier=drivers[1-human_seat]
		else:
			mode=LOCAL
	archive=source if kind==REPLAY else []
	stats=[Sim.blank(),Sim.blank()]
	seed_base=shared_seed if shared_seed>0 else randi_range(1,0xffffff)
	begin_round()

func begin_round()->void:
	round_no+=1
	session=Session.new(packs,ids[0],ids[1],mode==LAB)
	sim=session.sim
	var roll_seed:=seed_base+round_no*100003
	if mode==REPLAY:
		roll_seed=archive[round_no-1].seed if archive[0] is Dictionary and archive[0].has("seed") else sim.crit_seed
	sim.seed_crits(roll_seed)
	session.base=sim.snapshot()
	if mode==ENDLESS:
		sim.endless=true
		sim.fighters[1].power=300
	if mode==LAB:
		sim.fighters[0].x=807
		sim.fighters[1].x=996
		session.base=sim.snapshot()
		round_no=1
	left_brain=Brain.new(0,drivers[0],seed_base+round_no+65537) if drivers[0]>=0 else null
	brain=Brain.new(1,drivers[1],seed_base+round_no) if drivers[1]>=0 else null
	session.providers=[human_one,opponent]
	if mode==REPLAY:
		if archive[0] is Dictionary:
			if archive[0].has("state"): sim.restore(archive[0].state)
			else: timeline=archive[round_no-1].inputs
		else: timeline=archive[round_no-1]
	intro=0 if mode==LAB else (88 if mode!=REPLAY else 34)
	outro=0
	tape_i=0
	history.clear()
	held=0
	trail.clear()
	events.clear()
	last_combo=[0,0]
	combo_until=[0,0]

func human_one(_state)->int:
	if left_brain: return left_brain.sample(_state)
	if recording: return 0
	return player_masks[0]

func opponent(state)->int:
	if drivers[1]==HUMAN: return player_masks[1]
	if mode==LAB:
		if recording:
			tape.append(player_masks[0])
			if tape.size()>=600: stop_record()
			return player_masks[0]
		match dummy:
			0: return 0
			1: return B.O
			2: return B.K if state.frame%48==0 else 0
			3:
				var other=state.fighters[1]
				if other.window: return (B.LEFT if other.dir<0 else B.RIGHT)|B.U
				return B.J if state.frame%38==0 else 0
			5:
				if tape.is_empty(): return 0
				var value:int=tape[tape_i]
				tape_i=(tape_i+1)%tape.size()
				return value
	return brain.sample(state)

func stop_record()->void:
	recording=false
	dummy=5 if not tape.is_empty() else 0
	tape_i=0

func training_key(key:int)->void:
	if mode!=LAB: return
	match key:
		KEY_F1:
			recording=false
			dummy=(dummy+1)%(DUMMIES.size() if not tape.is_empty() else DUMMIES.size()-1)
			tape_i=0
		KEY_F2: box_view=not box_view
		KEY_F3:
			recording=false
			begin_round()
		KEY_F4:
			if recording: stop_record()
			else:
				tape.clear()
				recording=true
				paused_lab=false
		KEY_F5:
			if tape.size():
				stop_record()
				paused_lab=false
		KEY_F6: paused_lab=not paused_lab

func step(a:int,b:int,by_frame:=false)->void:
	events.clear()
	if done or (paused_lab and not by_frame): return
	serial+=1
	if intro:
		intro-=1
		return
	if outro:
		outro-=1
		if not outro:
			if sim.endless or 2 in wins or (mode==REPLAY and round_no>=archive.size()): done=true
			else: begin_round()
		return
	player_masks=[a,b]
	if mode==ENDLESS:
		if sim.frame%CHUNK==0:
			if archive.size()==KEEP: archive.pop_front()
			archive.append({"state":sim.snapshot(),"inputs":PackedInt32Array()})
		var bot:=opponent(sim)
		archive.back().inputs.append(a|(bot<<14))
		sim.step(a,bot)
	elif mode==REPLAY and sim.endless:
		var offset:int=sim.frame-archive[0].state.frame
		var packed:int=archive[offset/CHUNK].inputs[offset%CHUNK]
		sim.step(packed&16383,packed>>14)
	elif mode==REPLAY:
		if sim.frame>=timeline.size():
			done=true
			return
		var pair=timeline[sim.frame]
		sim.step(pair.x,pair.y)
	elif mode==LAB:
		sim.step(human_one(sim),opponent(sim))
		if a and a!=held:
			history.push_front(B.describe(a,key_labels))
			if history.size()>6: history.pop_back()
		held=a
	else:
		session.advance()
	events.assign(sim.events)
	for f in sim.fighters:
		if f.combo>0:
			last_combo[1-f.seat]=f.combo
			combo_until[1-f.seat]=serial+38
	if sim.result>=0:
		if sim.result<2: wins[sim.result]+=1
		for i in 2:
			for k in sim.score[i]:
				if k=="seen": continue
				if k in ["best","peak"]: stats[i][k]=maxi(stats[i][k],sim.score[i][k])
				else: stats[i][k]+=sim.score[i][k]
		if mode not in [ENDLESS,REPLAY]: archive.append({"inputs":session.inputs,"seed":sim.crit_seed})
		outro=93

func recap()->Dictionary:
	return {"drivers":drivers.duplicate(),"human_seat":human_seat,"spectator":spectator,"elapsed":sim.elapsed,"ids":ids.duplicate(),"tier":tier,"archive":archive,"mode":mode,"wins":wins.duplicate(),"stats":stats.duplicate(true)}
