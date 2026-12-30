extends SceneTree
const Room=preload("res://net/room.gd")
var a=Room.new()
var b=Room.new()
var stage=0
var url="ws://127.0.0.1:8787"
func _initialize():
	a.open(url)
	b.message.connect(func(d):
		if d[0]==42: stage+=1)
func _process(_dt):
	a.poll()
	b.poll()
	if not stage and a.code:
		print("Room ",a.code)
		b.open(url,a.code)
		stage=1
	if a.live and b.live:
		if stage==1 or stage==4:
			a.send(PackedByteArray([42,11]))
			stage+=1
		elif stage==3:
			b.reconnect()
			stage=4
		elif stage==6:
			print("SUMMARY connected + delivered + reconnected")
			a.stop()
			b.stop()
			quit()
	if Time.get_ticks_msec()>21000:
		print("FAIL: ",stage,a.status," / ",b.status)
		quit(1)
	return false