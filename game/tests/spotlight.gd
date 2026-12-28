extends "res://tests/showcase.gd"

const DB=preload("res://tests/spotlight_plan.gd")
const Sim=Match.Sim
const OPEN=120
const LENGTHS=[[264,290,274,288,275,276,288,266,293,263,301,282],[280,271,306,290,292,289,294,280,283,228,274,273],[298,260,283,295,278,263,296,284,286,282,268,267],[272,280,277,279,298,272,288,280,284,294,270,266],[218,253,264,277,259,285,262,273,279,277,265,448]]
const ORDER=[[0,1,3,2,6,7,4,8,9,10,5,11],[0,2,4,3,5,8,7,9,1,6,10,11],[0,1,4,7,2,3,8,6,5,9,10,11],[0,1,5,2,4,7,8,6,10,3,9,11],[0,1,3,2,7,4,6,10,8,5,9,11]]
var part:=0
var start:=OPEN
const COUNT=12
const RUN=OPEN+3360
const END=3600
const KEYS={"J":B.J,"U":B.U,"I":B.I,"X":B.DOWN|B.I,"A":B.O|B.U,"JU":B.U|B.J,"SJ":B.DOWN|B.J,"SU":B.DOWN|B.U,
	"Q":B.LAUNCH,"E":B.ANTI_AIR,"R":B.HEAVY,"Z":B.SPEC,"K":B.L,"W":B.K,"V":B.O|B.L}
const SPECIAL=["易位","装弹","战吼","整理教案","风王疾步"]
var cast=Sim.Registry.build()
var hero:=0
var chapter:=0
var local:=0
var seq:Array
var words:Array
var sim
var audit:=false
var used:Dictionary
var effect:Dictionary
var tape:String
var chain:int
var finish:int
var last:int
var log_moves:Array
var rival_hits:int
var cards

func _initialize():
	var args=OS.get_cmdline_user_args()
	audit=args.has("audit")
	if audit:
		check_all()
		quit()
		return
	hero=int(args[0])
	super._initialize()
	app.data.levels=[8,2,2]
	app.data.music_level=7
	app.data.voice_level=9
	app.speech.line_started.connect(func(seat,cue,clip): print("voice ",frame," ",seat," ",cue," ",clip))
	install_cards()

const NOTES=[
	{0:"雷印命中后易位，追击触发 6 秒攻击力 ×1.15",3:"挑空后跳跃取消，空中第三击砸落",5:"穿到背后，再用雷光斩追击",6:"防反后前 + U，反刃接雷印",7:"空雷也能留下雷印",8:"受击中 K + L，消耗一格脱连",11:"追斩强化后，三格能量引爆雷光"},
	{0:"防反窗口 12 帧，成功时补回一发子弹",2:"穿甲令消耗弹药，空格重新装填",4:"先埋火，再用铳鸣追击",5:"退射拉开距离，换弹后再进攻",8:"一格能量突进，无需弹药",9:"首击命中，枪剑交错六连击",11:"枪剑防反起手，双刃收尾"},
	{0:"战吼 6 秒，拳尺伤害 +12%  ·  跑速 +10%",1:"拳接尺，该击伤害 ×1.15",4:"战吼延长火浪，火焰沿平台蔓延",5:"冲撞命中后接铁拳制裁",8:"J + U 打破防御，命中后接 R",9:"脱连后用冲拳重新贴身",11:"首管命中，群管交错穿袭后齐射"},
	{0:"整理教案，下一次粉笔投掷射程增加",1:"中毒最多 3 层，持续扣血  ·  攻击力 −10%",4:"一格能量封印 2.5 秒，受击姿势锁定",8:"对方可耗一格脱连，解除后免疫封印 5 秒",9:"先下毒再封印，贴身连续追击",11:"酸浪命中后七段冲击，附加三层中毒"},
	{0:"满能起手  ·  每次只耗一格，倍率 2.00 / 1.65 / 1.30",1:"风王结界隐藏剑身，空格疾步切入",5:"解放 25 秒  ·  攻击力 +35%  ·  防御力 +15%",9:"解放期间，主动命中回能提高 50%",11:"再次攒满三格，六道剑气不可格挡，续时 6 秒"}
]
func install_cards():
	var layer:=CanvasLayer.new()
	layer.layer=20
	cards=preload("res://tests/spotlight_titles.gd").new()
	cards.init(hero)
	layer.add_child(cards)
	root.add_child.call_deferred(layer)

