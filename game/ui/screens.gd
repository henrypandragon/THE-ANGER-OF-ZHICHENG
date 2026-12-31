extends "res://ui/arena.gd"

enum Screen { HOME, PICK, DUEL, PAUSE, MOVES, RECORDS, OPTIONS, RESULT, KEYS, THEATER, ARCHIVE, OFFLINE }
const Endless=Sim.Endless
const HOME_NAMES=["单机模式","联机模式","按键招式","角色档案","战斗记录","游戏设置","退出游戏"]
const HOME_EN=["OFFLINE","ONLINE   /   N","COMMANDS","FIGHTERS","RECORDS","OPTIONS","EXIT"]
const LOCAL_NAMES=["自由对战","训练模式","无尽挑战"]
const LOCAL_EN=["VERSUS","TRAINING","ENDLESS"]
const LOCAL_MODES=[Match.SOLO,Match.LAB,Match.ENDLESS]
const ANIM_NAMES=["待机","预备","架刀","攻击","后坐","收势","奔跑","跨步","腾空","受击","挑斩","下扫","蓄力","正斩","回斩","突刺","空劈","终结"]
const LEVELS=["静音","极低","低","中低","适中","中","中高","较高","高","强","最大"]
var screen:=Screen.HOME
var cursor:=0
var mode:=Match.SOLO
var picks:=[0,1]
var pick_seat:=0
var preview_form:=false
var folio:=preload("res://ui/folio.gd").new()
var difficulty:=1
var drivers:=[Match.HUMAN,1]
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
	elif screen in [Screen.PICK,Screen.ARCHIVE]:
		pick_screen()
	else:
		draw_texture_rect(BACK,CANVAS,false)
		embers(ambient)
		leaves(ambient)
		match screen:
			Screen.HOME,Screen.OFFLINE: home_screen()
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
	label("The ANGER OF",120,129,38,GOLD)
	label("ZHICHENG",115,207,70)
	line(91,250,559,250,Color("947757"))
	diamond(563,250,6,GOLD)
	var offline:=screen==Screen.OFFLINE
	var names:=LOCAL_NAMES if offline else HOME_NAMES
	var english:=LOCAL_EN if offline else HOME_EN
	if offline:
		button("back","‹    返回首页",Rect2(93,830,244,68),hover=="back",26)
		label("单机模式     /     O F F L I N E",101,310,24,GOLD)
		if cursor==0: label("双人同屏、挑战人机或观看人机对战",103,730,24,GOLD)
	else:
		line(99,489,553,489,Color("94775793"))
		diamond(561,489,4,GOLD)
	for i in names.size():
		if not offline and i==1 and OS.has_feature("web"):
			label("网页版    /    仅限单机",139,429,27,GOLD)
			continue
		var big:=offline or i<2
		var y:=402+i*104 if offline else (333+i*99 if big else 565+(i-2)*81)
		var active:=cursor==i
		var full:=not offline and i==6 and OS.has_feature("web")
		var h:=86 if big else 70
		hot("row%d"%i,Rect2(72,y-h*0.5-14,559,h))
		if active:
			stroke(80,y-h*0.5-14,524,h,Color("b92512"))
			diamond(107,y-14,10,IVORY)
			diamond(107,y-14,5,RED)
		else: diamond(107,y-14,5 if big else 3,Color("b08962"))
		var diff:=12 if active else 0
		label("切换全屏" if full else names[i],139+diff,y,42 if big else 31,IVORY if active or big else Color("d6ccbc"))
		label("FULLSCREEN" if full else english[i],363+diff,y-6,18,IVORY if active else Color("c7ae8d"),false,true)
	box(Rect2(98,957,6,25),RED)
	label("点击选项进入    /    设置可调整触控" if OS.has_feature("web") and data.touch.enabled else "↑ ↓   选择      Enter   确认      F11   全屏",123,979,23,DIM)
	label(("开发版" if "-" in str(ProjectSettings.get_setting("application/config/version")) else "正式版")+"    /    v"+str(ProjectSettings.get_setting("application/config/version"))+"           L   许可信息",98,1028,20,Color("c5b192"))
	box(Rect2(1762,744,65,250),Color("090f16ed"))
	draw_rect(Rect2(1768,750,53,238),Color("b48e59"),false,1.5)
	for i in 4: label("第七码头"[i],1794,803+i*51,29,IVORY,true)

