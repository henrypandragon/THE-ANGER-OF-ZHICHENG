extends Control

const Moves = preload("res://data/motions.gd")
const BACK = preload("res://art/menu/pier_07.png")
const SERIF = preload("res://fonts/NotoSerifSC-Bold.ttf")
const SLASH = preload("res://audio/blade.wav")
const PARRY = preload("res://audio/guard.wav")
const IVORY := Color("f9e8cc")
const GOLD := Color("efb672")
const DIM := Color("b4b6b6")
const INK := Color("0a1018")
const RED := Color("c8301a")
const ITEMS = ["雷刃突刺", "枪剑防反", "场景鉴赏", "退出预览"]
const TAGS = ["THRUST", "RIPOSTE", "LANDSCAPE", "EXIT"]
const CANVAS := Rect2(0,0,1920,1080)
const SPEEDS := [1.0, 0.5, 0.25]
enum Page { MENU, PLAY, SCENE }
var page := Page.MENU
var selection := 0
var move := 0
var speed := 0
var direction := 1
var tick := 0
var phase := 0.0
var playing := false
var muted := false
var elapsed := 0.0
var ambient := 0.0
var stream := AudioStreamPlayer.new()
var fx := AudioStreamPlayer.new()
var hit_areas := {}
var brush := PackedVector2Array()
var still := false
var notices: AcceptDialog

func _ready() -> void:
	add_child(stream)
	add_child(fx)
	notices = AcceptDialog.new()
	notices.title = "Godot Engine / Noto Serif SC"
	var details := TextEdit.new()
	details.editable = false
	details.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	details.custom_minimum_size = Vector2(660,370)
	details.text = Engine.get_license_text() + "\n\n" + FileAccess.get_file_as_string("res://fonts/OFL.txt")
	for entry in Engine.get_copyright_info():
		details.text += "\n\n" + str(entry.name)
		for part in entry.parts:
			details.text += "\n" + str(part.license) + "\n" + "\n".join(part.copyright)
	var licenses := Engine.get_license_info()
	for name_id in licenses:
		details.text += "\n\n"+name_id+"\n"+licenses[name_id]
	notices.add_child(details)
	add_child(notices)
	var rng := RandomNumberGenerator.new()
	rng.seed = 786
	# Frayed silhouette of a flat brush swipe, shared by the menu and selection strip.
	for i in 61:
		brush.append(Vector2(rng.randf_range(0.83,1.11),i/60.0))
	for i in 61:
		brush.append(Vector2(rng.randf_range(-0.08,0.01),1.0-i/60.0))
	queue_redraw()

func _process(dt: float) -> void:
	if still:
		return
	ambient += dt
	elapsed += dt
	if page == Page.PLAY and playing:
		phase += minf(dt,0.1)*60.0*SPEEDS[speed]
		while phase >= 1.0:
			phase -= 1.0
			tick += 1
			if tick >= Moves.first_tick(move,6)+42:
				tick = 0
			if tick == Moves.first_tick(move,3):
				sound(fx,SLASH,1.22 if move == 0 else 0.68,-5.0)
			if move == 1 and tick == Moves.first_tick(move,2):
				sound(stream,PARRY,1.0,-5.0)
	queue_redraw()

func sound(player: AudioStreamPlayer, clip: AudioStream, pitch: float, db: float) -> void:
	if muted or still:
		return
	player.stop()
	player.stream = clip
	player.pitch_scale = pitch
	player.volume_db = db
	player.play()

func stop_audio() -> void:
	stream.stop()
	fx.stop()

func _draw() -> void:
	hit_areas.clear()
	draw_texture_rect(BACK,CANVAS,false)
	if page == Page.SCENE:
		if elapsed < 2:
			box(Rect2(1620,970,250,56),Color("09111cda"))
			hot("back",Rect2(1620,970,250,56))
			label("单击或 Esc 返回",1745,1007,24,IVORY,true)
		return
	box(CANVAS,Color(0.01,0.03,0.06,0.12 if page == Page.MENU else 0.36))
	for i in 28:
		var q := fposmod(i*193.3+ambient*(14+i%9),1970.0)-15
		var v := fposmod(850+i*67-ambient*(12+i%14),1120)
		var c := Color(1,0.43,0.17,0.45+sin(i+ambient)*0.29)
		draw_line(Vector2(q,v),Vector2(q+5+i%7,v-3),c,1.6+i%3,true)
	if page == Page.MENU:
		draw_menu()
	else:
		draw_action()

