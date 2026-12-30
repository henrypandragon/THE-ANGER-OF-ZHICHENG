extends "res://tests/ui_run.gd"

# Exercise the entrance, damage loop, exit and repeated casts in a single scene.
func check_warp(id:String)->void:
	if not display: return
	var img:=Image.load_from_file(out_dir+id+".png")
	var dark:=0
	# Detect missing back-buffer samples on scaled/letterboxed viewports.
	for y in range(10,90,2):
		for x in range(22,78,2):
			if img.get_pixel(img.get_width()*x/100,img.get_height()*y/100).v<0.012: dark+=1
	expect(dark<30,id+" has no black cutout")

func run():
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../.tools/sage/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"perf.cfg")
	root.add_child(app)
	app.picks=[6,1]
	app.mode=M.LAB
	app.data.levels[2]=2
	app.new_match()
	var vortex=app.realm_vortex
	var sim=app.duel.sim
	var f=sim.fighters[0]
	var first_mesh=app.OracleFX.warps[0]
	var children=app.get_child_count()
	for cycle in 4:
		f.beads=4
		f.ring=1000
		sim.fighters[1].hp=sim.profile(sim.fighters[1]).stats.hp
		app.advance_match(B.DOWN|B.I,0)
		var ticks:=0
		for i in 430:
			if f.realm and not f.reveal_ticks: ticks+=1
			app.advance_match(0,0)
			if cycle==0 and i==sim.Oracle.INTRO+13:
				await snap("entry")
				expect(vortex.visible and vortex.copy_mode!=BackBufferCopy.COPY_MODE_DISABLED,"live scene distortion")
			elif cycle==0 and f.reveal_ticks==16: await snap("open")
			elif cycle==0 and i==140:
				await snap("domain")
				expect(not vortex.visible and vortex.copy_mode==BackBufferCopy.COPY_MODE_DISABLED,"no copy during active domain")
			elif cycle==0 and f.warp_exit==16: await snap("exit")
			elif (i<87 or i>360) and (cycle==0 or i%6==0):
				app.queue_redraw()
				await process_frame
		expect(ticks==300 and f.true_hits>=300,"four beads give 300 active ticks")
		expect(f.realm==0 and f.warp_exit==0,"domain fully closed")
		expect(not vortex.visible and vortex.copy_mode==BackBufferCopy.COPY_MODE_DISABLED,"no buffer copy after exit")
		expect(not vortex.lightweight,"no fallback during ordinary test")
		expect(app.get_child_count()==children,"no residual overlay")
		expect(app.OracleFX.warps.size()==18 and app.OracleFX.warps[0]==first_mesh,"reused mesh cache")
		print("cast ",cycle+1," ticks ",ticks," hits ",f.true_hits," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," video bytes ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
	for id in ["entry","open","exit"]: check_warp(id)
	vortex.render(1.0,1.0)
	for i in 3: vortex.monitor_frame(0.1)
	vortex.render(1.0,1.0)
	expect(vortex.lightweight and not vortex.visible and vortex.copy_mode==BackBufferCopy.COPY_MODE_DISABLED,"slow-frame fallback persists")
	app.reset_stage()
	expect(not vortex.lightweight,"new stage clears fallback")
	app.data.levels[2]=0
	f.warp_exit=16
	await snap("lightweight")
	expect(not vortex.visible and vortex.copy_mode==BackBufferCopy.COPY_MODE_DISABLED,"flash off uses background only")
	print("SUMMARY realm failures ",failures)
	quit(int(failures>0))
