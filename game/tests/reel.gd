extends "res://tests/showcase.gd"
# A complete local first-to-two, from the game's own countdown through K.O.
const Keys=preload("res://tests/reel_keys.gd")
var seen:={}
var voiced:=[]
var ready_to_close:=false
var current_round:=0

func line_started(slot:int,_cue:String,clip:String)->void:
	verify(slot==1,"non-Valencina voice")
	voiced.append(clip)
	print("REEL line at ",frame," ",clip)

func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	if frame==0:
		app.mode=Match.LOCAL
		app.picks=[0,1]
		app.silent=false
		app.speech.line_started.connect(line_started)
		app.new_match()
	var m=app.duel
	if ready_to_close or frame>=3500 or m.done:
		for clip in ["06-1","06-3","07-1","07-2","08","BR4-2","BR5-2-01"]:
			verify(voiced.has(clip),"missing voice "+clip)
		for event in ["parry","break","escape","warp","detonate","finish"]:
			verify(seen.has(event),event+" missing")
		verify(m.wins==[1,2] and m.round_no==3,"three rounds")
		verify(frame>1800 and frame<3500,"runtime")
		print("REEL ",frame," ",m.wins," ",seen," failures=",errors)
		app.shutdown()
		done=true
		return false
	if current_round!=m.round_no:
		current_round=m.round_no
		print("REEL round ",current_round," at ",frame)
	var buttons:=Vector2i.ZERO
	if m.intro==0 and m.outro==0:
		buttons=Keys.sample(m.sim,current_round-1)
	app.advance_match(buttons.x,buttons.y)
	for e in m.events:
		seen[e.type]=seen.get(e.type,0)+1
	if m.outro==93: print("REEL KO at ",frame," winner ",m.sim.result)
	if 2 in m.wins and m.outro==2: ready_to_close=true
	frame+=1
	return false
