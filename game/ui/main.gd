extends "res://ui/screens.gd"
var lobby=preload("res://ui/lobby.gd").new()
var access=preload("res://ui/access.gd").new()
var local_seat:=0
var pad=preload("res://ui/touch_pad.gd").new()
var portrait:=false
var web_check:=0.0
var temporary_save:=false
var logout_until:=0

func touch_enabled()->bool:
	return OS.has_feature("web") and data.touch.enabled

func _draw()->void:
	if access.visible:
		access.draw(self)
		return
	var swirl:=0.0
	if screen==Screen.DUEL and data.levels[2]>0 and duel.sim.dance.is_empty() and duel.sim.result<0:
		swirl=OracleFX.transition(duel.sim)
	realm_vortex.render(swirl,minf(1.0,data.levels[2]*0.5))
	super()
	if screen==Screen.HOME and access.available and not lobby.open:
		var who:String=access.link.nickname if access.link.account else "离线游玩"
		button("account",who+"    /    F10  账号",Rect2(1335,53,495,72),false,24)
	if screen==Screen.DUEL and (OS.has_feature("web") or test_mode) and data.touch.enabled: pad.paint(self)
	if lobby.open: lobby.render(self)
	if logout_until>Time.get_ticks_msec():
		plate(Rect2(522,93,876,94),Color("070d19f5"))
		label("再次按 F10 退出账号并返回标题画面",960,153,30,GOLD,true)
	if temporary_save and screen==Screen.HOME: label("浏览器未启用持久存储，纪录可能仅本次有效",1100,1029,23,GOLD,true)

var held_edges:=[0,0]
var replay_return:=Screen.RESULT
var library_return:=Screen.HOME
var return_cursor:=0
var gallery_time:=0.0
var music:=AudioStreamPlayer.new()
var lab_power:=300

func _ready()->void:
	super()
	add_child(folio)
	access.install(self)
	lobby.install(self)
	pad.configure(data.touch)
	if OS.has_feature("web"):
		Input.emulate_mouse_from_touch=false
		temporary_save=not OS.is_userfs_persistent()
		music.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
		speech.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
		for channel_player in sounds: channel_player.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
	var loop:AudioStreamWAV=preload("res://audio/duel.wav").duplicate()
	loop.loop_end=roundi(loop.get_length()*loop.mix_rate)
	loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
	music.stream=loop
	music.volume_db=-60.0
	add_child(music)
	add_child(realm_vortex)
	AudioServer.add_bus_effect(0,AudioEffectLimiter.new())
	get_tree().auto_accept_quit=false
	get_window().focus_exited.connect(lose_focus)
	get_window().focus_entered.connect(restore_render_rate)
	if not test_mode and OS.get_cmdline_user_args().has("--demo"):
		latest=preload("res://modes/demo.gd").make(roster)
		if latest.is_empty():
			push_error("Demo did not reach a decision")
			return
		print("DEMO prepared ",latest.wins," parries ",latest.stats[1].parry," chain ",latest.stats[0].best)
		replay()

func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST: shutdown()

func shutdown()->void:
	if lobby.open: lobby.net.room.stop()
	access.link.close()
	silent=true
	speech.clear_lines()
	hush()
	music.stop()
	# Let the audio server finish mixing the stopped voices before the scene exits.
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()

func update_music(dt:float)->void:
	var in_match:=screen==Screen.DUEL or screen==Screen.PAUSE
	if silent or data.music_level==0 or not in_match:
		if music.playing: music.stop()
		return
	if not music.playing:
		music.volume_db=-50.0
		music.play()
	var level:float=-10.0+linear_to_db(data.music_level/10.0)
	if screen==Screen.PAUSE or focus>0 or not duel.sim.dance.is_empty(): level-=20.0
	elif speech.remaining>0: level-=6.0
	music.volume_db=move_toward(music.volume_db,level,dt*(690.0 if level<music.volume_db else 56.0))

func restore_render_rate()->void:
	if not test_mode: Engine.max_fps=60

