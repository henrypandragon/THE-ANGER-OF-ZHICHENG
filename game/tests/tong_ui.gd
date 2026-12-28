extends "res://tests/ui_run.gd"

func run()->void:
	display=DisplayServer.get_name()!="headless"
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"tong_test.cfg")
	root.add_child(app)
	app.goto(App.Screen.PICK)
	key(KEY_LEFT)
	expect(app.picks==[app.roster.size()-1,1],"left wraps to last fighter")
	app.pointer("hero2")
	expect(app.picks==[2,1],"choose Tong")
	await snap("tong-pick")
	app.dossier=2
	app.goto(App.Screen.MOVES)
	app.guide_page=0
	await snap("tong-moves")
	app.goto(App.Screen.THEATER)
	var ids:={}
	for group in app.gallery_list():
		app.choose_group(group)
		for id in app.gallery_ids(): ids[id]=1
	expect(ids.size()==84,"84 displayed cels")
	app.choose_group("ruler")
	app.gallery_frame=2
	await snap("tong-art")
	app.goto(App.Screen.RECORDS)
	await snap("tong-records")
	app.mode=M.LAB
	app.new_match()
	app.advance_match(B.SPEC,0)
	for i in 36: app.advance_match(0,0)
	var a=app.duel.sim.fighters[0]
	expect(a.roar==360,"roar on")
	app.duel.training_key(KEY_F6)
	app.advance_match(0,0)
	expect(a.roar==360,"pause timer")
	app.advance_match(0,0,true)
	expect(a.roar==359,"one frame")
	app.duel.training_key(KEY_F3)
	expect(not app.duel.sim.fighters[0].roar_cd,"lab reset")
	print("TONG UI failures ",failures)
	quit(int(failures>0))