func inputs(mask:int)->String:
	if mask==0: return ""
	if mask&B.SHORTCUTS: return "Q" if mask&B.LAUNCH else ("E" if mask&B.ANTI_AIR else "R")
	if mask&B.L and mask&B.O: return "K+L"
	if mask&B.K: return "W"
	if mask&B.L: return "K"
	if mask&B.SPEC: return "空格"
	if mask&B.J and mask&B.U: return "J+U"
	var dir:="S+" if mask&B.DOWN else (("←" if mask&B.LEFT else "→") if mask&(B.LEFT|B.RIGHT) else "")
	if mask&B.O: dir="L"+dir
	if mask&B.J: return dir+"J"
	if mask&B.U: return dir+"U"
	if mask&B.I: return dir+"I"
	return "L" if mask&B.O else ""


func begin_scene():
	seq=DB.ALL[hero][chapter]
	var enemy:int=seq[5]
	if hero==enemy: enemy=0
	if audit: sim=Sim.new(cast,hero,enemy)
	else:
		app.mode=Match.LOCAL
		app.picks=[hero,enemy]
		app.new_match()
		app.duel.intro=0
		sim=app.duel.sim
		if hero!=1: app.speech.banks[1]=null
		cards.input.clear()
		cards.id=part
		cards.chapter=seq[0]
		cards.tip=NOTES[hero].get(chapter,"")
		cards.is_saber=hero==4 and chapter in [5,9,11]
	words=[Array(seq[2].split(" ",false)),Array(seq[3].split(" ",false))]
	var dir:int=-1 if chapter in [2,6,9] else 1
	for n in 2:
		var a=sim.fighters[n]
		a.x=960-dir*seq[1]/2
		a.y=Sim.FLOOR-seq[4]*Sim.Stage.STEP
		a.dir=dir
		a.enemy_side=dir
		a.power=300 if n==0 else 100
		if not audit: app.poses[n].facing=dir
		dir=-dir
	if chapter==COUNT-1:
		sim.fighters[0].hp=320
		sim.fighters[1].hp=[590,505,300,270,719][hero]
	if not audit:
		for i in 40: app.rig.follow(sim.fighters[0],sim.fighters[1],false)
	tape=""
	chain=0
	finish=-1
	last=-1
	rival_hits=0
	log_moves=[]

func choose(n:int)->int:
	var q:Array=words[n]
	if q.is_empty() or sim.freeze or not sim.dance.is_empty() or sim.result>=0: return 0
	var a=sim.fighters[n]
	var d=sim.fighters[1-n]
	var face:int=B.RIGHT if d.x>a.x else B.LEFT
	var away:int=B.LEFT if face==B.RIGHT else B.RIGHT
	var gap:=absi(d.x-a.x)
	var token:String=str(q[0])
	if token.is_valid_int() and not token.begins_with("+") and not token.begins_with("-"):
		if int(token)>1: q[0]=int(token)-1
		else: q.pop_front()
		return 0
	if token=="V":
		if a.stun and a.combo>=2:
			q.pop_front()
			return B.L|B.O
		if a.stun and a.seal and a.seal<122:
			q.pop_front()
			return B.L|B.O
		return 0
	if a.stun or a.lock or a.down: return 0
	if token.begins_with("+") or token.begins_with("-"):
		if a.act>=0 or a.dash: return 0
		if token.begins_with("+") and gap>int(token): return face
		if token.begins_with("-") and gap<absi(int(token)): return away
		q.pop_front()
		return choose(n)
	if token.begins_with("G"):
		var amount:=int(token.substr(1))
		if amount>1: q[0]="G"+str(amount-1)
		else: q.pop_front()
		return B.O
	if token=="P":
		if d.act<0 or a.act>=0: return 0
		var left:int=cast[d.id].moves[d.act].start-d.age
		if left>(10 if a.id==1 else 2): return 0
		q.pop_front()
		return B.O
	
	if token=="C" and not a.window: return B.O
	var k:int=KEYS.get(token,0)
	match token:
		"C","FU": k=face|B.U
		"FJ": k=face|B.J
		"BJ": k=B.O|away|B.J
		"BU": k=B.O|away|B.U
		"K": k|=face
	if a.held&k&~B.DIR: return 0
	if a.act>=0:
		var cmd:=k
		if k&B.SHORTCUTS: cmd=B.UP|(B.I if k&B.HEAVY else (B.U if k&B.ANTI_AIR else B.J))
		if not sim.cancel_ok(a,cmd): return 0
	if a.dash>0 and a.dash>3: return 0
	if token=="W" and not a.ground and not a.air: return 0
	if token=="Z" and hero==0 and not a.mark: return 0
	if token in ["BJ","BU"] and not a.ground: return 0
	if token in ["X","I"] and a.power<(300 if token=="X" else 100): return 0
	if a.act<0 and not a.ground and a.follow>1 and token in ["J","SJ","U"]: return 0
	if a.act<0 and (token in ["J","U","A","Q","E","SJ","SU","I","X","BJ","BU","W"] and a.dir!=signi(d.x-a.x)): return face
	q.pop_front()
	return k

