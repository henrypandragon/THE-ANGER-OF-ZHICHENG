extends "res://tests/ui_run.gd"

func capture_page(id:String)->void:
	await process_frame
	app.folio.transition=1.0
	await snap(id)

func run():
	display=DisplayServer.get_name()!="headless"
	out_dir=ProjectSettings.globalize_path("res://../builds/qa/versus083/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	app=Scene.instantiate()
	app.test_mode=true
	app.silent=true
	app.data=App.Profile.new(out_dir+"isolated.cfg")
	root.add_child(app)
	app.data.records.clear()
	app.pointer("row0")
	await capture_page("offline")
	expect(app.LOCAL_NAMES.size()==3,"three local entries")
	key(KEY_ENTER)
	app.pointer("hero0")
	app.pointer("seat1")
	app.pointer("hero6")
	await capture_page("default")
	expect(app.drivers==[-1,1] and app.hit_areas.has("driver0+"),"default")
	click(660,965)
	click(660,965)
	click(660,965)
	click(1380,965)
	click(1380,965)
	expect(app.drivers==[2,3],"independent selectors")
	await capture_page("watch")
	app.pointer("start")
	expect(app.duel.spectator and app.duel.brain.level==3 and app.duel.left_brain.level==2,"watch")
	app.duel.intro=0
	app.data.touch.enabled=true
	for i in 60: app.advance_match(0,0)
	await capture_page("bots")
	app.duel.wins=[2,0]
	app.duel.outro=1
	app.advance_match(0,0)
	expect(app.screen==App.Screen.RESULT and app.data.records.is_empty(),"watch never scores")
	await capture_page("watched")
	app.pointer("row1")
	expect(app.drivers==[2,3],"reselect retains both")
	app.pointer("driver1+")
	app.pointer("start")
	expect(app.duel.mode==M.SOLO and app.local_seat==1 and app.duel.tier==2,"right human")
	app.duel.intro=0
	var x:int=app.duel.sim.fighters[1].x
	key(KEY_A)
	app.run_tick()
	expect(app.duel.sim.fighters[1].x<x and app.duel.sim.fighters[0].x==610,"primary controls mapped to right human")
	await capture_page("right")
	app.duel.wins=[0,2]
	app.duel.stats[1].damage=900
	app.duel.outro=1
	app.advance_match(0,0)
	expect(app.latest.human_seat==1 and app.data.best(app.roster[6].id,2)>0 and app.data.records.size()==1,"right score assigned to right character and left AI tier")
	await capture_page("right-result")
	app.pointer("row0")
	expect(app.local_seat==1 and app.duel.drivers==[2,-1],"rematch retains right human")
	key(KEY_ESCAPE)
	app.pointer("row3")
	app.pointer("driver0+")
	app.pointer("driver0+")
	app.pointer("start")
	expect(app.duel.mode==M.LOCAL and not app.duel.spectator and app.local_seat==0,"both human")
	app.picks=[6,5]
	app.drivers=[2,-1]
	app.new_match()
	app.duel.intro=0
	var sim=app.duel.sim
	var dragon=sim.fighters[1]
	dragon.dragon=true
	dragon.dragon_defense=390
	dragon.summon_cd=295
	dragon.chase=110
	sim.Oracle.begin(sim,sim.fighters[0])
	sim.fighters[0].reveal_ticks=0
	await capture_page("seal")
	print("SUMMARY versus083 failures ",failures)
	quit(int(failures>0))
