extends RefCounted
# Legacy rooms use WebRTC. Private invites carry the same frames over tsnet.
const TailLink=preload("res://net/tail_link.gd")
var bridge:TailLink
var session:=0
const Cloud=preload("res://net/peer_cloud.gd")
var cloud:Cloud
signal message(data:PackedByteArray)
signal connected
var ws:WebSocketPeer
var pc:WebRTCPeerConnection
var channel:WebRTCDataChannel
var ice:Array=[]
var queued:Array=[]
var seat:=0
var endpoint:=""
var code:=""
var token:=""
var status:=""
var live:=false
var pending:=false
var sent:=false
var remote:=false
var retry:=0
var deadline:=0
var next_ping:=0
var received:=0

func private_room(link:TailLink,invite:String="")->void:
	stop()
	if OS.has_feature("web") or link.account.is_empty(): return
	bridge=link
	bridge.serial+=1
	session=bridge.serial
	bridge.event_received.connect(tail_event)
	code=invite
	seat=int(invite!="")
	token=""
	pending=true
	deadline=Time.get_ticks_msec()+16000
	status="正在连接好友…" if seat else "正在创建好友房…"
	if not bridge.send({"op":"join" if seat else "host","id":session,"value":invite}):
		stop("联机组件不可用，请重新登录")

func tail_event(e:Dictionary)->void:
	if not pending or int(e.get("id",0))!=session: return
	match e.get("op",""):
		"hosted":
			code=e.value
			token=code
			deadline=0
			status="已开房，复制邀请码发给好友"
		"connected":
			live=true
			token=code
			status="Tailscale 已连接"
			deadline=0
			connected.emit()
		"data":
			if live:
				var d:=Marshalls.base64_to_raw(e.data)
				if d.size()==13: message.emit(d)
		"away":
			live=false
			status="连接中断，等待重连"
			deadline=Time.get_ticks_msec()+15000
		"error": stop(e.value)

func quick(join_code:String="",servers:Array=[])->void:
	var clean:=Cloud.normalize(join_code)
	if join_code!="" and clean=="":
		stop("请核对六位房间码")
		return
	open(Cloud.URL,clean,servers+Cloud.STUN)

func open(url:String,join_code:String="",servers:Array=[])->void:
	stop()
	if OS.has_feature("web"): return
	endpoint=url.strip_edges()
	seat=int(not join_code.is_empty())
	code=join_code.strip_edges().to_upper()
	ice=servers
	token=""
	pending=true
	if endpoint==Cloud.URL:
		cloud=Cloud.new()
		cloud.configure(self)
	status="正在联系房间服务…"
	deadline=Time.get_ticks_msec()+15000
	dial()

func dial()->void:
	ws=WebSocketPeer.new()
	sent=false
	retry=0
	if not (endpoint.begins_with("ws://") or endpoint.begins_with("wss://")) or ws.connect_to_url(cloud.address() if cloud else endpoint)!=OK:
		stop("无法连接，请检查 ws 或 wss 地址")

func drop_peer()->void:
	if channel: channel.close()
	channel=null
	if pc: pc.close()
	pc=null
	queued.clear()
	remote=false
	live=false

func stop(reason:String="")->void:
	if bridge:
		bridge.event_received.disconnect(tail_event)
		bridge.send({"op":"leave","id":session})
		bridge=null
	if cloud and live and channel:
		channel.put_packet(PackedByteArray([254]))
	if ws:
		if not cloud: tell({"op":"leave"})
		ws.poll()
		ws.close()
	ws=null
	cloud=null
	pending=false
	deadline=0
	retry=0
	status=reason
	drop_peer()

func tell(d:Dictionary)->void:
	if ws and ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if cloud: cloud.send(ws,d)
		else: ws.send_text(JSON.stringify(d))

func description(kind:String,sdp:String)->void:
	if not pc: return
	if pc.set_local_description(kind,sdp)!=OK: stop("协商失败")
	else: tell({"op":kind,"sdp":sdp})

func candidate(mid:String,index:int,value:String)->void:
	tell({"op":"ice","mid":mid,"index":index,"value":value})

func link()->void:
	drop_peer()
	pc=WebRTCPeerConnection.new()
	if pc.initialize({"iceServers":ice})!=OK:
		stop("WebRTC 不可用，请检查浏览器或同目录的 DLL")
		return
	pc.session_description_created.connect(description)
	pc.ice_candidate_created.connect(candidate)
	channel=pc.create_data_channel("arena09",{"negotiated":true,"id":1,"ordered":true})
	if not channel:
		stop("无法建立数据通道")
		return
	channel.write_mode=WebRTCDataChannel.WRITE_MODE_BINARY
	status="双方已到齐，正在建立直连…"
	if not deadline: deadline=Time.get_ticks_msec()+15000
	if seat==(1 if cloud else 0) and pc.create_offer()!=OK: stop("直连邀请失败")