func lose_focus()->void:
	if not test_mode and not lobby.open and not OS.has_feature("web"): Engine.max_fps=15
	pad.clear()
	held_edges=[0,0]
	if screen==Screen.DUEL and not test_mode and not lobby.open:
		goto(Screen.PAUSE)

func _process(dt:float)->void:
	realm_vortex.monitor_frame(dt)
	access.link.poll()
	lobby.poll(self)
	if OS.has_feature("web"):
		web_check-=dt
		if web_check<=0:
			web_check=0.15
			var win:=DisplayServer.window_get_size()
			portrait=win.y>win.x and touch_enabled()
			if portrait and screen==Screen.DUEL: lose_focus()
	update_music(dt)
	ambient+=dt
	since+=dt
	if screen in [Screen.PICK,Screen.ARCHIVE]: folio.tick(dt)
	if screen==Screen.THEATER and gallery_auto:
		gallery_time+=dt
		if gallery_time>=(0.32 if gallery_group=="base" else (0.069 if gallery_group=="walk" else 0.123)):
			gallery_frame=(gallery_frame+1)%gallery_ids().size()
			gallery_time=0.0
	queue_redraw()

func _physics_process(_dt:float)->void:
	if screen==Screen.RESULT and speech.remaining>0: speech.clock_tick()
	if test_mode or screen!=Screen.DUEL: return
	run_tick()

func run_tick(by_frame:=false)->void:
	if duel.paused_lab and not by_frame: return
	var pads:=Input.get_connected_joypads()
	var p1=-1
	var p2=-1
	if pads.size()>0:
		if duel.mode==Match.LOCAL and not lobby.open and pads.size()==1: p2=pads[0]
		else: p1=pads[0]
	if pads.size()>1: p2=pads[1]
	var one:int=B.human(data.keys[0],p1)|held_edges[0]
	if touch_enabled(): one|=pad.sample()
	var two:int=B.human(data.keys[1],p2)|held_edges[1] if duel.mode==Match.LOCAL else 0
	held_edges=[0,0]
	if lobby.open:
		if lobby.net.step(one) and screen==Screen.DUEL:
			speech.advance(duel,0 if silent else data.voice_level)
			process_combat()
		return
	if duel.mode==Match.SOLO and local_seat==1:
		two=one
		one=0
	advance_match(one,two,by_frame)

func advance_match(one:int,two:int,by_frame:=false)->void:
	duel.step(one,two,by_frame)
	speech.advance(duel,0 if silent else data.voice_level)
	process_combat()
	if duel.intro==30: sfx(PARRY,-11,0.77)
	if duel.outro==92: sfx(HEAVY,-8,0.62)
	if duel.done:
		if mode==Match.REPLAY:
			close_replay()
			return
		latest=duel.recap()
		speech.end_match(duel.wins)
		best_update=false
		if mode==Match.ENDLESS:
			var book=duel.stats[0]
			best_update=data.record_run(run_key(picks),{"points":Endless.points(book),"elapsed":duel.sim.elapsed,"best":book.best,"damage":book.damage*3,"tech":book.tech})
		if duel.mode==Match.SOLO:
			var points=Sim.breakdown(duel.stats[local_seat])[2]
			best_update=data.record(roster[picks[local_seat]].id,duel.tier,points)
		goto(Screen.RESULT)

func goto(target:int,index:=0)->void:
	pad.clear()
	folio.artwork_only=false
	if target in [Screen.DUEL,Screen.PAUSE,Screen.MOVES,Screen.THEATER]:
		speech.stream_paused=target!=Screen.DUEL or (duel!=null and duel.paused_lab)
	elif target!=Screen.RESULT or screen!=Screen.DUEL or duel==null or duel.mode==Match.REPLAY:
		speech.clear_lines()
	if target in [Screen.PICK,Screen.ARCHIVE]:
		folio.visible=true
		if target==Screen.PICK and index<2: pick_seat=index
		if target==Screen.PICK or screen!=Screen.MOVES: preview_form=false
	else:
		folio.leave()
		if target not in [Screen.MOVES,Screen.THEATER]: preview_form=false
	screen=target
	cursor=index
	since=0.0
	hover=""
	hit_areas.clear()
	mouse_default_cursor_shape=CURSOR_ARROW
	held_edges=[0,0]
	if target!=Screen.DUEL: hush()
	queue_redraw()

