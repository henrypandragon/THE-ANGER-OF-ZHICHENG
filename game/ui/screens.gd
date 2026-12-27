extends "res://ui/arena.gd"

enum Screen { HOME, PICK, DUEL, PAUSE, MOVES, RECORDS, OPTIONS, RESULT, KEYS, THEATER }
const HOME_NAMES=["单人对战","训练模式","双人对战","角色招式","战斗记录","游戏设置","退出游戏"]
const HOME_EN=["ARCADE","TRAINING","VERSUS","COMMANDS","RECORDS","OPTIONS","EXIT"]
const ANIM_NAMES=["待机","预备","架刀","攻击","后坐","收势","奔跑","跨步","腾空","受击","挑斩","下扫","蓄力","正斩","回斩","突刺","空劈","终结"]
const LEVELS=["静音","极低","低","中低","适中","中","中高","较高","高","强","最大"]
var screen:=Screen.HOME
var cursor:=0
var mode:=Match.SOLO
var picks:=[0,1]
var difficulty:=1
var previous:=Screen.HOME
var dossier:=0
var guide_page:=0
var keyseat:=0
var capture:=-1
var stamp:=0
var latest:={}
var best_update:=false
var since:=0.0
var gallery_frame:=0
var gallery_auto:=false
var test_mode:=false

func _draw()->void:
	hit_areas.clear()
	if screen in [Screen.DUEL,Screen.PAUSE]:
		draw_arena()
		if screen==Screen.PAUSE:
			draw_pause()
	else:
		draw_texture_rect(BACK,CANVAS,false)
		embers(ambient)
		leaves(ambient)
		match screen:
			Screen.HOME: home_screen()
			Screen.PICK: pick_screen()
			Screen.MOVES: command_screen()
			Screen.RECORDS: record_screen()
			Screen.RESULT: result_screen()
			Screen.OPTIONS: settings_screen()
			Screen.KEYS: bindings_screen()
			Screen.THEATER: theatre_screen()
	if data.save_error:
		label("本地存档写入失败",960,1060,19,Color("ff7959"),true)

func home_screen()->void:
	box(Rect2(88,89,9,119),RED)
	label("F I G H T    /    0 7",121,115,22,GOLD,false,true)
	label("对战大厅",115,205,78)
	line(91,250,559,250,Color("947757"))
	diamond(563,250,6,GOLD)
	for i in HOME_NAMES.size():
		var y:=335+i*86
		var active:=cursor==i
		hot("row%d"%i,Rect2(72,y-54,562,79))
		if active:
			stroke(78,y-47,528,72,Color("b92512"))
			diamond(107,y-13,10,IVORY)
			diamond(107,y-13,5,RED)
		else: diamond(107,y-13,4,Color("b08962"))
		var diff:=15 if active else 0
		label(HOME_NAMES[i],139+diff,y,37 if active else 33,IVORY if active else Color("d6ccbc"))
		label(HOME_EN[i],367+diff,y-4,18,IVORY if active else Color("ad9d8c"),false,true)
	box(Rect2(98,957,6,25),RED)
	label("↑ ↓   选择      Enter   确认      F11   全屏",123,979,23,DIM)
	label("玩法测试    /    0.5.1           L   许可信息",98,1028,20,Color("c5b192"))
	box(Rect2(1762,744,65,250),Color("090f16ed"))
	draw_rect(Rect2(1768,750,53,238),Color("b48e59"),false,1.5)
	for i in 4: label("第七码头"[i],1794,803+i*51,29,IVORY,true)

