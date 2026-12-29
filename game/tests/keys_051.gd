extends "res://tests/ui_run.gd"
const Profile=App.Profile

func run()->void:
	display=DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	var path=out_dir+"key_migration.cfg"
	var old=[KEY_A,KEY_D,KEY_W,KEY_S,KEY_J,KEY_K,KEY_L,KEY_U,KEY_I,KEY_O,KEY_SPACE]
	var cfg=ConfigFile.new()
	cfg.set_value("settings","bindings",[old,Profile.PAD2])
	cfg.set_value("records","brass_0",1234)
	cfg.save(path)
	app.data=Profile.new(path)
	expect(app.data.keys==Profile.STANDARD and app.data.best("brass",0)==1234,"legacy stock bindings and records")
	var previous=Profile.STANDARD.duplicate(true)
	previous[0][6]=KEY_L
	previous[0][9]=KEY_K
	expect(Profile.read_bindings(previous)==Profile.STANDARD,"upgrade previous default K/L")
	app.data.rebind(0,6,KEY_L)
	expect(Profile.new(path).keys[0][9]==KEY_K,"preserve manual swap after migration")
	app.data.rebind(0,6,KEY_K)
	var custom=old.duplicate()
	custom[0]=KEY_Q
	var migrated=Profile.read_bindings([custom,Profile.PAD2])
	expect(migrated[0][0]==KEY_Q and migrated[0][2]!=KEY_Q and migrated[1]==Profile.PAD2,"avoid conflicts")
	app.data.rebind(0,12,KEY_T)
	expect(Profile.new(path).keys[0][12]==KEY_T,"new shortcut persistence")
	app.data.rebind(0,12,KEY_R)
	root.add_child(app)
	app.picks=[1,0]
	app.dossier=1
	app.mode=M.LAB
	app.goto(App.Screen.KEYS)
	await snap("keys051")
	app.goto(App.Screen.MOVES)
	app.guide_page=1
	await snap("guide051")
	expect(app.translate_keys("上 J → K → 上 U → 上 I → O")=="Q → W → E → R → L","combo instructions")
	expect(app.translate_keys("O + 后 J")=="L + 后 J","guard label")
	for id in app.roster.size():
		app.picks=[id,0]
		for entry in [[KEY_Q,4],[KEY_E,14],[KEY_R,-1]]:
			app.new_match()
			key(entry[0])
			app.run_tick()
			expect(app.duel.sim.fighters[0].act==entry[1],"shortcut "+str(entry))
			expect(app.duel.history[0]==OS.get_keycode_string(entry[0]),"training keys")
	app.new_match()
	key(KEY_O)
	expect(not app.held_edges[0] and not app.held_edges[1],"O free")
	key(KEY_W)
	app.run_tick()
	var f=app.duel.sim.fighters[0]
	expect(f.vy<0 and not f.ground,"instant jump")
	app.run_tick()
	key(KEY_W)
	app.run_tick()
	expect(f.air==0,"second jump")
	app.new_match()
	f=app.duel.sim.fighters[0]
	f.x=310
	f.y=621
	key(KEY_W)
	key(KEY_S)
	app.run_tick()
	expect(f.y>621 and not f.ground,"drop through platform")
	app.new_match()
	key(KEY_K)
	app.run_tick()
	expect(app.duel.sim.fighters[0].dash>0 and app.duel.history[0]=="K","K dash")
	app.new_match()
	key(KEY_L)
	app.run_tick()
	expect(app.duel.sim.fighters[0].parry==4 and app.duel.history[0]=="L","L guard")
	app.picks=[1,0]
	app.new_match()
	key(KEY_L)
	app.run_tick()
	expect(app.duel.sim.fighters[0].parry==60,"L foresight")
	app.mode=M.LOCAL
	app.new_match()
	app.duel.intro=0
	key(KEY_KP_2)
	app.run_tick()
	expect(not app.duel.sim.fighters[1].ground,"P2 jump")
	for id in 3:
		var s=M.Sim.new(app.roster,id,0,true)
		s.fighters[0].x=1150
		s.step(B.J,0)
		for n in 16:
			if s.fighters[0].connected and s.freeze==0: break
			s.step(B.J,0)
		s.step(B.J|B.LAUNCH,0)
		for n in 22:
			if s.fighters[0].act==4 and s.fighters[0].connected and s.freeze==0: break
			s.step(B.J,0)
		expect(s.score[0].best==2 and s.fighters[0].act==4,"held J to Q")
		s.step(B.K,0)
		expect(not s.fighters[0].ground,"pursuit W")
	print("KEYS 051 failures ",failures)
	quit(int(failures>0))