func new_match()->void:
	if mode==Match.REPLAY:
		duel=Match.new(roster,latest.ids,latest.tier,mode,latest.archive)
	else:
		duel=Match.new(roster,picks,difficulty,mode,[],0,drivers if mode==Match.SOLO else [])
	local_seat=duel.human_seat
	if mode==Match.LAB: duel.sim.set_training_power(lab_power)
	duel.key_labels=data.names(0)
	reset_stage()
	speech.begin(duel)
	goto(Screen.DUEL)

func replay()->void:
	if latest.is_empty(): return
	replay_return=screen
	mode=Match.REPLAY
	new_match()

func close_replay()->void:
	if OS.get_cmdline_user_args().has("--demo") and duel.done:
		print("DEMO finished ",duel.wins," replay exact ",duel.stats==latest.stats)
	mode=latest.mode
	if mode in [Match.SOLO,Match.LOCAL] and latest.has("drivers"):
		mode=Match.SOLO
		drivers=latest.drivers.duplicate()
	picks=latest.ids.duplicate()
	difficulty=latest.tier
	goto(replay_return,2 if replay_return==Screen.RESULT else 0)

func commands()->void:
	library_return=screen
	if screen==Screen.DUEL: library_return=Screen.PAUSE
	if screen!=Screen.ARCHIVE: dossier=picks[pick_seat if screen==Screen.PICK else local_seat if screen in [Screen.PAUSE,Screen.DUEL] else 0]
	guide_page=0
	return_cursor=cursor
	goto(Screen.MOVES)

func back()->void:
	if lobby.open:
		lobby.action(self,"back")
		return
	if screen==Screen.ARCHIVE and folio.artwork_only:
		folio.artwork_only=false
		return
	if capture>=0:
		capture=-1
		return
	match screen:
		Screen.HOME: cursor=HOME_NAMES.size()-1
		Screen.MOVES: goto(library_return,return_cursor)
		Screen.PAUSE: goto(Screen.DUEL)
		Screen.DUEL: goto(Screen.PAUSE)
		Screen.THEATER:
			gallery_auto=false
			goto(Screen.MOVES)
		Screen.KEYS: goto(Screen.OPTIONS,keyseat+6)
		Screen.RECORDS: goto(Screen.HOME,4)
		Screen.ARCHIVE: goto(Screen.HOME,3)
		Screen.OPTIONS: goto(Screen.HOME,5)
		Screen.PICK: goto(Screen.OFFLINE,maxi(0,LOCAL_MODES.find(mode)))
		Screen.OFFLINE: goto(Screen.HOME)
		_: goto(Screen.HOME)

func choose_relative(way:int)->void:
	if screen==Screen.PICK: cursor=pick_seat
	change(way,true)

func choose_seat(id:int)->void:
	if id!=pick_seat: preview_form=false
	pick_seat=id
	cursor=id

func toggle_form()->void:
	if screen not in [Screen.ARCHIVE,Screen.MOVES,Screen.THEATER]: return
	if dossier not in [4,5] or (screen==Screen.THEATER and gallery_group=="barrage"): return
	preview_form=not preview_form
	if screen==Screen.THEATER: gallery_frame=mini(gallery_frame,gallery_ids().size()-1)
	sfx(SLASH,-19,1.36)

func cycle_driver(side:int,delta:int)->void:
	choose_seat(side)
	cursor=2+2*side
	drivers[side]=posmod(drivers[side]+1+delta,Match.TIERS.size()+1)-1