func advance():
	var one:=choose(0) if local>=8 else 0
	var two:=choose(1) if local>=8 else 0
	if audit: sim.step(one,two)
	else:
		var key:=inputs(one)
		if key!="" and (one&~sim.fighters[0].held)!=0: cards.input.append(key)
		app.advance_match(one,two)
	if finish>=0: return
	for e in sim.events:
		var a=sim.fighters[0]
		if e.type=="move" and e.who==0:
			tape+=" %d.%d"%[local,e.n]
			log_moves.append([local,e.tag])
		if e.type=="hit":
			if e.who==1:
				var id:int=cast[hero].names.find(e.tag)
				if e.tag=="圣剑连斩": id=21
				used[id]=true
				chain=maxi(chain,sim.fighters[1].combo)
				last=local
				tape+="✓"
			else:
				rival_hits+=1
				tape+="!"
		if e.type=="transform": used[21]=true
		if e.type=="escape" and e.who==1: tape+=":escape2"
		if e.type in ["link","detonate","boost","warp","seal","wind","load","roar","transform","prepare","parry","escape","break","finish","toxin","block","ignite"] and e.who==int(e.type in ["break","seal","toxin","detonate"]):
			effect[e.type]=effect.get(e.type,0)+1
			if e.type!="toxin": tape+=":"+e.type
			if e.type in ["warp","load","roar","prepare","wind","parry","escape"]: log_moves.append([local,e.tag])
	if sim.result>=0: finish=local

func check_all():
	for h in 5:
		hero=h
		used={}
		effect={}
		for i in COUNT:
			chapter=i
			begin_scene()
			for t in LENGTHS[h][i]:
				local=t
				advance()
			print(h,"/",i," ",chain,"x ",tape," | ",last," ",finish," hp",sim.fighters[1].hp," pow",sim.fighters[0].power," rest ",words[0].slice(0,2))
		var missing:=[]
		for i in 24:
			if not used.has(i): missing.append(i)
		print("TOTAL ",hero," missing ",missing," ",effect)
func _process(_dt:float)->bool:
	if audit: return true
	if done or not app.is_inside_tree(): return false
	if frame==END:
		print("TOTAL ",hero," ",used.size()," ",effect)
		quit()
		done=true
		return true
	cards.ticks=frame
	cards.progress=frame/3600.0
	if frame==0:
		app.sfx(app.SLASH,-7,0.83)
	if frame==22: app.sfx(app.PARRY,-9,0.72)
	if frame==RUN: app.sfx(app.SLASH,-8,0.76)
	if frame>=OPEN and frame<RUN:
		chapter=ORDER[hero][part]
		local=frame-start
		if local==0: begin_scene()
		cards.age=local
		advance()
		if local==LENGTHS[hero][chapter]-1:
			print(hero,"/",chapter," ",chain,"x ",tape," | ",last," ",finish)
			part+=1
			start=frame+1
	cards.queue_redraw()
	if OS.get_cmdline_user_args().has("probe") and frame in [68,138,185,243]: snap("profile%d-%d"%[hero,frame])
	frame+=1
	return false
