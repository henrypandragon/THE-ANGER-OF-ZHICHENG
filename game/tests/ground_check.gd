extends SceneTree
const App=preload("res://ui/main.gd")
const Scene=preload("res://ui/main.tscn")
const B=App.B
var app
var out=ProjectSettings.globalize_path("res://../builds/qa/")
var frames:=0
var errors:=0
var max_drift:=0.0
var max_zoom_step:=0.0

func _initialize():
	call_deferred("run")

func run():
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out+"isolated.cfg")
	root.add_child(app)
	app.mode=App.Match.LOCAL
	var tong:=OS.get_cmdline_user_args().has("tong")
	var duration:=App.Sim.PIPE_FRAMES if tong else App.Sim.DANCE_FRAMES
	app.picks=[2 if tong else 1,0]
	for level in 5:
		var y:=App.Sim.FLOOR-level*App.Sim.Stage.STEP
		for face in [-1,1]:
			app.new_match()
			app.duel.intro=0
			var sim=app.duel.sim
			var center:int=[960,310,960,255,960][level]
			var a=sim.fighters[0]
			var b=sim.fighters[1]
			a.x=center-face*93
			b.x=center+face*93
			a.y=y
			b.y=y
			a.power=300
			a.dir=face
			b.dir=-face
			for i in 50: app.rig.follow(a,b,false)
			var count:=0
			for i in duration+43:
				var before:float=app.rig.zoom
				app.advance_match(B.I|B.DOWN if i==0 else 0,0)
				app.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				var projected=app.rig.project(Vector2(a.x,y))
				var diff:float=absf(app.display_roots[0].y-projected.y)
				var change:float=absf(app.rig.zoom-before)
				max_zoom_step=maxf(max_zoom_step,change)
				if change>0.025: errors+=1
				max_drift=maxf(diff,max_drift)
				if a.y!=y or not a.ground or diff>0.01 or a.dir!=face:
					errors+=1
					if errors<3: push_error("Floor drift frame %d hit %s offset %f"%[i,sim.dance,diff])
				frames+=1
				if not sim.dance.is_empty():
					count+=1
					if not tong and sim.dance.tick in [5,31,56,74] and face==-1:
						root.get_texture().get_image().save_png(out+"ground_%d_%02d.png"%[y,sim.dance.tick])
			if count!=duration:
				errors+=1
				push_error("Expected %d dance ticks, got %d"%[duration,count])
			print("y=",y," facing=",face," dance=",count)
	print("Ground render ticks ",frames," maximum y error ",max_drift," peak zoom delta ",max_zoom_step," failures ",errors)
	quit(1 if errors else 0)
