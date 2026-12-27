extends RefCounted
# Both seats resolve to masks before the simulation advances. Network adapters
# can replace either callable. Replay and rollback never re-query a device.
const Sim=preload("res://combat/simulation.gd")
var providers: Array=[Callable(),Callable()]
var sim
var inputs:Array=[]
var base:Dictionary={}
var snapshots:Dictionary={}
var sounds:Array=[]
const CHECKPOINT=60
const HISTORY=600

func _init(packs:Array,a:int,b:int,practice:=false):
	sim=Sim.new(packs,a,b,practice)
	base=sim.snapshot()

func advance()->void:
	submit(providers[0].call(sim),providers[1].call(sim))

func submit(a:int,b:int)->void:
	if inputs.size()%CHECKPOINT==0:
		snapshots[inputs.size()]=sim.snapshot()
		snapshots.erase(inputs.size()-HISTORY)
	inputs.append(Vector2i(a,b))
	sim.step(a,b)

func correct(index:int,pair:Vector2i)->void:
	assert(index>=0 and index<inputs.size())
	inputs[index]=pair
	var start:=index-index%CHECKPOINT
	if not snapshots.has(start): start=0
	sim.restore(snapshots.get(start,base))
	for i in range(start,inputs.size()):
		if i%CHECKPOINT==0 and i>=inputs.size()-HISTORY: snapshots[i]=sim.snapshot()
		sim.step(inputs[i].x,inputs[i].y)
	sim.events.clear()
