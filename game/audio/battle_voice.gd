extends AudioStreamPlayer
# One dialogue channel per match. Decisions follow simulation events. Never
# mutate the simulation, input recording, or the sound-effect channel pool.
signal line_started(seat:int, cue:String, clip:String)
var banks:Array=[]
var owner_seat:=-1
var line_id:=""
var cue_name:=""
var remaining:=0
var priority:=0
var ticks:=0
var pending:Array=[]
var next_allowed:={}
var entry:=false
var gain:=8

func clear_lines()->void:
	stop()
	stream_paused=false
	stream=null
	pending.clear()
	owner_seat=-1
	priority=0
	line_id=""
	cue_name=""
	remaining=0

func begin(duel)->void:
	clear_lines()
	banks.clear()
	next_allowed.clear()
	ticks=0
	entry=duel.intro>0
	for id in duel.ids:
		var book=duel.packs[id].get("voice")
		banks.append(book.new() if book!=null else null)

func play_line(seat:int,cue:String,clip:String)->void:
	var bank=banks[seat]
	var part:Array=bank.CLIPS[clip]
	owner_seat=seat
	line_id=clip
	cue_name=cue
	priority=bank.CUES[cue][0]
	stream=part[0]
	remaining=ceili(stream.get_length()*60)
	volume_db=float(part[1])+linear_to_db(gain*0.1)
	play()
	line_started.emit(seat,cue,clip)

func request(seat:int,cue:String)->void:
	if cue.is_empty() or not gain: return
	var bank=banks[seat]
	var rule:Array=bank.CUES[cue]
	# Mirror matches share cooldowns. Supers may take over a lesser line,
	# but neither a six-hit event nor a trade can start two voices at once.
	if priority>=rule[0] or ticks<next_allowed.get(cue,0): return
	clear_lines()
	next_allowed[cue]=ticks+rule[1]
	bank.played(cue)
	var clips:Array=rule[2]
	for i in range(1,clips.size()): pending.append([seat,cue,clips[i]])
	play_line(seat,cue,clips[0])

func clock_tick()->void:
	ticks+=1
	if remaining<=0: return
	remaining-=1
	if remaining>0: return
	if pending.is_empty():
		priority=0
		line_id=""
		cue_name=""
		owner_seat=-1
	else:
		var part:Array=pending.pop_front()
		play_line(part[0],part[1],part[2])

func advance(duel,level:int)->void:
	gain=level
	if gain<=0:
		if remaining: clear_lines()
		entry=false
		return
	clock_tick()
	if entry:
		entry=false
		if duel.intro>0:
			for seat in banks.size():
				if banks[seat]!=null and not banks[seat].opening().is_empty():
					request(seat,banks[seat].opening())
					break
	var picked:=""
	var best:=-1
	var speaker:=-1
	for e in duel.events:
		for seat in banks.size():
			var bank=banks[seat]
			if bank==null: continue
			var cue:String=bank.react(e,duel.sim,seat)
			if cue.is_empty() or ticks<next_allowed.get(cue,0): continue
			var rank:int=bank.CUES[cue][0]
			if rank>best:
				best=rank
				picked=cue
				speaker=seat
	if speaker>=0: request(speaker,picked)

func end_match(wins:Array)->void:
	if not gain or wins[0]==wins[1]: return
	var winner:=0 if wins[0]>wins[1] else 1
	var seat:=winner if banks[winner]!=null and not banks[winner].result(true).is_empty() else 1-winner
	var bank=banks[seat]
	if bank==null: return
	var cue:String=bank.result(winner==seat)
	if cue.is_empty(): return
	# Let the lethal attack's line, including the end of the hunt, finish
	# over the result screen before playing the outcome.
	if remaining and priority>=4:
		pending.append([seat,cue,bank.CUES[cue][2][0]])
	else:
		request(seat,cue)