func label(value: String,x: float,y: float,sz: int,col: Color=IVORY,center: bool=false,latin: bool=false) -> void:
	var font: Font = ThemeDB.fallback_font if latin else SERIF
	var off := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*0.5 if center else 0.0
	var pos := Vector2(x-off,y)
	draw_string(font,pos+Vector2(1,3),value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color("00000080"))
	draw_string(font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func box(area: Rect2,col: Color) -> void:
	draw_rect(area,col)

func hot(action: String,area: Rect2) -> void:
	hit_areas[action] = area

func stroke(x: float,y: float,w: float,h: float,col: Color) -> void:
	var shape := PackedVector2Array()
	for p in brush:
		shape.append(Vector2(x+p.x*w,y+(p.y-p.x*0.07)*h))
	draw_colored_polygon(shape,col)

func diamond(x: float,y: float,r: float,col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y)]),col)

func draw_menu() -> void:
	# The location tag stays unrelated to the eventual game title.
	box(Rect2(119,142,7,116),RED)
	label("M O T I O N    /    0 1",149,166,22,GOLD,false,true)
	label("招式演练",143,253,72)
	draw_line(Vector2(124,304),Vector2(577,304),Color("85745a"),2)
	diamond(589,304,6,GOLD)
	for i in ITEMS.size():
		var y := 419+i*108
		var active := selection == i
		hot(str(i),Rect2(96,y-64,530,97))
		if active:
			stroke(87,y-59,509,88,Color("b52514"))
			diamond(114,y-14,11,IVORY)
			diamond(114,y-14,6,RED)
		else:
			diamond(114,y-14,5,Color("a17d55"))
		var offset := 18 if active else 0
		label(ITEMS[i],150+offset,y,41 if active else 37,IVORY if active else Color("cec8bd"))
		label(TAGS[i],379+offset,y-3,19,IVORY if active else Color("9b948a"),false,true)
	box(Rect2(121,933,6,26),RED)
	label("↑ ↓   选择      Enter   确认      F11   全屏",146,955,23,DIM)
	label("动作样片     /     0.1          L   许可信息",121,1008,20,Color("a89886"))
	box(Rect2(1762,744,65,250),Color("090f16e8"))
	draw_rect(Rect2(1768,750,53,238),Color("b48e59"),false,1.5)
	for j in 4:
		label("第七码头"[j],1794,803+j*51,29,IVORY,true)

func draw_action() -> void:
	var item: Dictionary = Moves.CLIPS[move]
	var cel := Moves.cel_at(move,tick)
	var tint: Color = item.color
	var duration := Moves.first_tick(move,6)
	# Ink at ground level gives every cel a consistent point of contact.
	for i in 24:
		box(Rect2(0,746-i*8,1920,8),Color(0.02,0.04,0.067,pow(1.0-i/24.0,1.8)*0.97))
	box(Rect2(0,754,1920,326),Color("080f17"))
	stroke(700,710,851,43,Color("080f17f0"))
	draw_line(Vector2(544,737),Vector2(1680,737),Color("ba936a80"),2)
	var dist: float = item.travel[cel]
	var s := 1.12
	var root := Vector2(1110+direction*(dist-item.travel[5]*0.5)*s,736)
	draw_set_transform(root,0,Vector2(1,0.09))
	draw_circle(Vector2.ZERO,224,Color("030610ed"))
	draw_set_transform(Vector2.ZERO)
	Moves.pose(self,move,cel,root,s,direction)
	if cel == 3 or (cel == 2 and move == 1):
		var tip: Vector2 = item.tip if cel == 3 else Vector2(107,-368)
		var contact := root+tip*Vector2(direction,1)*s
		if move == 0:
			lightning(contact)
		elif cel == 3:
			draw_colored_polygon(PackedVector2Array([contact+Vector2(0,-18),contact+Vector2(204*direction,1),contact+Vector2(0,18)]),Color("ff7c1bd8"))
		spark(contact,tint,cel == 2)
	label("动作分解     /     0%d    —    02" % (move+1),105,108,26,GOLD)
	label(item.name,99,224,84)
	label(item.en,108,274,22,DIM,false,true)
	stroke(110,318,285,60,Color("932916"))
	label(item.input,135,360,28)
	label("0%d" % (cel+1),100,556,94,tint)
	label("  /  06",215,554,31,DIM)
	label(item.poses[cel],108,641,51)
	var a := Moves.first_tick(move,cel)
	var b := Moves.first_tick(move,cel+1)
	label("F%02d – %02d    ·    %d 帧" % [a+1,b,b-a],110,694,24,DIM)
	hot("back",Rect2(1650,52,196,67))
	box(hit_areas.back,Color("080f17de"))
	label("Esc    返回",1747,96,25,IVORY,true)
	for i in 6:
		var x := 90+i*292
		var sel := i == cel
		hot("c%d"%i,Rect2(x,783,278,168))
		box(hit_areas["c%d"%i],Color("36313b") if sel else Color("18212a"))
		if sel:
			draw_rect(hit_areas["c%d"%i],tint,false,2)
		Moves.pose(self,move,i,Vector2(x+131,934),0.28,direction)
		label("0%d"%(i+1),x+15,820,21,tint if sel else DIM,false,true)
		label(item.poses[i],x+199,930,20,IVORY if sel else DIM)
	box(Rect2(90,963,1738,3),Color("3d4248"))
	box(Rect2(90,963,1738.0*minf(1,(tick+1.0)/duration),3),tint)
	var hints := [["play","空格  "+("暂停" if playing else "播放"),230],["prev","←  上一姿势",227],
		["next","下一姿势  →",228],["switch","Tab  换招",216],["speed","V  "+str(SPEEDS[speed])+" 倍速",215],
		["flip","F  转向",177],["mute","M  "+("开声音" if muted else "静音"),176],["once","R  重播",198]]
	var px := 88
	for hint in hints:
		var w: int = hint[2]
		hot(hint[0],Rect2(px,977,w-8,77))
		label(hint[1],px+w/2,1027,24,GOLD if hint[0] == "play" else IVORY,true)
		px += w

