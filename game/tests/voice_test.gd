extends SceneTree
const App=preload("res://ui/main.gd")
const Scene=preload("res://ui/main.tscn")
const Motion=preload("res://ui/fighter_motion.gd")
const Bank=preload("res://characters/val_voice.gd")
const B=App.B
var app
var speech
var duel
var failures:=0
var checks:=0
var heard:={}
var history:Array=[]

func _initialize(): call_deferred("run")
func expect(ok:bool,reason:String)->void:
	checks+=1
	if ok: return
	push_error(reason)
	failures+=1

func start(ids:Array=[1,0],entry:=false)->void:
	app.picks=ids
	app.mode=App.Match.LOCAL
	app.new_match()
	duel=app.duel
	if not entry: duel.intro=0
	history.clear()

func log_line(seat:int,_cue:String,id:String)->void:
	history.append(id)
	heard[id]=true
	expect(duel.ids[seat]==1,"wrong speaker")
	expect(speech.stream.get_length()>0.4 and speech.pitch_scale==1.0,"bad stream "+id)

func send(kind:String,seat:int,n:=0)->void:
	duel.events=[{"type":kind,"who":seat,"n":n}]
	speech.advance(duel,8)
	duel.events.clear()

func wait_ticks(ticks:int)->void:
	for i in ticks: speech.clock_tick()

func run()->void:
	app=Scene.instantiate()
	app.test_mode=true
	app.data=App.Profile.new(ProjectSettings.globalize_path("res://../builds/qa/voicetest.cfg"))
	root.add_child(app)
	# Let the audio driver run before scheduling the rapid sequence of
	# playback/stop pairs exercised below.
	await create_timer(0.12).timeout
	speech=app.speech
	speech.line_started.connect(log_line)
	start([1,0],true)
	app.advance_match(0,0)
	expect(history==["09-01"],"single opening")
	app.goto(App.Screen.PAUSE)
	expect(speech.stream_paused,"pause dialogue")
	app.goto(App.Screen.DUEL)
	expect(not speech.stream_paused,"resume dialogue")
	app.goto(App.Screen.HOME)
	expect(not speech.playing and not speech.remaining,"menu stop")
	start([0,0],true)
	send("move",1,19)
	send("finish",0,54)
	expect(history.is_empty(),"only voiced roster")
	start([1,1],true)
	app.advance_match(0,0)
	expect(history==["09-01"],"mirror opening")
	send("finish",1,54)
	send("finish",0,54)
	expect(history==["09-01","07-1"] and speech.owner_seat==1,"simultaneous super")
	start()
	send("hit",0,80)
	send("hit",0,90)
	expect(history==["11-2"],"hurt repeat lock")
	send("parry",0)
	wait_ticks(170)
	send("parry",0)
	expect(history==["11-2","08"],"perfect parry lock")
	start()
	send("block",0)
	send("block",0)
	send("block",0)
	expect(history==["10-01","10"],"sustained block")
	start()
	send("break",0)
	send("break",1)
	expect(history==["12-01","06-4-01"],"guard breaks")
	start()
	send("move",0,19)
	wait_ticks(120)
	expect(history==["BR4-2","BR4-4"],"paired challenge")
	start()
	send("move",0,16)
	send("move",0,20)
	send("move",0,21)
	expect(history.is_empty(),"no voice on a miss")
	duel.sim.fighters[0].act=16
	send("hit",1,104)
	duel.sim.fighters[0].act=20
	send("hit",1,212)
	wait_ticks(130)
	expect(history==["BR5-2-01","06-1","06-3"],"shot and hunt")
	send("finish",0,54)
	for i in 5: send("flurry",1,54)
	wait_ticks(410)
	send("finish",0,54)
	expect(history.slice(-2)==["07-1","07-2"],"two executions alternate")
	speech.end_match([2,0])
	expect(speech.line_id=="07-2","no interruption on win")
	wait_ticks(350)
	expect(speech.line_id=="09","win after final line")
	start([0,1])
	duel.sim.fighters[1].hp=350
	send("finish",1,54)
	expect(history==["07-2"],"low health alternate")
	wait_ticks(340)
	speech.end_match([2,0])
	expect(speech.line_id=="14-1","loss")
	speech.advance(duel,0)
	expect(not speech.remaining and not speech.playing,"voice muted")
	expect(heard.size()==Bank.CLIPS.size(),"all assets reachable")
	app.mode=App.Match.LAB
	app.picks=[1,0]
	app.new_match()
	duel=app.duel
	app.advance_match(B.DOWN|B.I,0)
	for t in 23: app.advance_match(0,0)
	expect(speech.line_id=="07-1","lab super")
	app.press(KEY_F6)
	expect(speech.stream_paused,"lab pause")
	app.press(KEY_F3)
	expect(not speech.playing and speech.pending.is_empty(),"lab reset")
	var pack=app.roster[1]
	for id in [13,16,17,18,22]:
		var move=pack.moves[id]
		for age in move.start+move.active+move.end:
			var cel=Motion.attack({"act":id,"age":age,"ground":id!=18},pack)
			expect(cel!=4 and cel!=pack.sequences.fire[3],"recoil returned, move %d age %d"%[id,age])
	app.dossier=1
	app.choose_group("fire")
	expect(app.gallery_ids().size()==3,"no recoil in fire gallery")
	app.choose_group("base")
	expect(not app.gallery_ids().has(4),"no old recoil in gallery")
	print("VOICE TEST clips=",heard.size()," checks=",checks," failures=",failures)
	app.silent=true
	speech.clear_lines()
	app.hush()
	app.music.stop()
	await create_timer(0.45).timeout
	quit(1 if failures else 0)