func pick_screen()->void:
	header(["单人对战","训练模式","双人对战"][mode],"S E L E C T    /    0 7")
	for i in 2:
		var pack=roster[picks[i]]
		var x:=493+934*i
		var color:Color=pack.accent
		var active:=cursor==i
		var facing:=1-2*i
		plate(Rect2(x-389,220,778,563),Color("070d18c9"),40)
		line(x-350,220,x+389,220,color if active else Color("897463"),4)
		shadow(Vector2(x,634),184)
		draw_arc(Vector2(x,443),184,0.16,5.93,72,Color(color,0.37),2.5,true)
		draw_arc(Vector2(x,443),177,-0.86,4.25,72,Color(color,0.2),6,true)
		Actors.draw_actor(self,pack,0,Vector2(x,632),0.808,facing)
		var tag:="P1" if not i else ("P2" if mode==Match.LOCAL else ("训练假人" if mode==Match.LAB else "CPU"))
		label(tag,x-276,287,27,GOLD,true)
		if active:
			stroke(x-176,646,350,62,Color("a32a19"))
		label(pack.title,x,695,44,color if not active else IVORY,true)
		label(translate_keys(pack.hint,i if mode==Match.LOCAL else 0),x,753,24,DIM,true)
		for way in [-1,1]:
			var px:int=x+283*way
			button("p%d%s"%[i,"-" if way<0 else "+"],"〈" if way<0 else "〉",Rect2(px-44,405,88,78),active,33)
	plate(Rect2(852,412,216,109),Color("130d13ed"))
	label("VS",960,489,58,GOLD,true,true)
	if mode!=Match.LOCAL:
		label("电脑难度",176,866,28,IVORY)
		for i in 3:
			button("tier%d"%i,Match.TIERS[i],Rect2(346+i*225,812,197,77),i==difficulty,31)
		if cursor==2: diamond(345+225*difficulty+96,902,6,GOLD)
		var info=["观察较慢，短连段为主","主动防守，利用平台追击","预判重复动作，保留脱连能量"][difficulty]
		label(info if mode==Match.SOLO else "仅影响训练中的电脑假人",355,936,25,IVORY)
	else:
		label("P1    左侧键盘       P2    方向键 + 小键盘，或接入手柄",161,864,27,IVORY)
		label("可在游戏设置中分别改键",161,918,25,GOLD)
	button("start","开始对战" if mode!=Match.LAB else "开始训练",Rect2(1334,812,435,104),cursor==3,40)
	label("↑ ↓  选择项目     ← →  切换     Enter  确认     Tab  查看招式",960,1011,25,DIM,true)

func translate_keys(text:String,seat:int=0)->String:
	var names=data.names(seat)
	if seat==0:
		text=text.replace("上 J","{launch}").replace("上 U","{anti}").replace("上 I","{two}")
	var source=["J","K","L","U","I","O","空格"]
	for i in 7:
		text=text.replace(source[i],"{%s}"%i)
	for i in 7:
		text=text.replace("{%s}"%i,names[i+4])
	if seat==0:
		text=text.replace("{launch}",names[2]).replace("{anti}",names[11]).replace("{two}",names[12])
	return text

