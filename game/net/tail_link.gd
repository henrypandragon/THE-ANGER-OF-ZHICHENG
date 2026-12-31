extends RefCounted
# The helper dials a one-use, loopback-only listener. No control port on the LAN.
signal event_received(event:Dictionary)
signal signed_in
signal signed_out

var listener:=TCPServer.new()
var pipe:StreamPeerTCP
var child:=-1
var nonce:=""
var incoming:=PackedByteArray()
var account:=""
var nickname:=""
var notice:=""
var auth_url:=""
var deadline:=0
var leaving:=false
var serial:=0

func running()->bool:
	return child>0

func login()->void:
	if OS.has_feature("web") or not OS.has_feature("windows") or running(): return
	var folder:=OS.get_executable_path().get_base_dir()
	if OS.has_feature("editor"): folder=ProjectSettings.globalize_path("res://../builds/v0.8.3-local").simplify_path()
	var exe:=folder.path_join("ZhichengLink.exe")
	if not FileAccess.file_exists(exe):
		notice="缺少 ZhichengLink.exe，请完整解压 Windows 版"
		return
	if listener.listen(0,"127.0.0.1")!=OK:
		notice="本机通信端口不可用，请重试"
		return
	nonce=Crypto.new().generate_random_bytes(24).hex_encode()
	child=OS.create_process(exe,[str(listener.get_local_port()),nonce,ProjectSettings.get_setting("application/config/version")])
	if child<=0:
		close("联机组件启动失败，请检查安装目录")
		return
	notice="正在连接 Tailscale…"
	deadline=Time.get_ticks_msec()+30000

func send(event:Dictionary)->bool:
	if not pipe or nonce!="" or pipe.get_status()!=StreamPeerTCP.STATUS_CONNECTED: return false
	return pipe.put_data((JSON.stringify(event)+"\n").to_utf8_buffer())==OK

func logout()->void:
	if leaving: return
	if not send({"op":"logout"}):
		close("联机组件已关闭，未确认授权撤销")
		return
	leaving=true
	notice="正在退出登录…"
	deadline=Time.get_ticks_msec()+10000

func close(reason:String="")->void:
	var was_online:=account!=""
	if not leaving: send({"op":"quit"})
	if pipe: pipe.disconnect_from_host()
	pipe=null
	listener.stop()
	child=-1
	deadline=0
	incoming.clear()
	nonce=""
	leaving=false
	auth_url=""
	account=""
	nickname=""
	notice=reason
	if was_online: signed_out.emit()

func poll()->void:
	if not running(): return
	if deadline and Time.get_ticks_msec()>=deadline:
		close("退出超时，请核查设备授权" if leaving else "登录超时，请检查网络后重试")
		return
	if not pipe and listener.is_connection_available():
		pipe=listener.take_connection()
		pipe.set_no_delay(true)
	if not pipe:
		if not OS.is_process_running(child): close("联机组件未能启动，请重新解压或重试")
		return
	pipe.poll()
	var count:=mini(65536,pipe.get_available_bytes())
	if count>0:
		var read:=pipe.get_data(count)
		if read[0]!=OK:
			close("联机组件通信失败")
			return
		incoming.append_array(read[1])
	var start:=0
	for i in 512:
		var end:=incoming.find(10,start)
		if end<0: break
		var value=JSON.parse_string(incoming.slice(start,end).get_string_from_utf8())
		start=end+1
		if value is Dictionary: handle(value)
		if not pipe: return
	if start: incoming=incoming.slice(start)
	if incoming.size()>262144:
		close("联机组件响应过长")
	elif count==0 and pipe.get_status()!=StreamPeerTCP.STATUS_CONNECTED:
		close("联机组件已断开，请重新登录")

func handle(e:Dictionary)->void:
	var op:String=e.get("op","")
	var value:String=e.get("value","")
	if nonce!="":
		if op=="hello" and value==nonce:
			nonce=""
			listener.stop()
		else:
			pipe.disconnect_from_host()
			pipe=null
			incoming.clear()
		return
	match op:
		"auth":
			if not (value.begins_with("https://login.tailscale.com/a/") or value.begins_with("https://controlplane.tailscale.com/a/")): return
			auth_url=value
			deadline=Time.get_ticks_msec()+180000
			notice="请在浏览器完成授权，然后返回游戏"
			if OS.shell_open(auth_url)!=OK: notice="浏览器未打开，请点击重新打开"
		"approval":
			notice="等待 Tailscale 网络管理员批准这台设备"
		"ready":
			var key:String=e.get("profile","")
			if key.length()!=24 or not key.is_valid_hex_number(false) or leaving: return
			account=key
			nickname=value.strip_edges().left(12) if value.strip_edges() else "玩家 "+key.left(6)
			deadline=0
			auth_url=""
			notice=""
			signed_in.emit()
		"logout","failure": close(value)
		_: if account!="" and not leaving: event_received.emit(e)