func pick_screen()->void:
	var id:int=dossier if screen==Screen.ARCHIVE else picks[pick_seat]
	var archive:=screen==Screen.ARCHIVE
	folio.paint(self,8 if id==6 else (7 if archive and preview_form else 6) if id==5 else (5 if archive and preview_form and id==4 else id),archive,pick_seat)

func translate_keys(text:String,seat:int=0)->String:
	var names=data.names(seat)
	if seat==0:
		text=text.replace("上 I","{two}")
	var source=["J","K","L","U","I","O","空格"]
	for i in 7:
		text=text.replace(source[i],"{%s}"%i)
	for i in 7:
		text=text.replace("{%s}"%i,names[i+4])
	if seat==0:
		text=text.replace("{two}",names[12])
	return text

func ratio_label(pack:Dictionary,index:int)->String:
	if pack.trait=="oracle" and index in [3,13,21]: return {3:"78/186%",13:"倒错",21:"真伤"}[index]
	if pack.has("beam_ratios") and index==19:
		return "%d–%d%%"%[roundi(pack.beam_ratios.front()*100),roundi(pack.beam_ratios.back()*100)]
	if index==21 and pack.has("awakened"):
		return "%d%%"%roundi(pack.barrage_ratio*100) if preview_form else "解放"
	var percent:float=pack.moves[index].ratio*100
	return "%d%%"%roundi(percent) if is_equal_approx(percent,roundf(percent)) else "%.1f%%"%percent

func command_screen()->void:
	var pack=roster[dossier].dragon if dossier==5 and preview_form else roster[dossier]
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
		var k:Array=k1
		var lines:Array=B.SLOTS[0].duplicate()
		lines.append_array([-1,-2])
		for n in lines.size():
			var i:int=lines[n]
			var y:=344+46*n
			var combo:=i<0
			label(("脱困" if i==-1 else "大招") if combo else B.NAMES[i],138,y,26,IVORY)
			for seat in 2:
				k=k2 if seat else k1
				var key:String=k[6]+" + "+k[9] if i==-1 else (k[3]+" + "+k[8] if i==-2 else (k[2]+" + "+k[8] if seat and i==12 else k[i]))
				label(key,798 if seat else 559,y,22 if key.length()>8 else 25,GOLD,true)
		label("实战要点",1012,284,34,GOLD)
		var help=[
			"K 跳跃，空中再按一次二段跳。下 + K 穿台。",
			"命中后按 L 冲刺取消，倒地按 L 受身。",
			"O 格挡承伤 50%，可致死。完美格挡免伤。",
			"被连击时同按 L + O 脱困，消耗一格，冷却 8 秒。",
			"J + U 破防，普通攻击命中接 上 I 派生重击。",
			"U 耗三珠，I 耗一格一珠，追斩再耗一珠。" if dossier==6 else "U 召唤消耗三格，空格免费。" if dossier==5 and not preview_form else "U 与空格不耗能量。",
			"I 消耗一格。下 + I 消耗独立橙环，全程霸体。",
			"攻击命中积攒橙环，打在防御上也能获得少量。"
		]
		for i in help.size(): label(translate_keys(help[i]),1014,345+57*i,25,IVORY)
		if OS.has_feature("web") and data.touch.enabled:
			label("攻右滑派生重击，技下滑出变招。脱困变灰时正在冷却",1014,844,25,GOLD)
			label("攻和技同按破防，摇杆下 + 跳落台。双人需外接第二套输入",1014,893,23,GOLD)
			return
		label("手柄   十字键 / 左摇杆移动   X 攻击   A 跳跃   B 冲刺",1014,844,23,GOLD)
		label("Y 技能    RB 特殊技    LB 防御    左摇杆按下重击   右摇杆按下专属",1014,893,23,GOLD)
	else:
		for col in 2:
			var x:=110+529*col
			label("指令",x,268,24,GOLD)
			label("招式",x+190,268,24,GOLD)
			label("倍率",x+402,268,24,GOLD)
			for row in 12:
				var at:=12*col+row
				if at>=pack.visible_moves.size(): break
				var index:int=pack.visible_moves[at]
				var m=pack.moves[index]
				var y:=323+row*53
				if row%2==0: box(Rect2(x-8,y-36,497,47),Color("202837c5"))
				var cmd=translate_keys(m.cmd)
				label(cmd,x,y,24 if cmd.length()<=8 else 18,IVORY)
				var move_name:String=pack.awakened.name if index==21 and preview_form and pack.has("awakened") else m.name
				var ratio:=ratio_label(pack,index)
				label(move_name,x+190,y,26 if move_name.length()<=7 else (13 if move_name.length()>16 else 21),IVORY)
				label(ratio,x+433,y,23 if ratio.length()<7 else 19,pack.accent,true)
		label("连段练习",1244,271,32,GOLD)
		for i in pack.routes.size():
			label("%02d"%(i+1),1246,338+75*i,23,GOLD)
			var route=translate_keys(pack.routes[i])
			label(route,1304,338+75*i,24 if route.length()<26 else 18,IVORY)
		label(translate_keys("受击中 L + O 脱困  ·  一格  /  8 秒"),1246,833,24,pack.accent)
		label("倍率以攻击力为基准，连击时伤害衰减。",1246,896,23,DIM)
		if dossier in [4,5]: button("form","F    "+("基础形态" if preview_form else ("奶蛙龙形" if dossier==5 else "真名解放")),Rect2(1520,219,276,64),preview_form,23)
	label("← →   换人        Enter   切页        F8   动作分解        Esc   返回",960,1026,24,IVORY,true)

