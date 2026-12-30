extends "res://tests/ui_run.gd"
const Gate=preload("res://net/release_check.gd")

func run()->void:
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../.tools/pub08/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"checks.cfg")
	root.add_child(app)
	var lobby=app.lobby
	lobby.enter(app)
	lobby.check_required=true
	lobby.show_inputs(false)
	var gate=lobby.gate
	for bad in ["", "v0", "v0.8.2-rc1", "0.8.0", "v0.8.1.3", "v0.-8.2", "v0.8.2/"]:
		expect(Gate.read_tag(200,JSON.stringify({"tag_name":bad}).to_utf8_buffer()).is_empty(),"invalid tag")
	for key in ["prerelease","draft"]:
		var fake={"tag_name":"v0.8.2"}
		fake[key]=true
		expect(Gate.read_tag(200,JSON.stringify(fake).to_utf8_buffer()).is_empty(),"ignore previews")
	var other:="v0.8.0" if gate.installed!="v0.8.0" else "v0.8.1"
	var stable=JSON.stringify({"tag_name":other,"prerelease":false,"draft":false}).to_utf8_buffer()
	expect(Gate.read_tag(403,stable)=="","failed request")
	gate.state=Gate.CHECKING
	lobby.action(app,"create")
	expect(not lobby.net.room.pending,"checking blocks host")
	gate.decide(Gate.read_tag(200,stable))
	expect(gate.state==Gate.DIFFERENT and not lobby.url.visible and not lobby.code.visible,"prompt")
	lobby.code.text="ABC123"
	lobby.action(app,"join")
	expect(not lobby.net.room.pending,"blocked guest")
	await snap("update")
	gate.decide("")
	lobby.action(app,"create")
	expect(gate.state==Gate.FAILED and not lobby.net.room.pending,"fail closed")
	await snap("failed")
	gate.decide("v"+str(ProjectSettings.get_setting("application/config/version")))
	expect(gate.state==Gate.CURRENT and lobby.code.visible and not lobby.url.visible,"current allowed")
	if OS.get_cmdline_user_args().has("live"):
		lobby.verify(app)
		await gate.finished
		print("Live local=",gate.installed," remote=",gate.latest," result=",gate.state)
		expect(not gate.latest.is_empty(),"release response")
	lobby.action(app,"back")
	expect(not lobby.open and gate.state==Gate.CLOSED,"back cancels")
	app.pointer("row0")
	expect(app.screen==app.Screen.OFFLINE,"offline unaffected")
	print("SUMMARY release gate failures ",failures)
	quit(int(failures>0))
