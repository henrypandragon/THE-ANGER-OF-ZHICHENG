extends "res://tests/ui_run.gd"
const Cloud=preload("res://net/peer_cloud.gd")

func run():
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../.tools/net082/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"ui.cfg")
	root.add_child(app)
	var lobby=app.lobby
	app.pointer("row1")
	await snap("quick")
	expect(lobby.open and lobby.quick and lobby.code.visible and not lobby.url.visible,"no address required")
	expect(Cloud.normalize(" abC-234 ")=="ABC234","code normalization")
	expect(Cloud.normalize("ABC#2A")=="" and Cloud.normalize("ABCDO1")=="","invalid code")
	lobby.code.text=lobby.SITE+"#room=abc234"
	lobby.code.text_changed.emit(lobby.code.text)
	expect(lobby.code.text=="ABC234","paste invitation")
	lobby.code.text="ABC2345"
	lobby.code.text_changed.emit(lobby.code.text)
	lobby.action(app,"join")
	expect(not lobby.net.room.pending,"extra digits do not join another room")
	lobby.code.text="IO0000"
	lobby.action(app,"join")
	expect(not lobby.net.room.pending,"invalid code stays offline")
	lobby.action(app,"custom")
	lobby.code.clear()
	lobby.url.text="ws://127.0.0.1:8787"
	await snap("custom")
	expect(lobby.url.visible and lobby.options.visible,"LAN controls")
	lobby.action(app,"quick")
	lobby.leave(app)
	lobby.invitation="ABC234"
	lobby.enter(app)
	expect(lobby.code.text=="ABC234" and not lobby.net.room.pending,"link prefills without connecting")
	var room=lobby.net.room
	room.pending=true
	room.cloud=Cloud.new()
	room.cloud.configure(room)
	room.status="正在联系房间服务…"
	room.cloud.receive(room,{"type":"OPEN"})
	expect(room.token!="" and Cloud.normalize(room.code)==room.code and room.deadline==0,"host online")
	room.cloud.peer="taozh-guest-"+Cloud.nonce()
	room.cloud.receive(room,{"type":"OFFER","src":"different","payload":{}})
	expect(room.pc==null,"no uninvited replacement")
	room.code="ABC234"
	lobby.show_inputs(false)
	await snap("created")
	room.live=true
	lobby.net.recovered=true
	lobby.net.ready=[true,true]
	await snap("both")
	expect(lobby.net.can_start(),"ready")
	room.live=false
	lobby.leave(app)
	expect(not room.pending and room.cloud==null,"cleanup")
	print("SUMMARY quick lobby failures ",failures)
	quit(int(failures>0))