func change(delta:int,horizontal:bool)->void:
	match screen:
		Screen.OFFLINE: cursor=posmod(cursor+delta,LOCAL_NAMES.size())
		Screen.HOME:
			cursor=posmod(cursor+delta,HOME_NAMES.size())
			if OS.has_feature("web") and cursor==1: cursor=2 if delta>0 else 0
		Screen.PICK:
			if horizontal:
				if cursor<2:
					choose_seat(cursor)
					picks[cursor]=posmod(picks[cursor]+delta,roster.size())
					preview_form=false
				elif mode==Match.SOLO and cursor in [2,4]: cycle_driver((cursor-2)/2,delta)
				elif cursor==2: difficulty=posmod(difficulty+delta,Match.TIERS.size())
			else:
				var order:=[0,2,1,4,3] if mode==Match.SOLO else ([0,1,2,3] if mode==Match.LAB else [0,1,3])
				cursor=order[posmod(order.find(cursor)+delta,order.size())]
				if cursor<2: choose_seat(cursor)
				elif mode==Match.SOLO and cursor in [2,4]: pick_seat=(cursor-2)/2
		Screen.ARCHIVE,Screen.MOVES:
			if horizontal or screen==Screen.MOVES:
				dossier=posmod(dossier+delta,roster.size())
				preview_form=false
			else: folio.cycle_skill(delta)
		Screen.THEATER:
			gallery_auto=false
			if horizontal:
				gallery_frame=posmod(gallery_frame+delta,gallery_ids().size())
			else:
				var list:=gallery_list()
				choose_group(list[posmod(list.find(gallery_group)+delta,list.size())])
		Screen.OPTIONS:
			if not horizontal: cursor=posmod(cursor+delta,9)
			elif cursor<3:
				data.levels[cursor]=posmod(data.levels[cursor]+delta,11 if cursor==0 else 4)
				data.save()
			elif cursor==3:
				data.music_level=posmod(data.music_level+delta,11)
				data.save()
			elif cursor==4:
				data.voice_level=posmod(data.voice_level+delta,11)
				data.save()
			elif cursor==5: fullscreen()
		Screen.KEYS:
			var count:int=B.SLOTS[keyseat].size()
			cursor=posmod(cursor+delta*((count+1)/2 if horizontal else 1),count)
		Screen.RECORDS: cursor=1-cursor
		Screen.RESULT: cursor=posmod(cursor+delta,4)
		Screen.PAUSE: cursor=posmod(cursor+delta,3 if mode==Match.REPLAY else 5)
	hover=""
	sfx(PARRY,-26,1.8,0.025)

func fullscreen()->void:
	if test_mode: return
	var was_full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if was_full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func confirm()->void:
	match screen:
		Screen.HOME:
			match cursor:
				0: goto(Screen.OFFLINE)
				1: lobby.enter(self)
				2: commands()
				3:
					dossier=picks[0]
					goto(Screen.ARCHIVE)
				4: goto(Screen.RECORDS)
				5: goto(Screen.OPTIONS)
				6:
					if OS.has_feature("web"): fullscreen()
					else: shutdown()
		Screen.OFFLINE:
			mode=LOCAL_MODES[cursor]
			goto(Screen.PICK)
		Screen.PICK:
			if cursor==3: new_match()
			else: change(1,false)
		Screen.ARCHIVE: folio.toggle_focus()
		Screen.MOVES: guide_page=1-guide_page
		Screen.THEATER: gallery_auto=not gallery_auto
		Screen.RECORDS: replay()
		Screen.PAUSE:
			if mode==Match.REPLAY:
				match cursor:
					0: goto(Screen.DUEL)
					1: new_match()
					2: close_replay()
			else:
				match cursor:
					0: goto(Screen.DUEL)
					1: commands()
					2: new_match()
					3: goto(Screen.PICK)
					4: goto(Screen.HOME)
		Screen.RESULT:
			match cursor:
				0: new_match()
				1: goto(Screen.PICK)
				2: replay()
				3: goto(Screen.HOME)
		Screen.OPTIONS:
			if cursor<=5: change(1,true)
			elif cursor<=7:
				keyseat=cursor-6
				goto(Screen.KEYS)
			else:
				data.keys=Profile.STANDARD.duplicate(true)
				data.levels=[7,2,2]
				data.music_level=5
				data.voice_level=8
				data.save()
		Screen.KEYS: capture=B.SLOTS[keyseat][cursor]
	sfx(SLASH,-19,1.54)

func open_gallery()->void:
	gallery_group="base"
	gallery_dir=1
	gallery_frame=0
	gallery_auto=false
	goto(Screen.THEATER)

