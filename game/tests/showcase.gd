extends SceneTree
# Record the same player inputs used by the game. Only starting positions and
# power are seeded. A player cannot start a full meter move without charge.
const App=preload("res://ui/main.gd")
const Scene=preload("res://ui/main.tscn")
const Match=App.Match
const B=Match.B
var app
var frame:=0
var out=ProjectSettings.globalize_path("res://../builds/qa/")
var dancing:=false
var contacts:=0
var errors:=0
var steps:={}
var saw_left:=false
var saw_right:=false
var total:=0
var done:=false

func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(out)
	app=Scene.instantiate()
	app.data=App.Profile.new(out+"showcase.cfg")
	app.test_mode=true
	app.silent=DisplayServer.get_name()=="headless"
	root.add_child.call_deferred(app)

func verify(pass_test:bool,description:String)->void:
	if not pass_test:
		push_error(description)
		errors+=1

func reset(a:int,x:int,y:int)->void:
	app.mode=Match.LOCAL
	app.picks=[a,1-a]
	app.new_match()
	app.duel.intro=0
	var pair=app.duel.sim.fighters
	for n in 2:
		pair[n].x=x if n==0 else y
		pair[n].power=300
		pair[n].dir=signi(y-x) if n==0 else signi(x-y)
		pair[n].enemy_side=pair[n].dir
		app.poses[n].facing=pair[n].dir
	for i in 45: app.rig.follow(pair[0],pair[1],false)

func snap(name:String)->void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	verify(img.save_png(out+name+".png")==OK,"save "+name)

func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	var one:=0
	var two:=0
	if frame==0: reset(1,1520,600)
	if frame<68: one=B.LEFT
	if frame in [72,86,101,117]: one=B.J
	if frame==179: one=B.U
	if frame==231: reset(0,502,1420)
	if frame>=244 and frame<280: one=B.RIGHT
	if frame>=244 and frame<271: two=B.LEFT
	if frame==282: one=B.U
	if frame==309: one=B.SPEC
	if frame in [323,339,355]: one=B.J
	if frame==375: one=B.I
	if frame==442: reset(1,615,1304)
	if frame>=452 and frame<496: one=B.RIGHT
	if frame==501: one=B.DOWN|B.I
	if frame==658: reset(1,1335,635)
	if frame>=664 and frame<709: one=B.LEFT
	if frame==716: one=B.DOWN|B.I
	if frame==876:
		print("SHOWCASE contacts=",contacts," damage=",total," step poses=",steps.size()," both sides=",saw_left and saw_right)
		verify(saw_left and saw_right and contacts==12 and total==650 and steps.size()==8,"two six-hit dances, 8 stride cels")
		print("SHOWCASE failures=",errors)
		app.shutdown()
		done=true
		return false
	app.advance_match(one,two)
	var sim=app.duel.sim
	var a=sim.fighters[0]
	if frame<68 and a.walk: steps[app.poses[0].cel]=true
	if frame in [31,76,79,97,115,129,197,324,457]: snap("motion_%03d"%frame)
	for e in app.duel.events:
		if e.type in ["move","hit","parry","flurry","finish"]: print(frame," ",e.type," ",e.tag," ",e.n," dir=",a.dir)
		if not sim.dance.is_empty() and e.type in ["hit","flurry"]:
			contacts+=1
			total+=e.n
	if not sim.dance.is_empty():
		var d=sim.dance
		if a.dir<0: saw_left=true
		else: saw_right=true
		verify(app.poses[0].facing==a.dir,"orientation at "+str(d.tick))
		if d.tick in [0,3,15,28,33,43,57,73,83]:
			snap("dance_"+("left" if a.dir<0 else "right")+"_%02d"%d.tick)
		dancing=true
	frame+=1
	return false
