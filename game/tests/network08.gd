extends SceneTree
const V=preload("res://net/versus.gd")
var packs=V.Match.Sim.Registry.build()
var host=V.new(packs)
var guest=V.new(packs)
var phase:=0
var public_test=OS.get_cmdline_user_args().has("--public")
var url:="ws://127.0.0.1:8787"
var bot1=V.Match.Brain.new(0,3,314)
var bot2=V.Match.Brain.new(1,3,108)
func _initialize():
	if "--oracle" in OS.get_cmdline_user_args(): url="ws://127.0.0.1:18787"
	if public_test: host.room.quick()
	else: host.room.open(url)
func _process(_dt):
	for v in [host,guest]: v.room.poll()
	if not phase and host.room.code:
		if public_test: guest.room.quick(host.room.code)
		else: guest.room.open(url,host.room.code)
		phase=1
	if phase==1 and host.recovered and guest.recovered and host.room.live and guest.room.live:
		host.choose(6 if "--oracle" in OS.get_cmdline_user_args() else 5,true)
		guest.choose(4,true)
		phase=2
	if phase==2 and host.can_start():
		host.begin()
		phase=3
	if phase>=3 and guest.playing and host.playing:
		for i in 3:
			guest.step(bot2.sample(guest.game.sim))
			host.step(bot1.sample(host.game.sim))
		if phase==3 and host.game.serial>400:
			phase=4
			guest.room.reconnect()
	if phase==4 and not guest.playing and not host.playing:
		if host.game.sim.snapshot()!=guest.game.sim.snapshot() or host.game.wins!=guest.game.wins:
			print("FAIL: divergence")
			quit(1)
		else:
			print("SUMMARY host / guest agree ",host.game.wins," frames ",host.game.serial)
			host.choose(1,true)
			guest.choose(5,true)
			phase=5
	if phase==5 and host.can_start():
		host.begin()
		phase=6
	if phase==6 and guest.playing:
		print("SUMMARY rematch ",guest.game.ids)
		host.room.stop()
		guest.room.stop()
		quit()
		return true
	if not host.room.pending or (phase and not guest.room.pending) or Time.get_ticks_msec()>65000:
		print("FAIL: timeout phase ",phase,host.room.status,guest.room.status)
		quit(1)
	return false
