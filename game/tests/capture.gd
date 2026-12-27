extends SceneTree
const Scene=preload("res://ui/main.tscn")
var app

func _initialize()->void:
	app=Scene.instantiate()
	app.data=preload("res://data/profile.gd").new("user://demo-readonly.cfg")
	root.add_child.call_deferred(app)

func _process(_delta:float)->bool:
	if Engine.get_process_frames()==573: app.shutdown()
	return false