func press(key:int)->void:
	if screen==Screen.HOME and key==KEY_N and not lobby.open:
		lobby.enter(self)
		return
	if lobby.open and key in [KEY_TAB,KEY_ENTER,KEY_KP_ENTER]: return
	if screen==Screen.ARCHIVE and (key==KEY_H or (folio.artwork_only and key in [KEY_ENTER,KEY_KP_ENTER])):
		folio.artwork_only=not folio.artwork_only
		return
	if capture>=0:
		if key==KEY_ESCAPE:
			capture=-1
		elif key not in [KEY_TAB,KEY_ENTER,KEY_KP_ENTER,KEY_NONE] and not (key>=KEY_F1 and key<=KEY_F12):
			data.rebind(keyseat,capture,key)
			capture=-1
		return
	if key==KEY_F11:
		fullscreen()
		return
	if key==KEY_ESCAPE:
		back()
		return
	if screen==Screen.DUEL:
		if key==KEY_TAB and mode!=Match.REPLAY:
			commands()
			return
		if key==KEY_ENTER and duel.intro>1:
			duel.intro=1
			return
		if mode==Match.LAB and key==KEY_F9 and picks[0]==5:
			var fighter=duel.sim.fighters[0]
			var low:bool=not fighter.low_lab
			duel.training_key(KEY_F3)
			duel.sim.set_training_power(lab_power)
			reset_stage()
			fighter=duel.sim.fighters[0]
			fighter.low_lab=low
			if low:
				fighter.hp=roster[fighter.id].stats.hp*35/100-1
				fighter.power=maxi(200,fighter.power)
				if lab_power==100:
					lab_power=200
					duel.sim.set_training_power(lab_power)
			return
		if mode==Match.LAB and key>=KEY_F1 and key<=KEY_F8:
			if key==KEY_F8:
				var steps:=[-1,100,200,300]
				lab_power=steps[(steps.find(lab_power)+1)%steps.size()]
				duel.sim.set_training_power(lab_power)
			elif key==KEY_F7:
				duel.paused_lab=true
				run_tick(true)
			else:
				duel.training_key(key)
				if key==KEY_F3:
					duel.sim.set_training_power(lab_power)
					reset_stage()
					speech.begin(duel)
			speech.stream_paused=duel.paused_lab
			return
		if mode!=Match.REPLAY:
			for seat in 2:
				var index=data.keys[seat].find(key)
				if index>=0: held_edges[seat]|=B.keyboard_bit(data.keys[seat],index)
		return
	match key:
		KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_J: confirm()
		KEY_UP,KEY_W: change(-1,false)
		KEY_DOWN,KEY_S: change(1,false)
		KEY_LEFT,KEY_A: change(-1,true)
		KEY_RIGHT,KEY_D: change(1,true)
		KEY_TAB:
			if screen in [Screen.PICK,Screen.ARCHIVE]: commands()
			elif screen in [Screen.MOVES,Screen.THEATER]: swap_actor()
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:
			if screen in [Screen.PICK,Screen.ARCHIVE]: folio.select_skill(key-KEY_1)
		KEY_PAGEUP,KEY_PAGEDOWN:
			if screen in [Screen.PICK,Screen.ARCHIVE]: folio.scroll_by(-110 if key==KEY_PAGEUP else 110)
		KEY_F: toggle_form()
		KEY_R:
			if screen==Screen.THEATER: gallery_dir*=-1
		KEY_F8:
			if screen==Screen.MOVES: open_gallery()
		KEY_L:
			if screen==Screen.HOME: notices.popup_centered()

