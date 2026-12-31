extends RefCounted
const Link=preload("res://net/tail_link.gd")
var link:=Link.new()
var visible:=false
var selected:=0
var enter_lobby:=false
var guest
var available:=OS.has_feature("windows") and not OS.has_feature("web")

func install(page)->void:
	guest=page.data
	visible=available and not page.test_mode and not OS.get_cmdline_user_args().has("--demo")
	link.signed_in.connect(_bound.bind(page))
	link.signed_out.connect(_offline.bind(page))

func _bound(page)->void:
	var path:String=guest.filename.get_base_dir().path_join("player-"+link.account+".cfg")
	page.data=page.Profile.new(path)
	if not FileAccess.file_exists(path):
		# Use the existing keyboard and volume settings, keeping scores separate.
		page.data.keys=guest.keys.duplicate(true)
		page.data.levels=guest.levels.duplicate()
		page.data.music_level=guest.music_level
		page.data.voice_level=guest.voice_level
		page.data.save()
	page.pad.configure(page.data.touch)
	page.latest={}
	page.goto(page.Screen.HOME,1)
	visible=false
	if enter_lobby: page.lobby.enter(page)
	enter_lobby=false

func _offline(page)->void:
	if page.lobby.open: page.lobby.leave(page)
	page.data=guest
	page.capture=-1
	page.logout_until=0
	page.latest={}
	page.pad.configure(guest.touch)
	page.goto(page.Screen.HOME)
	visible=true
	selected=0
	enter_lobby=false

func show(page,play:=false)->void:
	if not available: return
	visible=true
	enter_lobby=play
	selected=int(play)
	link.notice=""
	page.hover=""
	page.hit_areas.clear()

func act(page,action:String)->void:
	if link.leaving: return
	if action=="first":
		if link.running() and not link.account: link.close()
		visible=false
		enter_lobby=false
		page.hit_areas.clear()
		page.hover=""
	elif action=="second":
		if link.account: link.logout()
		elif not link.running():
			enter_lobby=true
			link.login()
		elif link.auth_url: OS.shell_open(link.auth_url)
	elif action=="devices": OS.shell_open("https://login.tailscale.com/admin/machines")

func input(page,e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_UP,KEY_DOWN,KEY_W,KEY_S: selected=1-selected
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: act(page,"second" if selected else "first")
			KEY_ESCAPE: act(page,"first")
			KEY_N: act(page,"second")
			KEY_F11: page.fullscreen()
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN: selected=1-selected
			JOY_BUTTON_A,JOY_BUTTON_START: act(page,"second" if selected else "first")
			JOY_BUTTON_B: act(page,"first")
	elif e is InputEventMouseButton or e is InputEventMouseMotion:
		page.hover=""
		for key in page.hit_areas:
			if page.hit_areas[key].has_point(e.position):
				page.hover=key
				if key in ["first","second"]: selected=int(key=="second")
				if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: act(page,key)
				break
		page.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if page.hover else Control.CURSOR_ARROW

func draw(page)->void:
	page.hit_areas.clear()
	page.draw_texture_rect(page.BACK,page.CANVAS,false)
	page.embers(page.ambient)
	page.leaves(page.ambient)
	page.folio._shade(page,Rect2(0,0,1140,1080),Color("050c16de"),Color("050c1600"),false)
	page.box(Rect2(101,208,8,154),page.RED)
	page.label("The ANGER OF",139,261,46,page.GOLD)
	page.label("ZHICHENG",133,360,91)
	page.line(101,416,679,416,Color("997747"))
	page.diamond(684,416,6,page.GOLD)
	var bound:=link.account!=""
	var waiting:=link.running() and not bound
	var title:="选择游玩方式"
	if bound: title=link.nickname+"   /   "+link.account.left(6).to_upper()
	elif waiting: title="正在登录"
	page.label(title,112,481,31,page.GOLD)
	var names:=["继续游玩" if bound else ("取消并离线" if waiting else "离线游玩"),"退出登录" if bound else ("重新打开浏览器" if link.auth_url else ("等待授权…" if waiting else "登录联机"))]
	for i in 2:
		var y:=563+i*99
		var chosen:=selected==i
		var rect:=Rect2(96,y-57,604,90)
		page.hot("second" if i else "first",rect)
		if chosen: page.stroke(93,y-55,595,88,Color("b62514"))
		else: page.plate(rect,Color("071320bd"))
		page.diamond(135,y-10,7 if chosen else 4,page.IVORY if chosen else page.GOLD)
		page.label(names[i],166,y+4,36)
		page.label(("PLAY" if bound else "OFFLINE") if i==0 else "TAILSCALE",511,y,19,page.IVORY if chosen else page.GOLD,false,true)
	page.label(link.notice if link.notice else ("战绩保存在本机，退出后切回离线存档" if bound else "离线无需账号。首次登录将在浏览器中授权。"),109,781,24,page.GOLD if link.notice else page.IVORY)
	if bound: page.button("devices","管理授权设备  ↗",Rect2(106,825,300,68),false,24)
	else: page.label("Tailscale 将绑定独立的本机战绩，按 F10 管理账号",110,829,22,page.DIM)
	page.label("↑ ↓   选择      Enter   确认      F11   全屏",105,990,22,page.DIM)
