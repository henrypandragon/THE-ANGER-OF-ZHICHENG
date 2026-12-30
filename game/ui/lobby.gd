extends RefCounted
const Versus=preload("res://net/versus.gd")
const Release=preload("res://net/release_check.gd")
var gate=Release.new()
var last_attempt:=""
var retry_room:=false
var pending_action:=""
var check_required:=false
var net
var pictures:=[null,null]
var shown:=[-1,-1]
var url:=LineEdit.new()
var code:=LineEdit.new()
var options:=CheckButton.new()
var result:=""
var leave_at:=0
var open:=false
var settings:=ConfigFile.new()
const Cloud=preload("res://net/peer_cloud.gd")
const HELP="https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/blob/v0.8.2/docs/online.md"
const SITE="https://henrypandragon.github.io/THE-ANGER-OF-ZHICHENG/"
var quick:=true
var invitation:=""
const FILE="user://friend-room.cfg"

func install(page)->void:
	gate.finished.connect(checked.bind(page))
	settings.load(FILE)
	var address:="ws://127.0.0.1:8787"
	if OS.has_feature("web"):
		var host=str(JavaScriptBridge.eval("location.host",true))
		if host.ends_with(":8765"):
			address="ws://"+host.trim_suffix(":8765")+":8787"
			quick=false
		var fragment=str(JavaScriptBridge.eval("location.hash",true))
		if fragment.begins_with("#room="): invitation=Cloud.normalize(fragment)
		if invitation:
			quick=true
			enter.call_deferred(page)
	url.text=str(settings.get_value("signal","url",address)) if quick else address
	url.placeholder_text="房间服务地址或房主 IP"
	code.max_length=320
	code.text_changed.connect(clean_input)
	code.placeholder_text="输入房间码"
	options.text="使用 STUN 辅助直连"
	options.button_pressed=bool(settings.get_value("signal","stun",false))
	for field in [url,code,options]:
		page.add_child(field)
		field.hide()
		field.add_theme_font_override("font",page.SERIF)
		field.add_theme_font_size_override("font_size",30)
		field.position=Vector2(234,339) if field==url else (Vector2(1044,555) if field==code else Vector2(1265,339))
		field.size=Vector2(960 if field==url else (370 if field==code else 450),88)
		if field!=options: field.alignment=HORIZONTAL_ALIGNMENT_CENTER

func clean_input(raw:String)->void:
	var clean:=Cloud.normalize(raw)
	if not clean: clean=raw.strip_edges().to_upper().replace(" ","").replace("-","").left(7)
	if clean!=raw:
		code.text=clean
		code.caret_column=clean.length()

func show_inputs(enable:bool)->void:
	url.visible=enable and not quick
	options.visible=url.visible
	code.visible=enable
	if enable: form_enabled(true)
	if OS.has_feature("web"): Input.emulate_mouse_from_touch=enable

func enter(page)->void:
	open=true
	retry_room=false
	net=Versus.new(page.roster)
	net.started.connect(start.bind(page))
	net.finished.connect(finish.bind(page))
	result=""
	leave_at=0
	code.text=invitation
	if invitation:
		net.room.status="已填入好友房间码，确认后点加入"
		invitation=""
	pending_action=""
	check_required=OS.has_feature("windows") and not page.test_mode
	if check_required: verify(page)
	else: show_inputs(true)

func verify(page)->void:
	show_inputs(false)
	page.hit_areas.clear()
	gate.begin(page)

func checked(page)->void:
	if not open: return
	var resume:=pending_action
	pending_action=""
	if gate.state==Release.CURRENT:
		show_inputs(true)
		if resume: action(page,resume)

func render_check(page)->void:
	page.header("联机模式","O N L I N E    /    W I N D O W S")
	page.plate(Rect2(346,277,1228,524),Color("07101af7"),19)
	page.line(405,331,1515,331,Color("ab8450"))
	page.diamond(960,331,7,page.GOLD)
	var different:bool=gate.state==Release.DIFFERENT
	var checking:bool=gate.state==Release.CHECKING
	var title:="正在检查最新版本…" if checking else ("需要更新才能联机" if different else "暂时无法确认版本")
	page.label(title,960,431,46,page.IVORY,true)
	page.label("当前版本    "+gate.installed+("        /        最新版本    "+gate.latest if different else ""),960,511,30,page.GOLD,true)
	var desc:="正在连接 GitHub，单机模式不受影响" if checking else ("是否在浏览器打开 GitHub 发布页，下载最新 Windows 版？" if different else "请检查网络后重试。无法验证时仅可使用单机模式。")
	page.label(desc,960,590,27,page.DIM,true)
	if checking:
		page.button("cancel","取消检查",Rect2(760,662,400,86),false,28)
	else:
		page.button("cancel","返回首页",Rect2(553,662,376,86),false,28)
		page.button("update" if different else "retry","前往更新" if different else "重新检查",Rect2(991,662,376,86),true,28)
	if result: page.label(result,960,869,24,page.GOLD,true)

