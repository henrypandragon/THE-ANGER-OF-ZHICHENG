extends "res://tests/ui_run.gd"
const Bridge=preload("res://net/tail_link.gd")
const Versus=preload("res://net/versus.gd")

class Wire extends Bridge:
	var other:Wire
	var queue:Array=[]
	func send(e:Dictionary)->bool:
		if e.op=="data":
			other.queue.append({"op":"data","id":other.serial,"data":e.data})
		return true
	func pump()->void:
		while not queue.is_empty(): event_received.emit(queue.pop_front())

func run()->void:
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../.tools/ts083/qa/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	var guest=App.Profile.new(out_dir+"guest.cfg")
	app.data=guest
	root.add_child(app)
	var access=app.access
	access.available=true
	access.show(app)
	await snap("access")
	key(KEY_ENTER)
	expect(not access.visible and not access.link.running(),"offline requires no process")
	app.test_mode=false
	app.pointer("row1")
	expect(access.visible and not app.lobby.open,"login required")
	app.test_mode=true
	access.link.handle({"op":"ready","profile":"1234567890abcdef12345678","value":"Tester"})
	expect(app.data!=guest and app.lobby.open and app.lobby.private_mode,"profiles & default room")
	await snap("private")
	app.lobby.net.room.token="test"
	app.lobby.net.room.code="Z3H2KF4YD9N7RXM"
	app.lobby.net.room.pending=true
	app.lobby.show_inputs(false)
	await snap("private_selection")
	app.lobby.net.room.stop()
	app.lobby.net.room.token=""
	app.lobby.show_inputs(true)
	app.lobby.code.text="A"
	app.lobby.action(app,"join")
	expect(not app.lobby.net.room.pending,"reject short invites")
	app.lobby.leave(app)
	access.link.close("已退出登录")
	expect(app.data==guest and access.visible and not app.lobby.open,"logout restores guest")
	var a=Wire.new()
	var b=Wire.new()
	a.other=b
	b.other=a
	a.account="a"
	b.account="b"
	var host=Versus.new(app.roster)
	var client=Versus.new(app.roster)
	host.room.private_room(a)
	a.handle({"op":"hosted","id":1,"value":"ABCDEFGHIJKLMNO"})
	client.room.private_room(b,host.room.code)
	a.handle({"op":"connected","id":1})
	b.handle({"op":"connected","id":1})
	a.pump()
	b.pump()
	host.choose(5,true)
	client.choose(1,true)
	a.pump()
	b.pump()
	expect(host.can_start(),"ready via private transport")
	host.begin()
	b.pump()
	for i in 650:
		client.step(B.J if i%21==0 else B.LEFT)
		a.pump()
		host.step(B.U if i%35==0 else B.RIGHT)
		b.pump()
		if i==300:
			for side in [a,b]:
				side.handle({"op":"away","id":1})
				side.handle({"op":"connected","id":1})
			a.pump()
			b.pump()
	expect(host.game.sim.snapshot()==client.confirmed.sim.snapshot(),"ordered frames after reconnect")
	host.room.stop()
	client.room.stop()
	a.other=null
	b.other=null
	print("SUMMARY link083 failures ",failures)
	quit(int(failures>0))
