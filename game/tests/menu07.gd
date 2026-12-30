extends "res://tests/ui_run.gd"

func run()->void:
	display=DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"isolated07.cfg")
	root.add_child(app)
	app.pointer("row0")
	app.pointer("row3")
	app.pointer("hero1")
	app.choose_seat(1)
	app.pointer("hero4")
	app.change(1,false)
	expect(app.cursor==3 and app.mode==M.ENDLESS,"skip tier")
	await snap("endless-pick")
	app.confirm()
	app.duel.intro=0
	app.data.touch.enabled=true
	for i in 28: app.advance_match(B.RIGHT,0)
	await snap("endless-pad")
	app.pad.mirrored=true
	await snap("endless-mirror")
	app.data.touch.enabled=false
	for i in 5000:
		if app.screen!=App.Screen.DUEL: break
		app.advance_match(B.J if i%11==0 else 0,0)
	expect(app.screen==App.Screen.RESULT and app.latest.mode==M.ENDLESS,"endless result")
	await snap("endless-finish")
	app.pointer("row2")
	for i in 5100:
		if app.screen!=App.Screen.DUEL: break
		app.advance_match(0,0)
	expect(app.screen==App.Screen.RESULT and app.duel.stats==app.latest.stats,"endless replay")
	app.pointer("row3")
	app.pointer("row4")
	app.pointer("board")
	await snap("endless-board")
	expect(app.data.endurance.has("brass_saber"),"endless record")
	print("MENU 07 failures ",failures)
	quit(int(failures>0))