func leave(page)->void:
	gate.close()
	pending_action=""
	if net: net.room.stop()
	net=null
	pictures.fill(null)
	shown.fill(-1)
	open=false
	show_inputs(false)
	page.online_seat=-1
	page.local_seat=0
	page.mode=page.Match.SOLO
	page.goto(page.Screen.HOME)

func start(page)->void:
	pictures.fill(null)
	shown.fill(-1)
	leave_at=0
	page.mode=page.Match.LOCAL
	page.online_seat=net.room.seat
	page.local_seat=net.room.seat
	page.picks=net.picks.duplicate()
	page.duel=net.game
	page.reset_stage()
	page.speech.begin(page.duel)
	page.goto(page.Screen.DUEL)

func finish(page)->void:
	page.duel=net.game
	result="上一场    %d   :   %d     /     "%net.game.wins+("胜利" if net.game.wins[net.room.seat]==2 else "落败")
	page.goto(page.Screen.HOME)
	page.online_seat=-1
	page.local_seat=0
	leave_at=0

func poll(page)->void:
	if not open: return
	var room=net.room
	if room.pending:
		room.poll()
		if not room.pending:
			var error:String=room.status
			if net.playing:
				leave(page)
				enter(page)
			elif room.token:
				net=Versus.new(page.roster)
				net.started.connect(start.bind(page))
				net.finished.connect(finish.bind(page))
			retry_room=true
			show_inputs(not check_required or gate.state==Release.CURRENT)
			net.room.status=error
		elif room.token and code.visible: show_inputs(false)

func in_selection()->bool:
	return net.room.pending and not net.room.token.is_empty()

func form_enabled(enable:bool)->void:
	url.editable=enable
	code.editable=enable
	options.disabled=not enable

func render(page)->void:
	var room=net.room
	var now:=Time.get_ticks_msec()
	var info:String=room.status
	if room.deadline: info+="   %d s"%maxi(0,ceili((room.deadline-now)/1000.0))
	if net.playing:
		if not room.live or not net.recovered or now<leave_at:
			page.plate(Rect2(540,468,840,116),Color("080f1bf3"),12)
			page.label("再次按 Esc 或点击下方离开对局" if now<leave_at else info,960,542,32,page.GOLD,true)
		return
	page.hit_areas.clear()
	page.draw_texture_rect(page.BACK,page.CANVAS,false)
	if check_required and gate.state!=Release.CURRENT:
		render_check(page)
		return
	if in_selection():
		selection(page,info)
		return
	page.header("好友对战","P E E R    /    1   V   1")
	page.button("guide","联机说明",Rect2(1370,33,212,73),false,27)
	page.plate(Rect2(142,186,1636,758),Color("070f1af2"),16)
	page.line(197,212,1723,212,Color("957343"))
	form_enabled(not room.pending)
	if room.pending:
		page.label("正在连接好友房" if quick else "正在连接房间服务",960,302,39,page.IVORY,true)
	else:
		page.button("quick","快捷联机",Rect2(490,235,456,74),quick,30)
		page.button("custom","局域网 / 自建",Rect2(971,235,456,74),not quick,30)
	if quick:
		page.label("无需启动服务器　·　双方使用同一版本　·　房主负责战斗判定",960,396,28,page.GOLD,true)
	page.plate(Rect2(213,467,703,281),Color("172638e6"),12)
	page.plate(Rect2(975,467,728,281),Color("172638e6"),12)
	page.label("房主　/　1P",292,523,28,page.GOLD)
	page.label("好友　/　2P",1049,523,28,page.GOLD)
	if room.pending:
		page.button("abort","取消连接",Rect2(290,555,538,88),false,33)
	else:
		page.button("create","重新创建" if retry_room and last_attempt=="create" else "创建房间",Rect2(290,555,538,88),true,33)
		page.button("join","重试" if retry_room and last_attempt=="join" else "加入",Rect2(1436,555,204,88),false,32)
	page.label("创建后分享房间码"+("或邀请链接" if quick else ""),560,699,26,page.IVORY,true)
	page.label("输入六位房间码"+("，也可以粘贴邀请链接" if quick else ""),1340,699,26,page.IVORY,true)
	if quick:
		page.label("使用 PeerJS 公共配对及 Google / Cloudflare STUN。直连双方可见网络地址，请只邀请可信好友。",960,813,24,page.DIM,true)
	else:
		page.label("房主运行 Host-LAN.cmd，双方填窗口里的地址或房主 IP。127.0.0.1 仅限同一台电脑。",960,813,25,page.DIM,true)
	page.label(info,960,889,27,page.GOLD,true)
	page.label("Esc   离开      /      对战中无法单方暂停      /      断线保留 15 秒",960,1019,24,page.DIM,true)

