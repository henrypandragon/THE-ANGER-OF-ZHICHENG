extends RefCounted
# No peer can submit a serialized game state. The host stamps both inputs and
# retains the ordered log. The guest predicts at most 10 unconfirmed ticks.
const Match=preload("res://modes/match.gd")
const Room=preload("res://net/room.gd")
const MASK=10239 # directions and buttons 0..10 plus heavy bit 13
enum { PICK=1, START, INPUT, FRAME, SYNC, RESULT }
signal started
signal finished
var room=Room.new()
var roster:Array
var picks:=[0,1]
var ready:=[false,false]
var game
var confirmed
var playing:=false
var generation:=0
var backlog:Array=[]
var logbook:=PackedInt32Array()
var ack:=0
var seq:=0
var remote_mask:=0
var local_inputs:={}
var dirty:=false
var recovered:=true
var waiting:=0
var last_seq:=0

func _init(packs:Array):
	roster=packs
	room.connected.connect(on_link)
	room.message.connect(receive)

func packet(op:int,a:=0,b:=0,c:=0)->void:
	var d:=PackedByteArray()
	d.resize(13)
	d[0]=op
	d.encode_u32(1,a)
	d.encode_u32(5,b)
	d.encode_u32(9,c)
	room.send(d)

func on_link()->void:
	backlog.clear()
	remote_mask=0
	recovered=false
	announce()
	if room.seat: packet(SYNC,generation,confirmed.serial if confirmed else 0)

func announce()->void:
	packet(PICK,picks[room.seat],int(ready[room.seat]))

func choose(index:int,locked:bool)->void:
	if playing or index<0 or index>=roster.size(): return
	picks[room.seat]=index
	ready[room.seat]=locked
	announce()

func can_start()->bool:
	return not room.seat and room.live and recovered and not playing and ready[0] and ready[1]

func begin()->void:
	if not can_start(): return
	generation+=1
	var seed_value:=randi_range(1,0xffffff)
	packet(START,generation,picks[0]|(seed_value<<8),picks[1])
	setup(seed_value)

func setup(seed_value:int)->void:
	game=Match.new(roster,picks,1,Match.LOCAL,[],seed_value)
	confirmed=Match.new(roster,picks,1,Match.LOCAL,[],seed_value) if room.seat else game
	ready=[false,false]
	logbook.clear()
	backlog.clear()
	local_inputs.clear()
	playing=true
	recovered=true
	dirty=false
	seq=0
	last_seq=0
	ack=0
	remote_mask=0
	waiting=0
	started.emit()

func receive(d:PackedByteArray)->void:
	if d.size()!=13: return
	var a:=d.decode_u32(1)
	var b:=d.decode_u32(5)
	var c:=d.decode_u32(9)
	match d[0]:
		PICK:
			if a<roster.size() and not playing:
				picks[1-room.seat]=a
				ready[1-room.seat]=b==1
		START:
			var seed_value:=b>>8
			b&=255
			if not seed_value or not room.seat or playing or b>=roster.size() or c>=roster.size() or a<=generation: return
			generation=a
			picks=[b,c]
			setup(seed_value)
		INPUT:
			if room.seat or not playing or a!=generation or b<=last_seq or c&~MASK: return
			if backlog.size()<30:
				backlog.append(Vector2i(b,c))
				last_seq=b
		FRAME:
			if not room.seat or not playing or a!=confirmed.serial+1 or c&~(MASK|(MASK<<14)): return
			ack=b
			remote_mask=c&16383
			confirmed.step(remote_mask,c>>14)
			dirty=true
		SYNC:
			if room.seat:
				recovered=true
				local_inputs.clear()
				dirty=playing
			else:
				if generation>0 and (playing or generation==a):
					if generation!=a:
						packet(START,generation,game.ids[0]|(game.seed_base<<8),game.ids[1])
						b=0
					for n in range(b,logbook.size()): packet(FRAME,n+1,ack,logbook[n])
					if game.done: packet(RESULT,generation)
				packet(SYNC,generation)
				recovered=true
		RESULT:
			if room.seat and playing and a==generation and confirmed.done:
				game=confirmed
				playing=false
				finished.emit()

func reconcile()->void:
	if not dirty: return
	dirty=false
	for i in local_inputs.keys():
		if i<=ack: local_inputs.erase(i)
	if game.round_no!=confirmed.round_no: game.begin_round()
	game.sim.restore(confirmed.sim.snapshot())
	for key in ["intro","outro","serial","round_no","done"]:
		game.set(key,confirmed.get(key))
	for key in ["stats","wins","last_combo","combo_until"]:
		game.set(key,confirmed.get(key).duplicate(true))
	game.events.assign(confirmed.events)
	game.session.inputs.clear()
	var skip:=maxi(0,local_inputs.size()-10)
	for mask in local_inputs.values():
		if skip:
			skip-=1
			continue
		game.step(remote_mask,mask)

func step(mask:int)->bool:
	if not playing or not room.live or not recovered: return false
	mask&=MASK
	if room.seat:
		if local_inputs.size()<60:
			seq+=1
			local_inputs[seq]=mask
			packet(INPUT,generation,seq,mask)
		if dirty: reconcile()
		elif game.serial<confirmed.serial+10: game.step(remote_mask,mask)
		else: return false
	else:
		if not backlog.is_empty():
			var v:Vector2i=backlog.pop_front()
			remote_mask=v.y
			ack=v.x
			waiting=0
			# Avoid a permanent extra frame of delay for each brief packet gap.
			while backlog.size()>2 and backlog.front().y==remote_mask:
				ack=backlog.pop_front().x
		else:
			waiting+=1
			if waiting>6: remote_mask=0
		game.step(mask,remote_mask)
		var packed:=mask|(remote_mask<<14)
		logbook.append(packed)
		packet(FRAME,game.serial,ack,packed)
		if game.done:
			packet(RESULT,generation)
			playing=false
			finished.emit()
	return true