func lightning(contact: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 97 + tick/2
	for n in [-1,1]:
		var path := PackedVector2Array([contact])
		for i in range(1,14):
			var y: float = n*(sin(PI*i/14.0)*36+rng.randf_range(-22,22))
			path.append(contact+Vector2(-i*direction*18,y))
		draw_polyline(path,Color("9154fe8a"),10,true)
		draw_polyline(path,Color("d0caff"),2.5,true)

func spark(p: Vector2,accent: Color,guard: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var radius := 126.0 if guard else 106.0
	for j in 18:
		var u := Vector2.from_angle(rng.randf_range(0,TAU))
		var side := u.orthogonal()*rng.randf_range(1,6)
		var end := p+u*rng.randf_range(29,radius)
		draw_colored_polygon(PackedVector2Array([p+side,p-side,end]),accent)
		draw_line(p,end,IVORY,1.9,true)
		if j%2 == 0:
			draw_line(end+u*13,end+u*33,accent,3,true)
	draw_circle(p,11,Color.WHITE)

func select_pose(i: int) -> void:
	playing = false
	tick = Moves.first_tick(move,posmod(i,6))
	phase = 0
	stop_audio()

func enter_clip(id: int) -> void:
	page = Page.PLAY
	selection = id
	move = id
	stop_audio()
	tick = 0
	phase = 0
	playing = true

func action(key: String) -> void:
	if key == "full":
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if page == Page.MENU:
		if key.is_valid_int():
			selection = int(key)
			key = "play"
		match key:
			"prev": selection = posmod(selection-1,4)
			"next": selection = posmod(selection+1,4)
			"back": selection = 3
			"play":
				if selection == 3:
					get_tree().quit()
				elif selection == 2:
					page = Page.SCENE
					elapsed = 0
				else:
					enter_clip(selection)
	elif key == "back" or page == Page.SCENE:
		stop_audio()
		page = Page.MENU
		playing = false
	else:
		var cel := Moves.cel_at(move,tick)
		match key:
			"play":
				playing = not playing
				if not playing:
					stop_audio()
				elif tick >= Moves.first_tick(move,6):
					tick = 0
			"prev": select_pose(cel-1)
			"next": select_pose(cel+1)
			"switch": enter_clip(1-move)
			"speed": speed = (speed+1)%SPEEDS.size()
			"flip": direction *= -1
			"once": enter_clip(move)
			"mute":
				muted = not muted
				stop_audio()
			_:
				if key.begins_with("c"):
					select_pose(key.substr(1).to_int())
	hit_areas.clear()
	queue_redraw()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_F11: action("full")
			KEY_L: notices.popup_centered()
			KEY_ESCAPE: action("back")
			KEY_ENTER,KEY_SPACE: action("play")
			KEY_LEFT,KEY_A: action("prev")
			KEY_RIGHT,KEY_D: action("next")
			KEY_UP,KEY_W: action("prev" if page == Page.MENU else "switch")
			KEY_DOWN,KEY_S: action("next" if page == Page.MENU else "switch")
			KEY_TAB: action("switch")
			KEY_F: action("flip")
			KEY_M: action("mute")
			KEY_R: action("once")
			KEY_V: action("speed")
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		var click: bool = e is InputEventMouseButton and e.pressed
		if click and (e.button_index == MOUSE_BUTTON_RIGHT or page == Page.SCENE):
			action("back")
			return
		for k in hit_areas:
			if hit_areas[k].has_point(e.position):
				if page == Page.MENU:
					selection = int(k)
				mouse_default_cursor_shape = CURSOR_POINTING_HAND
				if click and e.button_index == MOUSE_BUTTON_LEFT:
					action(k)
				return
		mouse_default_cursor_shape = CURSOR_ARROW
