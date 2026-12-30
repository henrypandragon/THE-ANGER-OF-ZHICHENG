extends RefCounted

# PeerServer only carries WebRTC offers, answers and candidates. No match data.
const URL="wss://0.peerjs.com/peerjs"
const PREFIX="taozh-room-"
const GUEST="taozh-guest-"
const ALPHABET="ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const STUN=[{"urls":["stun:stun.l.google.com:19302","stun:stun.cloudflare.com:3478"]}]
var version:String=ProjectSettings.get_setting("application/config/version")
var identity:=""
var peer:=""
var session:=""
var ticket:=""
var heartbeat:=0
var collisions:=0
var early:Array=[]
var sent_sdp:=false
var paired:=false

static func normalize(value:String)->String:
	var text:=value.strip_edges()
	var split:=text.find("#room=")
	if split>=0: text=text.substr(split+6).get_slice("&",0)
	text=text.strip_edges().to_upper().replace(" ","").replace("-","")
	if text.length()!=6: return ""
	for c in text:
		if c not in ALPHABET: return ""
	return text

static func nonce()->String:
	return Crypto.new().generate_random_bytes(16).hex_encode()

func configure(room)->void:
	ticket=nonce()
	if room.seat:
		identity=GUEST+nonce()
		peer=PREFIX+room.code
	else:
		var code:=""
		for b in Crypto.new().generate_random_bytes(6): code+=ALPHABET[b%32]
		identity=PREFIX+code

func address()->String:
	heartbeat=0
	early.clear()
	sent_sdp=false
	return URL+"?key=peerjs&id="+identity+"&token="+ticket+"&version=1.5.5"

func maintain(ws,now:int)->void:
	if heartbeat and now>=heartbeat:
		heartbeat=now+5000
		ws.send_text('{"type":"HEARTBEAT"}')

func send(ws,d:Dictionary)->void:
	if not peer or not session: return
	var payload:={"connectionId":session,"type":"data"}
	match d.op:
		"offer","answer":
			payload.sdp={"type":d.op,"sdp":d.sdp}
			payload.metadata={"game":"zhicheng","version":version}
			if d.op=="offer":
				payload.label="arena09"
				payload.serialization="binary"
				payload.reliable=true
		"ice":
			if not sent_sdp:
				if early.size()<96: early.append(d)
				return
			payload.candidate={"sdpMid":d.mid,"sdpMLineIndex":d.index,"candidate":d.value}
		_: return
	var kind:String="CANDIDATE" if d.op=="ice" else d.op.to_upper()
	ws.send_text(JSON.stringify({"type":kind,"dst":peer,"payload":payload}))
	if kind!="CANDIDATE":
		sent_sdp=true
		for item in early: send(ws,item)
		early.clear()

func receive(room,d:Dictionary)->void:
	var kind=d.get("type")
	if kind=="OPEN":
		if heartbeat: return
		heartbeat=Time.get_ticks_msec()+5000
		if room.seat:
			session="dc_"+nonce()
			room.link()
			if room.pending: room.status="正在查找好友房间…"
		elif not room.token:
			room.handle({"op":"room","code":identity.trim_prefix(PREFIX),"key":ticket})
		elif not peer:
			room.deadline=0
			room.status="等待好友输入房间码"
		return
	if kind=="ID-TAKEN":
		if room.token: room.reconnect()
		elif collisions<3:
			collisions+=1
			room.ws.close()
			configure(room)
			room.dial()
		else: room.stop("房间码分配失败，请重试")
		return
	if kind=="ERROR":
		room.stop("公共配对服务暂时不可用，请重试或改用局域网")
		return
	var sender=d.get("src")
	if not sender is String or not heartbeat: return
	if kind=="EXPIRE" and room.seat and not room.live and sender==peer:
		if room.token: room.reconnect()
		else: room.stop("未找到房间，请核对房间码和房主状态")
		return
	var p=d.get("payload")
	if not p is Dictionary or (peer and sender!=peer): return
	var cid=p.get("connectionId")
	if not cid is String or not cid.begins_with("dc_") or cid.length()!=35: return
	if kind=="OFFER" and room.seat==0:
		if not sender.begins_with(GUEST) or sender.length()!=GUEST.length()+32 or session==cid: return
		if not valid_sdp(p,"offer"): return
		if p.metadata.get("version")!=version:
			room.status="好友版本不一致，请双方更新后重试"
			return
		peer=sender
		session=cid
		early.clear()
		sent_sdp=false
		room.link()
		if room.pending: room.handle({"op":"offer","sdp":p.sdp.sdp})
	elif peer and cid==session:
		if kind=="ANSWER" and room.seat==1 and not room.remote and valid_sdp(p,"answer"):
			if p.metadata.get("version")!=version:
				room.stop("版本不一致，请双方更新后重试")
				return
			room.handle({"op":"room","code":room.code,"key":ticket})
			room.status="已找到房主，正在建立直连…"
			room.handle({"op":"answer","sdp":p.sdp.sdp})
		elif kind=="CANDIDATE" and p.get("candidate") is Dictionary:
			var c:Dictionary=p.candidate
			room.handle({"op":"ice","mid":c.get("sdpMid"),"index":c.get("sdpMLineIndex"),"value":c.get("candidate")})

func valid_sdp(p:Dictionary,kind:String)->bool:
	var desc=p.get("sdp")
	var meta=p.get("metadata")
	return p.get("type")=="data" and meta is Dictionary and meta.get("game")=="zhicheng" and desc is Dictionary and desc.get("type")==kind and desc.get("sdp") is String and desc.sdp.length()<=32768 and desc.sdp.begins_with("v=0")

func timeout(room)->String:
	if paired: return "重连超时，请重新创建房间"
	if not heartbeat: return "公共配对服务未响应，请重试或改用局域网"
	if room.seat and not room.token: return "房间不存在、已满或版本不一致，请核对后重试"
	return "网络未能直连，请更换网络或使用配置了中继的自建服务"