var gallery_group:="base"
var gallery_dir:=1
func gallery_ids()->Array:
	var pack=roster[dossier].dragon if dossier==5 and preview_form else roster[dossier]
	if dossier==6: return range(16) if gallery_group=="base" else range(16,28)
	if dossier==5:
		var start:=gallery_list().find(gallery_group)*10
		if gallery_group=="双生" and not preview_form: return range(90,108)
		if gallery_group=="突进" and not preview_form: return range(30,40)+range(108,116)
		return range(start,start+10)
	if gallery_group=="base": return [0,1,2,3,5]+range(8,18) if pack.has("weapon_layer") else range(18)
	if gallery_group=="fire" and pack.has("weapon_layer"): return pack.sequences.fire.slice(0,3)
	return pack.sequences.get(gallery_group,range(18))

func gallery_list()->Array:
	if dossier==6: return ["base","连携"]
	if dossier==5: return preload("res://ui/twin_motion.gd").GROUPS
	var groups:Array=["base"]
	groups.append_array(roster[dossier].sequences.keys())
	return groups

func choose_group(key:String)->void:
	gallery_group=key
	gallery_frame=0
	gallery_auto=false

func swap_actor()->void:
	preview_form=false
	dossier=(dossier+1)%roster.size()
	if not gallery_list().has(gallery_group): choose_group("base")
	gallery_frame=mini(gallery_frame,gallery_ids().size()-1)

