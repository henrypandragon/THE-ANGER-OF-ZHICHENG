extends "res://tests/ui_run.gd"
func run():
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../.tools/pub08/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"ui.cfg")
	root.add_child(app)
	await snap("home")
	app.pointer("row0")
	await snap("offline")
	key(KEY_ESCAPE)
	app.pointer("row1")
	await snap("lobby")
	app.lobby.action(app,"custom")
	app.lobby.url.text="ws://127.0.0.1:8787"
	app.lobby.action(app,"create")
	for i in 20: await process_frame
	await snap("lobby2")
	app.lobby.action(app,"back")
	app.lobby.enter(app)
	app.lobby.show_inputs(false)
	app.lobby.net.room.pending=true
	app.lobby.net.room.code="862713"
	app.lobby.net.room.token="mock"
	await snap("waiting")
	app.lobby.net.room.live=true
	app.lobby.net.ready[1]=true
	await snap("friends")
	app.lobby.net.picks=[5,4]
	await snap("friends2")
	app.lobby.leave(app)
	app.picks=[5,1]
	app.mode=M.LAB
	app.goto(app.Screen.PICK)
	await snap("pick")
	for i in 5:
		app.folio.select_skill(i,false)
		await snap("skill%d"%i)
	app.dossier=5
	app.goto(app.Screen.MOVES)
	await snap("moves")
	app.guide_page=1
	await snap("guide")
	app.goto(app.Screen.KEYS)
	await snap("keys")
	app.new_match()
	app.advance_match(B.U,0)
	for i in 16: app.advance_match(0,0)
	await snap("ally")
	app.data.touch.enabled=true
	app.duel.sim.fighters[0].burst_cd=241
	await snap("touch")
	app.data.touch.enabled=false
	key(KEY_F9)
	for i in 110: app.advance_match(0,0)
	app.advance_match(B.I,0)
	for i in 14: app.advance_match(0,0)
	await snap("echo")
	app.advance_match(B.J,0)
	for i in 50: app.advance_match(0,0)
	for id in app.roster.size():
		app.picks=[id,5]
		app.new_match()
		app.advance_match(B.DOWN|B.I,0)
		for i in 180: app.advance_match(0,0)
	app.picks=[0,5]
	app.new_match()
	app.duel.sim.fighters[0].crit_state=10
	app.advance_match(B.J,0)
	for i in 10: app.advance_match(0,0)
	await snap("critical")
	app.dossier=0
	app.goto(app.Screen.ARCHIVE)
	await snap("sasuke")
	print("SUMMARY ui done")
	quit()