func handle(d:Dictionary)->void:
	match d.get("op",""):
		"room":
			code=str(d.get("code",""))
			token=str(d.get("key",""))
			if not token or code.length()!=6: stop("房间协议错误")
			elif seat==1: status="已加入房间，正在连接房主…"
			elif seat==0 and (cloud or status.begins_with("正在联系")):
				status="等待好友输入房间码"
				deadline=0
		"connect": link()
		"offer","answer":
			if not pc or (d.op=="offer")!=(seat==(0 if cloud else 1)) or not d.get("sdp") is String: return
			if pc.set_remote_description(d.op,d.sdp)!=OK:
				stop("协商失败，请重新创建房间")
				return
			remote=true
			for item in queued: add_ice(item)
			queued.clear()
		"ice":
			if remote: add_ice(d)
			elif queued.size()<96: queued.append(d)
		"away":
			drop_peer()
			status="等待好友重新连接"
			if not deadline: deadline=Time.get_ticks_msec()+15000
		"missing": stop("房间不存在或已过期")
		"full": stop("房间已满")
		"version": stop("版本不一致，请使用相同的客户端")
		"closed": stop("好友已离开，房间已关闭")

func add_ice(d:Dictionary)->void:
	if pc and d.get("mid") is String and d.get("value") is String and d.get("index") is float:
		pc.add_ice_candidate(d.mid,int(d.index),d.value)

func send(data:PackedByteArray)->void:
	if not live: return
	if bridge:
		if not bridge.send({"op":"data","id":session,"data":Marshalls.raw_to_base64(data)}):
			stop("联机组件连接中断")
		return
	if not channel or channel.get_ready_state()!=WebRTCDataChannel.STATE_OPEN or channel.put_packet(data)!=OK: reconnect()

func reconnect()->void:
	if retry or not pending: return
	drop_peer()
	if ws: ws.close()
	ws=null
	var now:=Time.get_ticks_msec()
	if not deadline: deadline=now+15000
	retry=now+850
	status="连接中断，正在重连"

func poll_signal(now:int)->void:
	ws.poll()
	if ws.get_ready_state()==WebSocketPeer.STATE_CLOSED:
		if cloud and live:
			# Once connected, signalling downtime must not stop an active fight.
			ws=null
		elif token: reconnect()
		else: stop("公共配对连接失败，请重试或改用局域网" if cloud else "房间服务未连接，请检查地址与服务状态")
		return
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: return
	if cloud: cloud.maintain(ws,now)
	elif not sent:
		sent=true
		tell({"op":"resume" if token else ("create" if not seat else "join"),"version":ProjectSettings.get_setting("application/config/version"),"code":code,"key":token})
	for i in 96:
		if not ws or ws.get_available_packet_count()==0: break
		var raw:=ws.get_packet()
		if raw.size()>65536: continue
		var packet=JSON.parse_string(raw.get_string_from_utf8())
		if packet is Dictionary:
			if cloud: cloud.receive(self,packet)
			else: handle(packet)

func poll()->void:
	if not pending: return
	var now:=Time.get_ticks_msec()
	if deadline and now>=deadline:
		if bridge: stop("连接超时，请确认好友在线且已共享设备")
		else: stop(cloud.timeout(self) if cloud else "连接超时。请检查房间服务、网络及中继配置")
		return
	if bridge: return
	if retry and now>=retry: dial()
	if ws: poll_signal(now)
	if not pending: return
	if not pc: return
	pc.poll()
	if not channel: return
	if channel.get_ready_state()==WebRTCDataChannel.STATE_OPEN:
		if not live:
			live=true
			if cloud: cloud.paired=true
			status="已直连"
			received=now
			next_ping=now
			deadline=0
			connected.emit()
		for i in 240:
			if not channel or not channel.get_available_packet_count(): break
			var raw:=channel.get_packet()
			if raw.size()>8192:
				stop("数据包过大")
				return
			received=now
			if cloud and raw.size()==1 and raw[0]==254:
				stop("好友已离开，房间已关闭")
				return
			if raw.size()>1: message.emit(raw)
		if now>=next_ping:
			next_ping=now+1000
			send(PackedByteArray([0]))
		if now-received>4000: reconnect()
	elif live or pc.get_connection_state()==WebRTCPeerConnection.STATE_FAILED: reconnect()
