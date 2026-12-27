extends "res://tests/showcase.gd"
# Seed only the start of each exchange. All speech comes through real
# combat events, including the parry and both versions of the finisher.
var logged:Array=[]
var expected:=["08","BR4-2","BR4-4","BR5-2-01","06-1","06-3","07-1","07-2"]

func at_line(seat:int,cue:String,clip:String)->void:
	logged.append(clip)
	verify(app.duel.ids[seat]==1,"dialogue on wrong actor")
	verify(not app.speech.stream_paused and app.speech.playing,"voice not playing")
	print("VOICE ",frame," ",seat," ",cue," ",clip," ",app.speech.volume_db)

func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	var one:=0
	var two:=0
	if frame==0:
		app.silent=false
		app.speech.line_started.connect(at_line)
		reset(1,800,1000)
	if frame==18: two=B.J
	if frame>=22 and frame<27: one=B.O
	if frame==38: one=B.RIGHT|B.U
	if frame>=101 and frame<132: two=B.LEFT
	if frame in [132,149]: one=B.J
	if frame==190: reset(1,1170,735)
	if frame==205: one=B.I
	if frame>=278 and frame<326: one=B.LEFT
	if frame==333: one=B.J
	if frame==352: one=B.UP|B.J
	if frame==410: reset(1,500,1090)
	if frame==435: one=B.RIGHT|B.U
	if frame>=498 and frame<540: one=B.RIGHT
	if frame in [545,559]: one=B.J
	if frame==594: reset(1,800,1060)
	if frame==618: one=B.UP|B.I
	if frame>=705 and frame<742: one=B.RIGHT
	if frame==781: one=B.U
	if frame==845: reset(1,690,1210)
	if frame>=848 and frame<875: one=B.RIGHT
	if frame==880: one=B.DOWN|B.I
	if frame>=1056 and frame<1113: one=B.RIGHT
	if frame in [1116,1133,1150,1171]: one=B.J
	if frame==1210: one=B.U
	if frame==1306:
		reset(0,670,1340)
		app.duel.sim.fighters[1].hp=300
	if frame>=1310 and frame<1354: two=B.LEFT
	if frame==1362: two=B.DOWN|B.I
	if frame>=1530 and frame<1580: two=B.LEFT
	if frame in [1585,1601,1618,1636]: two=B.J
	if frame==1672: two=B.U
	if frame==1750:
		verify(expected==logged,"cue order "+str(logged))
		verify(not app.speech.remaining,"last voice truncated")
		print("VOICE SHOW failures=",errors)
		app.shutdown()
		done=true
		return false
	app.advance_match(one,two)
	frame+=1
	return false
