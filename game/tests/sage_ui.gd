extends "res://tests/ui_run.gd"
func run():
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../.tools/sage/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"ui.cfg")
	root.add_child(app)
	app.pointer("row1")
	var lobby=app.lobby
	lobby.action(app,"custom")
	lobby.url.text="ws://127.0.0.1:1"
	lobby.code.text="123456"
	lobby.action(app,"join")
	expect(not lobby.in_selection(),"no speculative selection")
	var timeout=Time.get_ticks_msec()+16500
	while lobby.net.room.pending and Time.get_ticks_msec()<timeout:
		await process_frame
		expect(not lobby.in_selection(),"failed signal never shows selection")
	expect(not lobby.net.room.pending and lobby.code.text=="123456" and lobby.url.visible,"connection failure retains form")
	await snap("retry")
	lobby.url.text="ws://127.0.0.1:8787"
	lobby.action(app,"create")
	lobby.action(app,"abort")
	expect(not lobby.net.room.pending and lobby.url.editable,"cancel re-enables edits")
	lobby.leave(app)
	app.picks=[6,1]
	app.mode=M.LAB
	app.goto(app.Screen.PICK)
	await snap("folio")
	for i in 5:
		app.folio.select_skill(i,false)
		await snap("oracle%d"%i)
	app.dossier=6
	app.goto(app.Screen.MOVES)
	await snap("moves")
	app.goto(app.Screen.THEATER)
	for group in ["base","连携"]:
		app.choose_group(group)
		await snap("gallery"+group)
	app.new_match()
	var sim=app.duel.sim
	sim.fighters[0].beads=6
	for i in 6: app.advance_match(0,0)
	await snap("idle")
	sim.fighters[0].x=400
	sim.fighters[1].x=1490
	sim.fighters[1].eye_cd=500
	app.advance_match(B.I,0)
	for i in 38: app.advance_match(0,0)
	await snap("meteor")
	while not sim.fighters[1].stun and sim.projectiles: app.advance_match(0,0)
	while sim.freeze: app.advance_match(0,0)
	for i in 4: app.advance_match(0,0)
	app.advance_match(B.J,0)
	for i in 5: app.advance_match(0,0)
	await snap("chase")
	for i in 60: app.advance_match(0,0)
	app.advance_match(B.DOWN|B.I,0)
	for i in sim.Oracle.INTRO+14: app.advance_match(0,0)
	await snap("entry")
	for i in 50: app.advance_match(0,0)
	await snap("domain")
	app.data.touch.enabled=true
	await snap("phone")
	app.data.touch.enabled=false
	sim.fighters[0].realm=1
	for i in 32: app.advance_match(0,0)
	await snap("back")
	app.mode=M.LOCAL
	app.picks=[6,1]
	app.new_match()
	app.duel.intro=0
	sim=app.duel.sim
	sim.fighters[0].beads=6
	sim.fighters[0].ring=1000
	sim.fighters[0].x=647
	sim.fighters[1].x=1273
	for i in 8: app.advance_match(0,0)
	await snap("pair")
	app.advance_match(B.DOWN|B.I,0)
	for i in 30: app.advance_match(0,0)
	await snap("realm-portrait")
	for i in sim.Oracle.INTRO+sim.Oracle.REVEAL+30: app.advance_match(0,0)
	await snap("realm-play")
	app.advance_match(B.SPEC,0)
	for i in 26: app.advance_match(0,0)
	app.advance_match(B.I,0)
	for i in 37: app.advance_match(0,0)
	await snap("stars")
	app.picks=[5,1]
	app.new_match()
	app.duel.intro=0
	sim=app.duel.sim
	sim.fighters[0].hp=1100
	for i in 26: app.advance_match(0,0)
	await snap("descent-portrait")
	for i in 32: app.advance_match(0,0)
	await snap("descent-wings")
	print("SAGE UI failures ",failures)
	quit(int(failures>0))