# Both sides use the same face-centred crop, clipped along a diagonal.
func portrait(page,i:int,present:bool)->void:
	var id:int=net.picks[i] if present else -1
	if shown[i]!=id:
		shown[i]=id
		pictures[i]=page.folio._load_art(6 if id==5 else (8 if id==6 else id)) if present else null
	var top:=Vector2(1030,143)
	var foot:=Vector2(890,842)
	var shape:=PackedVector2Array([Vector2(0,143),top,foot,Vector2(0,842)] if i==0 else [top,Vector2(1920,143),Vector2(1920,842),foot])
	var picture:Texture2D=pictures[i]
	if not picture:
		page.draw_colored_polygon(shape,Color("07101cd1"))
		return
	var sz:=picture.get_size()
	sz*=maxf(1030.0/sz.x,699.0/sz.y)
	var uv:=PackedVector2Array()
	for point in shape:
		uv.append((point-Vector2(445+i*1030,492.5))/sz+Vector2(0.5,0.5))
	page.draw_polygon(shape,PackedColorArray([Color.WHITE]),uv,picture)

func selection(page,info:String)->void:
	var room=net.room
	page.box(page.CANVAS,Color("060d18ea"))
	for i in 2: portrait(page,i,i==room.seat or room.live)
	page.folio._shade(page,Rect2(0,143,1920,106),Color("060b16a2"),Color("060b1600"),true)
	page.folio._shade(page,Rect2(0,481,1920,361),Color("060b1600"),Color("060b16fb"),true)
	page.line(1030,143,890,842,Color("1e1410"),11)
	page.line(1030,143,890,842,page.GOLD,2)
	page.diamond(960,493,65,page.GOLD)
	page.diamond(960,493,62,Color("10121e"))
	page.label("VS",960,508,39,page.IVORY,true)
	page.box(Rect2(79,34,7,73),page.RED)
	page.label("P E E R    /    1   V   1",108,51,18,page.GOLD,false,true)
	page.label("好友对战",105,108,44)
	page.label("房间码",655,88,28,page.GOLD)
	page.label(room.code if room.token else "······",895,93,49,page.IVORY,true,true)
	page.button("copy","复制房间码",Rect2(1040,40,222,69),false,25)
	if quick: page.button("invite","复制邀请链接",Rect2(1280,40,267,69),false,25)
	page.button("back","Esc   返回",Rect2(1636,40,204,69),false,25)
	page.line(0,142,1920,142,Color("af8958"))
	page.line(0,842,1920,842,Color("af8958"))
	for i in 2:
		var x:=465+i*990
		var mine:bool=i==room.seat
		var present:bool=mine or room.live
		var ink:=Color("ffc783") if i==0 else Color("a2daff")
		page.plate(Rect2(x-160,626,320,56),Color("070e19de"),9)
		page.label(("房主   /   1P" if not i else "好友   /   2P")+("     ·     我" if mine else ""),x,665,25,ink,true)
		page.label(page.roster[net.picks[i]].title if present else "等待好友加入",x,761,61 if present else 42,page.IVORY if present else page.DIM,true)
		if mine and not net.ready[i]:
			page.button("prev","‹",Rect2(x-380,685,91,97),false,51)
			page.button("next","›",Rect2(x+289,685,91,97),false,51)
		if present:
			page.label("已准备" if net.ready[i] else "选择中",x,814,24,Color("7eddca") if net.ready[i] else page.DIM,true)
	if room.live:
		page.button("ready","取消准备" if net.ready[room.seat] else "准备",Rect2(475,874,410,90),true,33)
		if net.can_start(): page.button("start","开始对战",Rect2(1033,874,410,90),true,33)
		else: page.label("双方准备后由房主开战",1250,932,28,page.DIM,true)
	else:
		page.label("将房间码发给好友，等待对方加入",960,934,31,page.IVORY,true)
	page.label(result+info,960,1025,25,page.GOLD,true)

