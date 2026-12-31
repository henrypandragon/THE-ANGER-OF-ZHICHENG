extends SceneTree
const App=preload("res://ui/main.gd")
const Scene=preload("res://ui/main.tscn")
const M=preload("res://modes/match.gd")
const B=M.B
var app
var display:=false
var out_dir:=ProjectSettings.globalize_path("res://../builds/qa/")
var failures:=0

func _initialize()->void: call_deferred("run")

func expect(ok:bool,desc:String)->void:
	if not ok:
		failures+=1
		push_error(desc)

func snap(id:String)->void:
	app.queue_redraw()
	await process_frame
	if display:
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		expect(img.save_png(out_dir+id+".png")==OK,id)

func key(code:int)->void:
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	app._input(e)

func click(x,y)->void:
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=Vector2(x,y)
	e.pressed=true
	app._input(e)

func run()->void:
	display=DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"isolated.cfg")
	app.data.keys=App.Profile.STANDARD.duplicate(true)
	root.add_child(app)
	await snap("home")
	click(250,322)
	expect(app.screen==App.Screen.OFFLINE,"offline menu")
	key(KEY_ENTER)
	expect(app.screen==App.Screen.PICK,"home to pick")
	await snap("choose")
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_LEFT)
	expect(app.picks==[1,2] and app.drivers==[-1,0],"swap and choose")
	key(KEY_DOWN)
	key(KEY_ENTER)
	expect(app.screen==App.Screen.DUEL and app.duel.mode==M.SOLO,"begin")
	await snap("intro")
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	await snap("pause")
	key(KEY_DOWN)
	key(KEY_ENTER)
	await snap("moves")
	key(KEY_ENTER)
	await snap("keys")
	key(KEY_F8)
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	await snap("poses")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	expect(app.screen==App.Screen.DUEL,"pause resume")
	app.advance_match(0,0)
	await snap("battle")
	var robot=M.Brain.new(0,2,458)
	var shots:={}
	for i in 25000:
		var mask=robot.sample(app.duel.sim)
		app.advance_match(mask,0)
		if app.screen==App.Screen.RESULT: break
		for e in app.duel.events:
			if e.type in ["parry","hit","finish","swing","block"] and not shots.has(e.type):
				shots[e.type]=1
				await snap(e.type)
		if app.duel.outro==54: await snap("ko")
	expect(app.screen==App.Screen.RESULT and 2 in app.duel.wins,"complete match")
	await snap("result")
	print("AI match: ",app.duel.wins," stats ",app.duel.stats[0])
	var baseline=app.duel.stats.duplicate(true)
	var disk=App.Profile.new(out_dir+"isolated.cfg")
	expect(disk.best(app.roster[1].id,0)>=M.Sim.breakdown(baseline[0])[2],"score persist")
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	expect(app.mode==M.REPLAY,"start replay")
	for i in 25000:
		app.advance_match(0,0)
		if app.screen==App.Screen.RESULT: break
	expect(app.screen==App.Screen.RESULT and app.duel.stats==baseline,"complete match replay")
	key(KEY_RIGHT)
	key(KEY_ENTER)
	expect(app.screen==App.Screen.HOME,"back to home")
	key(KEY_ENTER)
	key(KEY_DOWN)
	key(KEY_ENTER)
	app.pointer("start")
	expect(app.mode==M.LAB and app.duel.sim.training,"training init")
	key(KEY_F2)
	key(KEY_F4)
	for i in 72: app.advance_match(B.J if i%18==0 else 0,0)
	key(KEY_F4)
	key(KEY_F3)
	key(KEY_F5)
	for i in 30: app.advance_match(0,0)
	expect(app.duel.tape.size()==72 and app.duel.tape_i==30,"record dummy")
	key(KEY_F1)
	key(KEY_F3)
	key(KEY_F6)
	for i in 4: key(KEY_F7)
	expect(app.duel.sim.frame==4 and app.duel.paused_lab,"frame step")
	key(KEY_F6)
	for i in 22:
		app.advance_match(B.DOWN|B.I if i==0 else 0,0)
		if app.focus>0:
			await snap("special")
			break
	expect(app.focus>0,"finisher")
	key(KEY_F3)
	for i in 12:
		app.advance_match(B.U if i==0 else 0,0)
	await snap("training")
	key(KEY_ESCAPE)
	app.pointer("row4")
	app.pointer("row0")
	app.pointer("row0")
	app.pointer("driver1-")
	app.pointer("start")
	expect(app.duel.mode==M.LOCAL and app.duel.drivers==[-1,-1],"local mode")
	app.duel.intro=0
	key(KEY_A)
	key(KEY_LEFT)
	app.run_tick()
	expect(app.duel.sim.fighters[0].x<610 and app.duel.sim.fighters[1].x<1310,"both local seats")
	for i in 13000:
		app.advance_match(B.RIGHT|(B.J if i%15==0 else 0),0)
		if app.screen==App.Screen.RESULT: break
	expect(app.screen==App.Screen.RESULT,"local result")
	await snap("local")
	key(KEY_ESCAPE)
	app.pointer("row4")
	await snap("records")
	key(KEY_ESCAPE)
	app.pointer("row5")
	await snap("options")
	var last_volume=app.data.music_level
	app.pointer("row3")
	expect(App.Profile.new(out_dir+"isolated.cfg").music_level==(last_volume+1)%11,"music persist")
	var last_voice=app.data.voice_level
	app.pointer("row4")
	expect(App.Profile.new(out_dir+"isolated.cfg").voice_level==(last_voice+1)%11,"voice persist")
	app.pointer("row6")
	await snap("bindings")
	key(KEY_ENTER)
	key(KEY_Z)
	expect(App.Profile.new(out_dir+"isolated.cfg").keys[0][0]==KEY_Z,"saved key")
	key(KEY_ESCAPE)
	app.pointer("row8")
	expect(app.data.music_level==5 and app.data.voice_level==8 and app.data.keys[0][0]==KEY_A,"restore settings")
	app.picks=[0,1]
	app.mode=M.LOCAL
	app.new_match()
	app.duel.intro=0
	app.silent=false
	app.update_music(1.0)
	expect(app.music.playing and app.music.stream.loop_end>1000000,"looping score")
	var normal_db=app.music.volume_db
	app.focus=12
	app.update_music(0.1)
	expect(app.music.volume_db<=normal_db-18,"parry ducks music")
	app.silent=true
	app.update_music(0.1)
	expect(not app.music.playing,"stop music")
	app.duel.sim.fighters[0].x=804
	app.duel.sim.fighters[1].x=1116
	for i in 30: app.advance_match(0,0)
	await snap("versus")
	for i in 17: app.advance_match(B.U if i==0 else 0,0)
	await snap("lightning")
	app.new_match()
	app.duel.intro=0
	app.duel.sim.fighters[0].x=828
	app.duel.sim.fighters[1].x=998
	for i in 15:
		app.advance_match(B.J if i==0 else 0,B.O if i>=5 else 0)
		if app.focus>0: break
	expect(app.focus>0 and not app.dramatic,"perfect guard")
	for i in 4: app.advance_match(0,0)
	await snap("defense")
	app.mode=M.LAB
	app.new_match()
	# Exercise the cut-in after the defender has spent her automatic counter.
	app.duel.sim.fighters[1].eye_cd=540
	for i in 30:
		app.advance_match(B.DOWN|B.I if i==0 else 0,0)
		if app.focus>0: break
	expect(app.focus>0 and app.dramatic and app.focus_who==0,"Sasuke cut-in")
	await snap("sasuke")
	app.new_match()
	app.duel.sim.fighters[0].x=405
	app.duel.sim.fighters[0].y=M.Sim.LEDGES[0].position.y
	for i in 32:
		app.advance_match(B.K if i in [0,15] else 0,0)
		if app.duel.sim.fighters[0].y<=240: break
	expect(app.duel.sim.fighters[0].y<250 and app.rig.zoom<0.81,"upper platform camera")
	await snap("jump")
	key(KEY_TAB)
	await snap("skills")
	key(KEY_F8)
	app.gallery_frame=6
	await snap("runner")
	key(KEY_TAB)
	app.pointer("clipdance")
	key(KEY_R)
	app.gallery_frame=9
	expect(app.gallery_ids().size()==16 and app.gallery_dir==-1,"dance gallery")
	await snap("dance_gallery")
	app.pointer("clipwalk")
	expect(app.gallery_ids().size()==8 and app.gallery_frame==0,"walk gallery")
	await snap("walk_gallery")
	app.pointer("clipexecution")
	expect(app.gallery_ids().size()==8,"reference poses")
	app.gallery_frame=2
	await snap("grip_gallery")
	app.gallery_frame=7
	await snap("salvo_gallery")
	app.mode=M.LOCAL
	app.new_match()
	app.duel.intro=0
	var prev:=2.0
	for scenario in [["near",245],["mid",1050],["far",1920],["whole",M.Sim.MAX_X-M.Sim.MIN_X]]:
		var distance:int=scenario[1]
		app.duel.sim.fighters[0].x=960-distance/2
		app.duel.sim.fighters[1].x=960+distance/2
		for i in 60:
			app.advance_match(0,0)
			for actor in app.duel.sim.fighters:
				var px:float=app.rig.project(Vector2(actor.x,actor.y)).x
				expect(px>=79 and px<=1841,"camera safety")
		expect(app.rig.zoom<prev-0.1,"camera tracks separation")
		prev=app.rig.zoom
		print("Camera ",scenario[0]," gap ",distance," zoom ",prev)
		await snap("camera_"+scenario[0])
	expect(prev<0.4,"full-stage view")
	app.mode=M.LAB
	app.new_match()
	for i in 60: app.advance_match(0,0)
	expect(app.rig.zoom>1.16,"distance framing also works in training")
	key(KEY_F2)
	await snap("lab_close")
	print("UI TEST END failures=",failures)
	quit(failures)