func theatre_screen()->void:
	var pack=roster[dossier].dragon if dossier==5 and preview_form else roster[dossier]
	var cells:=gallery_ids()
	var groups:=gallery_list()
	var pos:int=cells[gallery_frame]
	var title:String=pack.get("base_labels",ANIM_NAMES)[pos] if pos<18 else Motion.LABELS.get(gallery_group,gallery_group)
	if dossier==6: title=preload("res://ui/sage_art.gd").LABELS[pos]
	if dossier==5: title="基本姿势" if gallery_group=="base" else gallery_group
	if dossier==5 and not preview_form and title=="异变": title="通灵"
	header(pack.title+"   /   动作分解","M O T I O N     /     %d    F R A M E S"%(28 if dossier==6 else (100 if preview_form else 116) if dossier==5 else 18+pack.cels.size()-(4 if pack.has("weapon_layer") else 0)))
	box(Rect2(72,205,1776,755),Color("080f18ef"))
	shadow(Vector2(514,748),238)
	var royal:bool=(dossier==5 and preview_form) or dossier==4 and (gallery_group=="barrage" or preview_form)
	var scale_actor:=0.58 if dossier==4 else (0.695 if pack.has("weapon_layer") else 0.765)
	Actors.draw_actor(self,pack,pos,Vector2(514,746),scale_actor,gallery_dir,Color.WHITE,royal)
	label(title+"   ·   %02d / %02d"%[gallery_frame+1,cells.size()],510,859,36,pack.accent,true)
	if dossier in [4,5]:
		if gallery_group=="barrage": label("真名解放限定",510,914,23,GOLD,true)
		else: button("form","F    "+("基础形态" if royal else ("奶蛙龙形" if dossier==5 else "真名解放")),Rect2(367,879,286,57),royal,23)
	for j in groups.size():
		var key:String=groups[j]
		var name:String="基本姿势" if key=="base" else Motion.LABELS.get(key,key)
		if dossier==5 and not preview_form and key=="异变": name="通灵"
		if pack.trait=="mark" and key=="cross": name="雷光拔剑"
		var x:=935+((j%5)*172)
		button("clip"+key,name,Rect2(x,230+(j/5)*62,157,50),key==gallery_group,21)
	for i in cells.size():
		var r:=Rect2(933+i%6*143,428+(i/6)*137,137,129)
		box(r,Color("403541") if gallery_frame==i else Color("182231"))
		if i==gallery_frame: draw_rect(r,pack.accent,false,2)
		hot("cel%d"%i,r)
		label("%02d"%(i+1),r.position.x+7,r.position.y+21,15,DIM,false,true)
		Actors.draw_actor(self,pack,cells[i],Vector2(r.get_center().x,r.end.y-15),0.095 if dossier==4 or pack.has("weapon_layer") else 0.123,gallery_dir,Color.WHITE,royal)
	button("switch","切换人物",Rect2(940,864,241,62),false,23)
	button("auto","暂停" if gallery_auto else "自动展示",Rect2(1202,864,251,62),gallery_auto,23)
	button("mirror","转向",Rect2(1476,864,231,62),false,23)
	label("↑ ↓  动作组      ← →  逐帧      Tab  换人      R  转向      空格  播放      Esc  返回",960,1020,24,IVORY,true)

func run_key(ids:Array)->String:
	return roster[ids[0]].id+"_"+roster[ids[1]].id

func record_screen()->void:
	header("战斗记录","L O C A L    /    R E C O R D S")
	box(Rect2(82,238,1754,646),Color("080e19ed"))
	button("board","单人纪录" if cursor else "无尽纪录",Rect2(1270,80,310,65),true,26)
	if cursor:
		label("无尽   /   对手 →",163,329,32,GOLD)
		for i in roster.size():
			label(roster[i].title,539+190*i,329,26,GOLD,true)
			var y:=391+i*74
			line(151,y-48,1772,y-48,Color("776342"))
			label(roster[i].title,172,y+15,31,IVORY)
			for j in roster.size():
				var run=data.endurance.get(run_key([i,j]),{})
				label(str(run.get("points","—")),539+190*j,y,31,IVORY,true)
				if run: label(Endless.clock(run.elapsed)+"   /   %d 连"%run.best,539+190*j,y+32,21,DIM,true)
	else: solo_records()
	if latest.size(): button("replay","回看上一场",Rect2(756,905,408,72),true)
	label("← →  切换纪录     /     横向选对手，纵向选我方。无尽回放最多保留最近五分钟。" if cursor else "← →  切换纪录     /     单人最高分按角色和难度保存。",960,1024,25,IVORY,true)