func command_screen()->void:
	var pack=roster[dossier]
	header("角色招式","C O M M A N D S   /   %02d"%(dossier+1))
	button("switch","←   "+pack.title+"   →",Rect2(538,75,418,75),true,29)
	button("guide","招式表" if guide_page else "基础操作",Rect2(1001,76,235,72),false,26)
	button("art","动作分解",Rect2(1270,76,237,72),false,26)
	box(Rect2(76,207,1765,761),Color("080e19eb"))
	if guide_page==1:
		label("键盘分配",129,284,34,GOLD)
		label("P1",559,284,29,IVORY,true)
		label("P2",798,284,29,IVORY,true)
		var k1=data.names(0)
		var k2=data.names(1)
		k2.append_array([k2[2]+" + "+k2[7],k2[2]+" + "+k2[8]])
		k2[2]+=" + "+k2[4]
		for i in B.NAMES.size():
			var y:=344+46*i
			label(B.NAMES[i],138,y,26,IVORY)
			label(k1[i],559,y,25,GOLD,true)
			label(k2[i],798,y,25,GOLD,true)
		label("实战要点",1012,284,34,GOLD)
		var help=["按方向转身，O + 后 + J 或 U 可后撤出招。","K 跳跃，空中再按一次二段跳。下 + K 穿台。","命中后按 L 冲刺取消，挑空后按 K 追击。","按 O 的前 %d 帧可触发%s，接前 + U。"%[pack.get("parry_frames",Sim.PARRY_FRAMES),pack.get("parry_name","防反")],"J + U 破防。受击按 O + L 耗一格脱连。","倒地按 K 受身，结合方向键改变位置。","I、上 I、下 I 分别消耗一、二、三格。",pack.hint]
		for i in help.size(): label(translate_keys(help[i]),1014,345+57*i,25,IVORY)
		label("手柄   十字键 / 左摇杆移动   X 攻击   A 跳跃   B 冲刺",1014,844,23,GOLD)
		label("Y 技能    RB 必杀    LB 防御    按右摇杆用专属",1014,893,23,GOLD)
	else:
		for col in 2:
			var x:=110+529*col
			label("指令",x,268,24,GOLD)
			label("招式",x+190,268,24,GOLD)
			label("伤害",x+402,268,24,GOLD)
			for row in 12:
				var m=pack.moves[12*col+row]
				var y:=323+row*53
				if row%2==0: box(Rect2(x-8,y-36,497,47),Color("202837c5"))
				var cmd=translate_keys(m.cmd)
				label(cmd,x,y,24 if cmd.length()<=8 else 18,IVORY)
				label(m.name,x+190,y,26,IVORY)
				label(str(m.damage),x+407,y,23,pack.accent)
		label("连段练习",1244,271,32,GOLD)
		for i in pack.routes.size():
			label("%02d"%(i+1),1246,338+75*i,23,GOLD)
			var route=translate_keys(pack.routes[i])
			label(route,1304,338+75*i,24 if route.length()<26 else 18,IVORY)
		label(translate_keys(pack.hint),1246,833,24,pack.accent)
		label("伤害为基础值，连续命中会衰减。",1246,896,23,DIM)
	label("← →   换人        Enter   切页        F8   动作分解        Esc   返回",960,1026,24,IVORY,true)

var gallery_group:="base"
var gallery_dir:=1
func gallery_ids()->Array:
	var pack=roster[dossier]
	if gallery_group=="base": return [0,1,2,3,5]+range(8,18) if pack.has("weapon_layer") else range(18)
	if gallery_group=="fire" and pack.has("weapon_layer"): return pack.sequences.fire.slice(0,3)
	return pack.sequences.get(gallery_group,range(18))

func gallery_list()->Array:
	var groups:Array=["base"]
	groups.append_array(roster[dossier].sequences.keys())
	return groups

func choose_group(key:String)->void:
	gallery_group=key
	gallery_frame=0
	gallery_auto=false

func swap_actor()->void:
	dossier=(dossier+1)%roster.size()
	if not gallery_list().has(gallery_group): choose_group("base")
	gallery_frame=mini(gallery_frame,gallery_ids().size()-1)