func pointer(code:String)->void:
	if code=="account" and screen==Screen.HOME and not lobby.open:
		access.show(self)
		return
	if code=="online":
		lobby.enter(self)
		return
	if lobby.open and code!="pause": return
	if code.begins_with("touch_"):
		var k=code.trim_prefix("touch_")
		if k in ["size","alpha"]: data.touch[k]=(data.touch[k]+1)%3
		else: data.touch[k]=not data.touch[k]
		pad.configure(data.touch)
		data.save()
		return
	if code=="illustration" and screen==Screen.ARCHIVE:
		folio.artwork_only=true
		return
	if code.begins_with("hero"):
		var id:=code.substr(4).to_int()
		if id<0 or id>=roster.size(): return
		preview_form=false
		if screen==Screen.ARCHIVE: dossier=id
		elif screen==Screen.PICK:
			cursor=pick_seat
			picks[pick_seat]=id
		sfx(PARRY,-26,1.8,0.025)
	elif code.begins_with("driver") and mode==Match.SOLO:
		cycle_driver(code[6].to_int(),-1 if code.ends_with("-") else 1)
	elif code.begins_with("seat"): choose_seat(code.substr(4).to_int())
	elif code.begins_with("skill"): folio.select_skill(code.substr(5).to_int())
	elif code.begins_with("row"):
		cursor=code.substr(3).to_int()
		confirm()
	elif code.begins_with("tier"):
		difficulty=code.substr(4).to_int()
		cursor=2
	elif code.begins_with("less"):
		cursor=code.substr(4).to_int()
		change(-1,true)
	elif code.begins_with("clip"):
		choose_group(code.substr(4))
	elif code.begins_with("cel"):
		gallery_frame=code.substr(3).to_int()
		gallery_auto=false
	elif code in ["p0-","p0+","p1-","p1+"]:
		cursor=code[1].to_int()
		change(1 if code.ends_with("+") else -1,true)
	else:
		match code:
			"browse-","browse+": choose_relative(1 if code.ends_with("+") else -1)
			"form": toggle_form()
			"commands": commands()
			"back","pause": back()
			"replay": replay()
			"board": cursor=1-cursor
			"start": new_match()
			"guide","auto": confirm()
			"switch": swap_actor()
			"mirror": gallery_dir*=-1
			"art": open_gallery()

func _input(e:InputEvent)->void:
	if notices and notices.visible: return
	if access.visible:
		access.input(self,e)
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F10 and access.available:
		if screen==Screen.HOME and not lobby.open:
			access.show(self,access.link.account=="")
		elif access.link.account:
			if Time.get_ticks_msec()<logout_until:
				logout_until=0
				access.link.logout()
			else: logout_until=Time.get_ticks_msec()+2600
		return
	if lobby.open and not lobby.net.playing:
		lobby.input(self,e)
		return
	if screen==Screen.DUEL and touch_enabled() and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		pad.handle(self,e)
		return
	if screen in [Screen.PICK,Screen.ARCHIVE] and folio.gesture(self,e): return
	if OS.has_feature("web") and e is InputEventScreenTouch and e.pressed:
		if capture>=0:
			capture=-1
			return
		var taps=hit_areas.keys()
		taps.reverse()
		for code in taps:
			if hit_areas[code].has_point(e.position):
				pointer(code)
				break
		return
	if e is InputEventKey and e.pressed and not e.echo:
		press(e.keycode)
	elif e is InputEventJoypadButton and e.pressed and capture<0:
		if e.button_index==JOY_BUTTON_START: press(KEY_ESCAPE if screen==Screen.DUEL else KEY_ENTER)
		elif screen!=Screen.DUEL:
			var buttons={JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,
				JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
				JOY_BUTTON_Y:KEY_TAB,JOY_BUTTON_X:KEY_F8 if screen==Screen.MOVES else KEY_F,
				JOY_BUTTON_LEFT_SHOULDER:KEY_PAGEUP,JOY_BUTTON_RIGHT_SHOULDER:KEY_PAGEDOWN}
			if buttons.has(e.button_index): press(buttons[e.button_index])
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		var click:bool=e is InputEventMouseButton and e.pressed
		if click and e.button_index==MOUSE_BUTTON_RIGHT:
			back()
			return
		if capture>=0:
			if click: capture=-1
			return
		var codes=hit_areas.keys()
		codes.reverse()
		for k in codes:
			if hit_areas[k].has_point(e.position):
				hover=k
				if k.begins_with("row"): cursor=k.substr(3).to_int()
				mouse_default_cursor_shape=CURSOR_POINTING_HAND
				if click and e.button_index==MOUSE_BUTTON_LEFT: pointer(k)
				return
		hover=""
		mouse_default_cursor_shape=CURSOR_ARROW
	queue_redraw()