func solo_records()->void:
	label("单人最高分",185,329,35,GOLD)
	for i in Match.TIERS.size():
		label(Match.TIERS[i],705+i*305,329,32,GOLD,true)
	for j in roster.size():
		var y:=391+j*74
		line(156,y-48,1769,y-48,Color("776342"))
		Actors.draw_actor(self,roster[j],0,Vector2(219,y+40),0.16)
		label(roster[j].title,332,y+14,32,IVORY)
		for i in Match.TIERS.size():
			var best=data.best(roster[j].id,i)
			label(str(best) if best else "—",705+i*305,y+14,36,IVORY,true)


func result_screen()->void:
	var win:bool=latest.wins[0]==2
	var player:int=latest.get("human_seat",0)
	var s=latest.stats[player]
	var score=Sim.breakdown(s)
	var local:bool=latest.mode==Match.LOCAL
	var title:=("P1 获胜" if win else "P2 获胜") if local else ("战斗胜利" if latest.wins[player]==2 else "战斗失利")
	var survival:bool=latest.mode==Match.ENDLESS
	if survival:
		header("无尽挑战   /   "+Endless.clock(latest.elapsed),"E N D L E S S    /    LV. %02d"%(Endless.level(latest.elapsed)+1))
		score=[s.damage*3,s.tech,Endless.points(s),Endless.clock(latest.elapsed)]
	else: header(title,"R E S U L T    /    %d  -  %d"%latest.wins)
	var victor=roster[latest.ids[0 if win or survival else 1]]
	plate(Rect2(81,227,635,613),Color("090e18da"),47)
	Actors.draw_actor(self,victor,0,Vector2(384,727),0.94)
	label(victor.title,385,801,47,victor.accent,true)
	box(Rect2(779,226,1057,614),Color("080e19eb"))
	if local:
		var watching:bool=latest.get("spectator",false)
		label("人机观战" if watching else "本地双人",865,308,30,GOLD)
		for side in 2:
			var tag:="P%d"%(side+1)
			if watching: tag+="  "+Match.TIERS[latest.drivers[side]]
			label(tag,1358+267*side,308,28,IVORY,true)
		for k in 2:
			var v=latest.stats[k]
			var stats=[["胜局",latest.wins[k]],["总伤害",v.damage],["最高连击",v.best],["最高连段伤害",v.peak],["完美防反",v.parry],["命中次数",v.hits]]
			for i in stats.size():
				if k==0: label(stats[i][0],865,399+i*71,26,GOLD)
				label(str(stats[i][1]),1358+k*267,399+i*71,32,IVORY,true)
	else:
		if survival:
			label("对手    "+roster[latest.ids[1]].title,860,311,29,GOLD)
			label("个人最高",860,392,26,DIM)
			label(str(data.endurance[run_key(latest.ids)].points),860,467,46,GOLD)
		else:
			label("P%d   综合评级"%(player+1),860,311,31,GOLD)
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
	if OS.has_feature("web"):
		var panel=["触控  "+("开" if data.touch.enabled else "关"),"尺寸  "+["小","中","大"][data.touch["size"]],"透明度  "+["高","中","低"][data.touch.alpha],"左右互换" if not data.touch.mirror else "恢复左右"]
		for i in 4:
			button("touch_"+["enabled","size","alpha","mirror"][i],panel[i],Rect2(1620,234+i*120,270,96),false,28)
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
	var rows:int=6
	for i in B.SLOTS[keyseat].size():
		var slot:int=B.SLOTS[keyseat][i]
		var x:int=214+(i/rows)*811
		var y:int=306+(i%rows)*(86 if rows==7 else 98)
		if i==cursor: stroke(x-10,y-48,619,71,Color("96281c"))
		hot("row%d"%i,Rect2(x-20,y-51,720,81))
		label(B.NAMES[slot],x+46,y,32)
		label("按下新按键" if capture==slot else names[slot],x+447,y,29,GOLD,true)
	label("Enter 开始设置    ·    按键重复将自动互换    ·    Esc 取消",960,966,24,IVORY,true)
	label("功能键、回车、Tab 和 Esc 留给界面操作",960,1019,21,DIM,true)