func theatre_screen()->void:
	var pack=roster[dossier]
	var cells:=gallery_ids()
	var groups:=gallery_list()
	var pos:int=cells[gallery_frame]
	var title:String=pack.get("base_labels",ANIM_NAMES)[pos] if pos<18 else Motion.LABELS.get(gallery_group,gallery_group)
	header(pack.title+"   /   动作分解","M O T I O N     /     %d    F R A M E S"%(18+pack.cels.size()-(4 if pack.has("weapon_layer") else 0)))
	box(Rect2(72,205,1776,755),Color("080f18ef"))
	shadow(Vector2(514,748),238)
	Actors.draw_actor(self,pack,pos,Vector2(514,746),0.695 if pack.has("weapon_layer") else 0.765,gallery_dir)
	label(title+"   ·   %02d / %02d"%[gallery_frame+1,cells.size()],510,859,36,pack.accent,true)
	for j in groups.size():
		var key:String=groups[j]
		var name:String="基本姿势" if key=="base" else Motion.LABELS.get(key,key)
		if pack.trait=="mark" and key=="cross": name="雷光拔剑"
		var x:=935+((j%5)*172)
		button("clip"+key,name,Rect2(x,230+(j/5)*62,157,50),key==gallery_group,21)
	for i in cells.size():
		var r:=Rect2(933+i%6*143,428+(i/6)*137,137,129)
		box(r,Color("403541") if gallery_frame==i else Color("182231"))
		if i==gallery_frame: draw_rect(r,pack.accent,false,2)
		hot("cel%d"%i,r)
		label("%02d"%(i+1),r.position.x+7,r.position.y+21,15,DIM,false,true)
		Actors.draw_actor(self,pack,cells[i],Vector2(r.get_center().x,r.end.y-15),0.099 if pack.has("weapon_layer") else 0.123,gallery_dir)
	button("switch","切换人物",Rect2(940,864,241,62),false,23)
	button("auto","暂停" if gallery_auto else "自动展示",Rect2(1202,864,251,62),gallery_auto,23)
	button("mirror","转向",Rect2(1476,864,231,62),false,23)
	label("↑ ↓  动作组      ← →  逐帧      Tab  换人      R  转向      空格  播放      Esc  返回",960,1020,24,IVORY,true)

func record_screen()->void:
	header("战斗记录","L O C A L    /    R E C O R D S")
	box(Rect2(82,238,1754,646),Color("080e19ed"))
	label("单人最高分",185,329,35,GOLD)
	for i in 3:
		label(Match.TIERS[i],760+i*387,329,32,GOLD,true)
	for j in roster.size():
		var y:=425+j*132
		line(156,y-62,1769,y-62,Color("776342"))
		Actors.draw_actor(self,roster[j],0,Vector2(219,y+66),0.255)
		label(roster[j].title,332,y+20,33,IVORY)
		for i in 3:
			var best=data.best(roster[j].id,i)
			label(str(best) if best else "—",760+i*387,y+20,39,IVORY,true)
	if latest.size():
		button("replay","回看上一场",Rect2(756,781,408,78),true)
	else: label("完成一场对战后，可在本次运行中回看录像。",960,795,27,DIM,true)
	label("按角色和难度保存最高分，训练和双人对战不计入纪录。",960,995,25,IVORY,true)

func result_screen()->void:
	var win:bool=latest.wins[0]==2
	var s=latest.stats[0]
	var score=Sim.breakdown(s)
	var local:bool=latest.mode==Match.LOCAL
	var title:=("P1 获胜" if win else "P2 获胜") if local else ("战斗胜利" if win else "战斗失利")
	header(title,"R E S U L T    /    %d  -  %d"%latest.wins)
	var victor=roster[latest.ids[0 if win else 1]]
	plate(Rect2(81,227,635,613),Color("090e18da"),47)
	Actors.draw_actor(self,victor,0,Vector2(384,727),0.94)
	label(victor.title,385,801,47,victor.accent,true)
	box(Rect2(779,226,1057,614),Color("080e19eb"))
	if local:
		label("本地双人",865,308,30,GOLD)
		label("P1",1358,308,32,IVORY,true)
		label("P2",1625,308,32,IVORY,true)
		for k in 2:
			var v=latest.stats[k]
			var stats=[["胜局",latest.wins[k]],["总伤害",v.damage],["最高连击",v.best],["最高连段伤害",v.peak],["完美防反",v.parry],["命中次数",v.hits]]
			for i in stats.size():
				if k==0: label(stats[i][0],865,399+i*71,26,GOLD)
				label(str(stats[i][1]),1358+k*267,399+i*71,32,IVORY,true)
	else:
		label("综合评级",860,311,31,GOLD)
		label(score[3],1000,469,126,GOLD,true,true)
		label("伤害分            %d"%score[0],1280,318,30,IVORY)
		label("操作分            %d"%score[1],1280,390,30,IVORY)
		label("总分                 %d"%score[2],1280,466,33,GOLD)
		line(843,524,1773,524,Color("ad8953"))
		var info=[["总伤害",s.damage],["承受伤害",s.taken],["最高连击",s.best],["最大连段伤害",s.peak],["完美防反",s.parry],["命中率","%d%%"%(100*s.hits/maxi(1,s.casts))]]
		for i in info.size():
			var x:=856+i%2*492
			var y:=594+i/2*73
			label(info[i][0],x,y,26,DIM)
			label(str(info[i][1]),x+296,y,29,IVORY)
		if best_update: label("新的个人纪录",1300,808,24,GOLD,true)
	for i in 4:
		button("row%d"%i,["再战一场","重新选人","观看回放","返回大厅"][i],Rect2(111+i*432,915,399,92),cursor==i)

