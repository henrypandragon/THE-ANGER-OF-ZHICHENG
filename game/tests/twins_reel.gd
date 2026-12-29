extends "res://tests/showcase.gd"
const ULT=B.DOWN|B.I
const SCENES=[
	[180,1,750,false,950,{8:B.I,55:B.J,105:B.SPEC,128:B.J,141:B.J,157:B.J,172:B.U},{}],
	[400,4,260,false,950,{6:B.I,73:B.U,115:B.RIGHT|B.U,154:B.J},{46:B.L|B.O,110:B.J}],
	[585,0,820,false,379,{12:ULT,101:B.I,166:B.SPEC,179:B.J,201:B.DOWN|B.J},{2:B.U}],
	[830,2,160,true,560,{8:B.J,22:B.J,38:B.J,56:B.J,110:B.I,168:B.SPEC,181:B.J},{}],
	[1050,1,421,true,569,{14:ULT,272:B.I},{}]
]
var index:=-1
var log_events:={}
func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	if frame==0:
		app.data.music_level=0
		app.data.voice_level=0
		app.goto(App.Screen.ARCHIVE)
		app.pointer("hero5")
	if frame==80: app.toggle_form()
	if frame==140: app.toggle_form()
	if frame>=1380:
		print(log_events)
		verify(log_events.get("flurry",0)==6 and log_events.has("impact") and log_events.has("slam") and log_events.has("escape") and log_events.has("chase"),"reel events")
		app.shutdown()
		done=true
		return false
	if index+1<SCENES.size() and frame==SCENES[index+1][0]:
		index+=1
		var scene=SCENES[index]
		app.mode=Match.LOCAL
		app.picks=[5,scene[1]]
		app.new_match()
		app.duel.intro=0
		var pair=app.duel.sim.fighters
		pair[0].hp=scene[4]
		pair[0].dragon=scene[3]
		for n in 2:
			pair[n].x=960-(1-2*n)*scene[2]/2
			pair[n].power=300
			app.hp_lag[n]=float(pair[n].hp)
		for i in 50: app.rig.follow(pair[0],pair[1],false)
	if index>=0:
		var scene=SCENES[index]
		var t:int=frame-scene[0]
		app.advance_match(scene[5].get(t,0),scene[6].get(t,0))
		for e in app.duel.events:
			log_events[e.type]=log_events.get(e.type,0)+1
			if e.type in ["move","flurry","hit","slam","escape","wings","impact"]: print(frame," ",e.type," ",e.tag," ",e.n)
	if frame in [48,118,200,240,613,625,707,1078,1133,1230]: snap("twin_%d"%frame)
	frame+=1
	return false