func action(page,id:String)->void:
	var room=net.room
	if id in ["back","cancel"]:
		if net.playing and Time.get_ticks_msec()>leave_at:
			leave_at=Time.get_ticks_msec()+2400
		else: leave(page)
		return
	if check_required and gate.state!=Release.CURRENT:
		if id=="retry" and gate.state==Release.FAILED: verify(page)
		elif id=="update" and gate.state==Release.DIFFERENT:
			if OS.shell_open(Release.PAGE)==OK: leave(page)
			else: result="请手动打开 "+Release.PAGE
		return
	if id=="guide":
		if OS.shell_open(HELP)!=OK: room.status="请查看下载包中的 Online-Guide.txt"
		return
	if id=="abort" and not room.token:
		room.stop("已取消连接，可重新尝试")
		form_enabled(true)
		return
	match id:
		"quick","custom":
			if room.pending: return
			quick=id=="quick"
			room.status=""
			retry_room=false
			show_inputs(true)
		"create","join":
			if room.pending: return
			if url.has_focus(): url.release_focus()
			if code.has_focus(): code.release_focus()
			last_attempt=id
			if check_required and Time.get_ticks_msec()-gate.verified_at>60000:
				pending_action=id
				verify(page)
				return
			var value:=code.text.strip_edges().to_upper() if id=="join" else ""
			if id=="join" and (value.length()!=6 or (quick and not Cloud.normalize(value))):
				room.status="请核对六位房间码"
				return
			var servers:Array=settings.get_value("signal","ice",[])
			if quick:
				room.quick(value,servers)
			else:
				var address:=url.text.strip_edges()
				if address.is_valid_ip_address():
					address="ws://"+("["+address+"]" if ":" in address else address)+":8787"
				if OS.has_feature("web") and JavaScriptBridge.eval("location.protocol === 'https:'",true) and address.begins_with("ws://"):
					room.status="HTTPS 网页需要 wss://，局域网请使用房主提供的本地网页"
					return
				if options.button_pressed: servers=servers.duplicate()+[{"urls":["stun:stun.l.google.com:19302"]}]
				url.text=address
				settings.set_value("signal","url",address)
				settings.set_value("signal","stun",options.button_pressed)
				if not page.test_mode: settings.save(FILE)
				room.open(address,value,servers)
			form_enabled(not room.pending)
		"copy","invite":
			if room.token:
				var shared:String=room.code
				if id=="invite" and quick:
					shared=SITE+"#room="+room.code
				DisplayServer.clipboard_set(shared)
				room.status="已复制邀请链接" if id=="invite" else "房间码已复制    "+room.code
		"next","prev":
			if not net.ready[room.seat]: net.choose(posmod(net.picks[room.seat]+(1 if id=="next" else -1),page.roster.size()),false)
		"ready":
			if room.live: net.choose(net.picks[room.seat],not net.ready[room.seat])
		"start": net.begin()

func input(page,e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE: action(page,"abort" if net.room.pending and not net.room.token else "back")
		elif check_required and gate.state==Release.FAILED and e.keycode==KEY_ENTER: action(page,"retry")
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER] and code.visible and code.editable and not url.has_focus():
			action(page,"join" if code.text else "create")
		elif in_selection() and (net.room.live or net.room.seat==0):
			match e.keycode:
				KEY_LEFT: action(page,"prev")
				KEY_RIGHT: action(page,"next")
				KEY_ENTER: action(page,"start" if net.can_start() else "ready")
	if (e is InputEventScreenTouch and e.pressed and in_selection()) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
		for id in page.hit_areas:
			if page.hit_areas[id].has_point(e.position):
				action(page,id)
				break