func draw_pause()->void:
	hit_areas.clear()
	box(CANVAS,Color("050c17bb"))
	box(Rect2(624,172,672,733),Color("0b111af5"))
	line(624,174,1296,174,GOLD,4)
	label("对战暂停" if mode!=Match.REPLAY else "回放暂停",960,272,51,IVORY,true)
	var choices:=["继续","角色招式","重新开始","重新选人","返回大厅"] if mode!=Match.REPLAY else ["继续回放","重新回放","结束回放"]
	for i in choices.size(): button("row%d"%i,choices[i],Rect2(742,338+101*i,436,76),i==cursor)
	label("Esc   继续",960,866,23,DIM,true)

func settings_screen()->void:
	header("游戏设置","S E T T I N G S")
	box(Rect2(311,221,1298,718),Color("080f1af0"))
	var names=["音效音量","震屏强度","闪光强度","战斗音乐","角色语音","显示模式","玩家一按键","玩家二按键","恢复默认"]
	var level=["关闭","低","中","高"]
	var values=[str(data.levels[0]*10)+" %",level[data.levels[1]],level[data.levels[2]],str(data.music_level*10)+" %",str(data.voice_level*10)+" %","全屏" if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else "窗口","更改","更改","重置设置"]
	for i in names.size():
		var y:=292+i*72
		hot("row%d"%i,Rect2(441,y-48,1039,70))
		if cursor==i: stroke(452,y-45,971,62,Color("922713"))
		label(names[i],512,y,32)
		label(values[i],1228,y,29,GOLD,true)
		if i<6:
			label("〈",996,y,28,GOLD)
			label("〉",1377,y,28,GOLD)
			hot("less%d"%i,Rect2(936,y-47,128,68))
	label("↑ ↓   选择       ← →   改变数值       Enter   确认       Esc   返回",960,1000,26,DIM,true)

func bindings_screen()->void:
	header("玩家 %d 按键"%(keyseat+1),"B I N D I N G S")
	box(Rect2(133,227,1653,660),Color("080f1af1"))
	var names=data.names(keyseat)
	var rows:int=(names.size()+1)/2
	for i in names.size():
		var x:=214+(i/rows)*811
		var y:=306+(i%rows)*(86 if rows==7 else 98)
		if i==cursor: stroke(x-10,y-48,619,71,Color("96281c"))
		hot("row%d"%i,Rect2(x-20,y-51,720,81))
		label("上" if keyseat==1 and i==2 else B.NAMES[i],x+46,y,32)
		label("按下新按键" if capture==i else names[i],x+447,y,29,GOLD,true)
	label("Enter 开始设置    ·    按键重复将自动互换    ·    Esc 取消",960,966,24,IVORY,true)
	label("功能键、回车、Tab 和 Esc 留给界面操作",960,1019,21,DIM,true)
