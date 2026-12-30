extends "res://tests/ui_run.gd"

func run()->void:
	display=DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"isolated_twins.cfg")
	root.add_child(app)
	app.goto(App.Screen.ARCHIVE)
	app.pointer("hero5")
	await snap("guoshi_archive")
	key(KEY_1)
	key(KEY_1)
	await snap("guoshi_passive")
	expect(app.folio.expanded==0 and "三度爆血" in app.folio._details[0].desc,"blood passive")
	key(KEY_TAB)
	await snap("guoshi_commands")
	key(KEY_F)
	await snap("guoshi_commands_dragon")
	key(KEY_F8)
	expect(app.screen==App.Screen.THEATER,"action gallery")
	for form in 2:
		var total:=0
		for group in app.gallery_list():
			app.choose_group(group)
			total+=app.gallery_ids().size()
			if group=="异变":
				app.gallery_frame=3
				await snap("guoshi_cast_"+str(form))
		expect(total==(100 if app.preview_form else 116),"complete pose atlas")
		app.gallery_frame=app.gallery_ids().size()-1
		key(KEY_F)
		expect(app.gallery_frame<app.gallery_ids().size(),"valid frame after form swap")
	app.mode=M.LAB
	app.picks=[5,1]
	app.new_match()
	key(KEY_F9)
	expect(app.duel.sim.fighters[0].hp==1119,"lab preset")
	app.advance_match(0,0)
	expect(app.duel.sim.fighters[0].dragon,"lab transformation")
	await snap("guoshi_wings")
	# The attack stage and temporary defense timer should coexist on the HUD.
	app.duel.sim.fighters[1].x=M.Sim.MAX_X
	for frame in M.Sim.Twins.INTRO: app.advance_match(0,0)
	expect(app.duel.sim.fighters[0].intro_ticks==0,"descent portrait finishes")
	for rank in [2,3]:
		for frame in 86: app.advance_match(0,0)
		app.advance_match(B.DOWN|B.I,0)
		expect(M.Sim.Twins.blood_rank(app.duel.sim.fighters[0])==rank,"blood stage %d"%rank)
		await snap("guoshi_blood_"+str(rank))
	var e:=InputEventScreenTouch.new()
	e.pressed=true
	e.position=Vector2(1608,392)
	app.pad.handle(app,e)
	expect(not app.duel.sim.fighters[0].dragon and app.duel.sim.fighters[0].hp==3200,"touch restore")
	app.goto(App.Screen.RECORDS)
	app.cursor=1
	await snap("guoshi_records")
	print("Twins UI failures ",failures)
	quit(failures)
