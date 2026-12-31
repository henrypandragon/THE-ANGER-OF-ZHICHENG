extends Control

# Only the skill column clips its contents. The panoramic artwork, typography
# and controls are drawn by the parent so they share the menu's hit testing.
const Seals=preload("res://ui/skill_seals.gd")
const SERIF=preload("res://fonts/NotoSerifSC-Bold.ttf")
const TITLE=["SASUKE UCHIHA","VALENCINA","TONG ZHICHENG","SHENGJUN","ARTORIA PENDRAGON","GUOSHI","THE DIVINER"]
const ROMAN=["I","II","III","IV","V","VI","VII"]
const SHORT=["佐助","瓦伦希娜","童志诚","圣君","Saber","国师","神算子"]
const PANEL=Rect2(1370,186,480,565)
const WARM=Color("ebcb92")
const WHITE=Color("fff6e4")
const MIST=Color("c3cbd4")
const NAVY=Color("0c1420")
const OXBLOOD=Color("ac321f")
const PAPER_SIZE=Vector2(1920,1080)
const ROW=108
const SWAP_TIME=0.35
const TAP_SLOP=13
const SWIPE=76

var seals:=Seals.new()
var current:Texture2D
var previous:Texture2D
var artwork_only:=false
var art_id:=-1
var swipe_dir:=1
var transition:=1.0
var pan:=0.0
var expanded:=1
var scroll:=0.0
var scroll_max:=0.0
var row_areas:Array[Rect2]=[]
var _details:Array=[]
var _pack:Dictionary
var _revealed:=false
var _ink:Color
var _labels:Array=[]
var _pointer:=-1
var _origin:=Vector2.ZERO
var _drag:=0
var _scroll_anchor:=0.0
var _lines:PackedStringArray
var _desc:=""
var _body_height:=0.0
var _focus:=1

func _init():
	position=PANEL.position
	size=PANEL.size
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	visible=false

func clear_drag()->void:
	_pointer=-1
	_drag=0
	pan=0

func leave()->void:
	clear_drag()
	visible=false
	previous=null
	current=null
	art_id=-1
	transition=1
	scroll=0

func tick(dt:float)->void:
	if transition<1:
		transition=minf(1,transition+dt/SWAP_TIME)
		if transition>=1: previous=null
	queue_redraw()

func _load_art(id:int)->Texture2D:
	var path:="res://art/dossiers/%d.png"%id
	if ResourceLoader.exists(path): return load(path) as Texture2D
	return null

func _draw_art(page,tex:Texture2D,id:int,shift:float,alpha:float)->void:
	if alpha<=0.001: return
	if tex:
		var sz:=tex.get_size()
		var zoom:=maxf(PAPER_SIZE.x/sz.x,PAPER_SIZE.y/sz.y)
		var painted:=sz*zoom
		var offset:=(PAPER_SIZE-painted)*0.5
		page.draw_texture_rect(tex,Rect2(offset+Vector2(shift,0),painted),false,Color(1,1,1,alpha))
	else:
		var pack:Dictionary=page.roster[mini(id,page.roster.size()-1)]
		page.draw_texture_rect(page.BACK,page.CANVAS,false,Color(1,1,1,alpha))
		page.Actors.draw_actor(page,pack,0,Vector2(960+shift,838),1.4,1,Color(1,1,1,alpha),id==5)

func _shade(page,r:Rect2,c1:Color,c2:Color,vertical:=false)->void:
	var p:=r.position
	var e:=r.end
	page.draw_polygon(PackedVector2Array([p,Vector2(e.x,p.y),e,Vector2(p.x,e.y)]),
		PackedColorArray([c1,c1,c2,c2] if vertical else [c1,c2,c2,c1]))

func _slot(id:int)->int:
	return 6 if id==8 else 5 if id>=6 else mini(id,4)

func _swap(page,id:int)->void:
	if art_id==id: return
	var form_change:=_slot(id)==_slot(art_id)
	if art_id>=0 and not form_change:
		var delta:=posmod(_slot(id)-_slot(art_id),page.roster.size())
		swipe_dir=1 if delta<=page.roster.size()/2 else -1
	previous=current
	current=_load_art(id)
	transition=1.0 if art_id<0 or not previous or not current else 0.0
	art_id=id
	expanded=4 if form_change or id==5 else 0
	_focus=expanded
	scroll=0
	_pack=page.roster[_slot(id)]
	if id==7: _pack=_pack.dragon
	_revealed=id==5
	_ink=Color("ffda86") if _revealed else _pack.accent
	var finisher:Dictionary=(_pack.awakened if _revealed else _pack.ultimate).duplicate()
	finisher.desc+=" 攻击命中积攒橙环，满环释放，不消耗三格能量。"
	_details=[_pack.passive,_pack.basic,_pack.utility,_pack.special,finisher]

func paint(page,id:int,archive:bool,seat:int)->void:
	_swap(page,id)
	var selected:int=_slot(id)
	var keyseat:=1 if not archive and (page.mode==page.Match.LOCAL or (page.mode==page.Match.SOLO and page.drivers==[-1,-1])) and seat==1 else 0
	var keys:Array=page.data.names(keyseat)
	_labels=["自动",keys[7],keys[10],keys[8],keys[3]+" + "+keys[8]]
	page.box(page.CANVAS,NAVY)
	var t:=smoothstep(0.0,1.0,transition)
	if previous and t<1: _draw_art(page,previous,id,-swipe_dir*186*t,1.0)
	_draw_art(page,current,id,swipe_dir*145*(1.0-t)+pan,1.0 if t>=1 else t)
	if archive and artwork_only:
		visible=false
		return
	# Hold the dark tone under the right-aligned numbers, then fade it before the face.
	_shade(page,Rect2(0,0,450,1080),Color("050b15f5"),Color("050b1599"))
	_shade(page,Rect2(450,0,325,1080),Color("050b1599"),Color("050b1500"))
	_shade(page,Rect2(1180,0,740,1080),Color("050b1500"),Color("060d1bdd"))
	_shade(page,Rect2(0,0,1920,176),Color("040913ca"),Color("04091300"),true)
	_shade(page,Rect2(0,657,1920,340),Color("050a1200"),Color("050a12fd"),true)
	page.box(Rect2(0,996,1920,84),Color("050a12"))
	var intro:=smoothstep(0.16,0.97,transition)
	page.draw_set_transform(Vector2(-42*(1-intro),0))
	_identity(page,selected,intro,keyseat)
	page.draw_set_transform(Vector2.ZERO)
	page.box(Rect2(1370,122,480,629),Color("09121ff0"))
	page.line(1370,122,1850,122,WARM,2)
	page.box(Rect2(1370,122,6,63),OXBLOOD)
	page.label("战技档案",1394,164,27,WHITE)
	page.label("S K I L L S    /    05",1683,162,16,WARM,false,true)
	page.line(1370,751,1850,751,Color("c6aa7d"),1)
	page.diamond(1370,751,4,WARM)
	page.diamond(1850,751,4,WARM)
	self_modulate.a=0.30+0.7*intro
	visible=true
	_layout_rows()
	for i in 5:
		var area:Rect2=row_areas[i]
		area.position+=position
		if PANEL.intersects(area): page.hot("skill%d"%i,area.intersection(PANEL))
	_tools(page,archive,selected)
	_carousel(page,selected,archive,seat)
	if not archive: _picker(page)
	else:
		page.line(123,950,1797,950,Color("8b7860"),1)
		page.diamond(960,950,5,WARM)
		page.label("← →   切换角色        ↑ ↓   查看技能        Enter   展开 / 收起        Tab   完整招式        Esc   返回",960,1015,23,MIST,true)
	queue_redraw()

func _identity(page,id:int,alpha:float,seat:int)->void:
	var stats:Dictionary=_pack.forms.royal.stats if _revealed else _pack.stats
	var col:=Color(WHITE,alpha)
	var accent:=Color(_ink,alpha)
	var gold:=Color(WARM,alpha)
	# A vertical seal and the slim rank rule pin the name to the left margin.
	page.diamond(100,232,29,Color(WARM,0.88*alpha))
	page.diamond(100,232,26,Color(NAVY,alpha))
	page.label(ROMAN[id],100,240,21,gold,true)
	page.label("F I G H T E R    /    %02d"%(id+1),151,239,21,gold,false,true)
	page.line(360,232,489,232,gold,1)
	var title:String=_pack.title
	var fs:=mini(76,int(475.0*72/maxf(1,SERIF.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,72).x)))
	page.label(title,73,335,fs,col)
	page.label(TITLE[id],81,379,25,accent,false,true)
	page.box(Rect2(81,409,5,28),Color(OXBLOOD,alpha))
	page.label("真名解放    /    剑气压制" if _revealed else _pack.tag,102,434,24,col)
	var values:Array=[stats.hp,stats.atk,stats.def,stats.pen,stats.crit+(10 if _revealed else 0)]
	for i in values.size():
		var yy:=478+43*i
		page.label(["生命值","攻击力","防御力","穿透值","暴击率"][i],80,yy,25,col)
		page.label(["HP","ATK","DEF","PEN","CRIT"][i],171,yy-2,17,gold,false,true)
		var amount:float=float(values[i])/[4000.0,200.0,40.0,25.0,50.0][i]
		for j in 15:
			var x:=230+12*j
			page.plate(Rect2(x,yy-19,11,16),Color(_ink,alpha*(0.9 if float(j)/15<amount else 0.2)),3.0)
		page.label(str(values[i])+("%" if i==4 else ""),476,yy,32,col,true,true)
	page.line(82,674,507,674,Color(WARM,alpha*0.55),1)
	page.label("1 穿透抵消 1 防御，剩余每点防御减伤 1%",82,701,20,gold)
	page.label("暴击伤害 ×1.75",82,730,21,gold)
	var keys:Array=page.data.names(seat)
	page.label("%s + %s   脱困     /     一格能量 · 冷却 8 秒"%[keys[6],keys[9]],82,758,21,col)


func _tools(page,archive:bool,id:int)->void:
	var title:String="角色档案" if archive else ["自由对战","训练模式","自由对战","","无尽挑战"][page.mode]
	page.hot("back",Rect2(55,34,153,66))
	page.plate(Rect2(55,34,153,66),OXBLOOD if page.hover=="back" else Color("091320cf"),9)
	page.line(98,54,84,67,WHITE,2)
	page.line(84,67,98,80,WHITE,2)
	page.label("返回",119,77,24,WHITE)
	page.label(title,236,79,32,WHITE)
	if archive:
		var original:=Rect2(440,34,194,64)
		page.plate(original,OXBLOOD if page.hover=="illustration" else Color("091320dd"),8)
		page.hot("illustration",original)
		page.label("H    查看原画",537,75,23,WHITE,true)
	if archive and id in [4,5]:
		var label:String=("人形" if art_id==7 else "龙形") if id==5 else ("基础形态" if _revealed else "真名解放")
		var r:=Rect2(1321,32,267,66)
		page.plate(r,OXBLOOD if page.hover=="form" else Color("091320dd"),8)
		page.hot("form",r)
		page.diamond(1350,65,8,WARM)
		page.label("F    预览"+label,1376,74,23,WHITE)
	var area:=Rect2(1604,32,248,66)
	page.hot("commands",area)
	page.plate(area,OXBLOOD if page.hover=="commands" else Color("091320dd"),8)
	page.label("Tab    完整招式",1728,74,24,WHITE,true)
	page.line(1604,98,1844,98,WARM)

func _carousel(page,id:int,archive:bool,seat:int)->void:
	var yy:=862 if archive else 821
	var n:int=page.roster.size()
	var width:=202
	var x0:=960-n*width/2
	for i in n:
		var x:=x0+i*width
		var code:="hero%d"%i
		var active:=id==i
		var r:=Rect2(x+2,yy-41,width-4,82)
		var c:Color=page.roster[i].accent
		if i==4 and _revealed: c=_ink
		page.hot(code,r)
		page.plate(r,Color("1a2839f7") if active or page.hover==code else Color("0b111ed9"),10)
		page.line(x+3,yy+41,x+width-12,yy+41,c if active else Color("807360"),3 if active else 1)
		if active:
			page.diamond(x+width/2,yy-42,9,c)
			page.diamond(x+width/2,yy-42,4,NAVY)
			page.line(x+12,yy-41,x+width-2,yy-41,c,2)
		page.label(ROMAN[i],x+34,yy+7,18,c if active else WARM,true)
		page.label(SHORT[i],x+114,yy+10,27,WHITE if active else MIST,true)
	for direct in [-1,1]:
		var side:=x0-60 if direct<0 else 1920-x0+60
		var code:=("browse" if archive else "p%d"%seat)+("+" if direct==1 else "-")
		page.hot(code,Rect2(side-45,yy-44,90,88))
		for trail in 2:
			var x:int=side-trail*direct*13
			var col:=Color(WHITE if page.hover==code else WARM,1.0 if not trail else 0.52)
			page.line(x-8*direct,yy-17,x+9*direct,yy,col,3)
			page.line(x+9*direct,yy,x-8*direct,yy+17,col,3)

func _versus_picker(page)->void:
	for i in 2:
		var x:=70+i*730
		var pack:Dictionary=page.roster[page.picks[i]]
		var id:="seat%d"%i
		var active:bool=page.pick_seat==i
		var rect:=Rect2(x,919,337,88)
		page.hot(id,rect)
		page.plate(rect,Color("25364c") if active or page.hover==id else Color("121e2d"),8)
		page.label("P%d"%(i+1),x+53,973,26,WARM,true)
		page.label(pack.title,x+202,974,30,WHITE,true)
		page.line(x,1006,x+330,1006,pack.accent if active else Color("645c51"),3)
		if page.cursor==i: page.diamond(x+169,919,6,pack.accent)
		var driver:int=page.drivers[i]
		var focused:bool=page.cursor==2+2*i
		var role:String="真人" if driver<0 else "人机 · "+page.Match.TIERS[driver]
		var dx:=x+345
		page.plate(Rect2(dx,919,290,88),Color("493527") if focused else Color("202736"),8)
		for k in 2:
			var key:="driver%d"%i+("-" if not k else "+")
			var area:=Rect2(dx+(79 if k else 0),919,211 if k else 79,88)
			page.hot(key,area)
			var px:=dx+(254 if k else 36)
			page.label("›" if k else "‹",px,976,40,WHITE if key==page.hover else WARM,true)
		page.label(role,dx+145,972,25,WHITE if driver<0 else WARM,true)
		if focused:
			page.diamond(dx+145,919,6,WARM)
			page.line(dx,1006,dx+283,1006,WARM,3)
	page.label("VS",753,972,26,WARM,true)
	var count:int=page.drivers.count(-1)
	var key_hint:="双方独立选择难度，自动对战不计入个人纪录" if not count else ("真人使用第一套键位或触控" if count==1 else "P1 使用第一套键位，P2 使用第二套键位或手柄")
	page.label("点左右箭头切换真人与四档人机    /    "+key_hint+"    /    ↑ ↓  选择项目    ← →  调整    Enter  确认",960,1050,21,MIST,true)

func _picker(page)->void:
	page.box(Rect2(0,896,1920,184),Color("09111cf3"))
	page.line(72,896,1848,896,Color("786243"),1)
	if page.mode==page.Match.SOLO: _versus_picker(page)
	else: _training_picker(page)
	var action:=Rect2(1472,915,372,90)
	page.hot("start",action)
	page.plate(action,Color("cb4024") if page.cursor==3 or page.hover=="start" else OXBLOOD,12)
	page.line(1472,1005,1832,1005,WARM,2)
	if page.cursor==3: page.diamond(1658,915,8,WARM)
	var watch:bool=page.mode==page.Match.SOLO and not page.drivers.has(-1)
	page.label("开始训练" if page.mode==page.Match.LAB else ("开始观战" if watch else "开始对战"),1643,972,33,WHITE,true)
	page.line(1791,948,1803,960,WHITE,2)
	page.line(1803,960,1791,972,WHITE,2)

func _training_picker(page)->void:
	for i in 2:
		var x:=78+i*436
		var active:bool=page.cursor==i
		var p:Dictionary=page.roster[page.picks[i]]
		var r:=Rect2(x,921,340,81)
		var code:="seat%d"%i
		page.hot(code,r)
		page.plate(r,Color("26364b") if active or page.hover==code else Color("101a29"),7)
		var tag:="P1" if not i else ("P2" if page.mode==page.Match.LOCAL else ("假人" if page.mode==page.Match.LAB else "CPU"))
		page.label(tag,x+55,970,23,WARM,true)
		page.label(p.title,x+205,972,31 if p.title.length()<=6 else 24,WHITE,true)
		page.line(x,1002,x+333,1002,p.accent if active else Color("6d695e"),4 if active else 1)
		if active: page.diamond(x+170,921,6,p.accent)
	page.label("VS",465,971,29,WARM,true)
	if page.mode==page.Match.ENDLESS:
		var run=page.data.endurance.get(page.run_key(page.picks),{})
		page.label("困难   /   对手不死   /   一条命",1158,953,25,WARM,true)
		page.label("本组最高分   %s"%str(run.get("points","—")),1158,992,24,MIST,true)
	elif page.mode!=page.Match.LOCAL:
		page.label("难度",935,968,23,MIST)
		for i in page.Match.TIERS.size():
			var x:int=988+i*117
			var code:="tier%d"%i
			var active:bool=i==page.difficulty
			var r:=Rect2(x,927,115,67)
			page.hot(code,r)
			if active or page.hover==code:
				page.plate(r,Color("41352a") if active else Color("1c2b3d"),6)
			page.label(page.Match.TIERS[i],x+57,969,25,WARM if active else MIST,true)
			if active: page.line(x,994,x+109,994,WARM,2)
			if active and page.cursor==2: page.diamond(x+57,925,6,WARM)
	else:
		page.label("P2    方向键 + 小键盘 / 手柄",1158,970,24,MIST,true)
	var hint:="← →  切换角色 / 难度        ↑ ↓  选择项目        1 – 5  展开技能        Enter  确认        Esc  返回"
	if page.cursor==2:
		var strategy:String=["反应较慢，以短连段为主","主动防守，利用平台追击","预判重复动作，保留脱困能量","专属起手、确认连段、抓破绽反击"][page.difficulty]
		if page.mode==page.Match.LAB: strategy="仅影响电脑假人    /    "+strategy
		hint=strategy+"        ← →  切换难度        Enter  确认        Esc  返回"
	elif page.mode==page.Match.ENDLESS:
		hint="每 30 秒对手变强    /    伤害 × 3 加操作分    /    频繁重复同一招会降低操作奖励"
	elif page.mode==page.Match.LOCAL:
		hint=hint.replace(" / 难度","")
	page.label(hint,960,1050,21,MIST,true)

func _layout_rows()->void:
	if _details.is_empty(): return
	var desc:String=_details[expanded].desc if expanded>=0 else ""
	if desc!=_desc:
		_desc=desc
		var para:=TextParagraph.new()
		para.width=420
		para.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
		para.add_string(desc,SERIF,24,"zh")
		_lines.clear()
		for i in para.get_line_count():
			var span:=para.get_line_range(i)
			_lines.append(desc.substr(span.x,span.y-span.x).strip_edges())
	_body_height=38*_lines.size()+78 if expanded>=0 else 0
	scroll_max=maxf(0,ROW*5+_body_height-size.y)
	scroll=clampf(scroll,0,scroll_max)
	var row_height:=clampf(floorf((size.y-_body_height)/5),ROW,137)
	var y:=-scroll
	row_areas.clear()
	for i in 5:
		row_areas.append(Rect2(0,y,size.x,row_height))
		y+=row_height
		if i==expanded: y+=_body_height

func _text(value:String,x:float,y:float,fs:int,c:Color,align:=HORIZONTAL_ALIGNMENT_LEFT,w:float=-1)->void:
	draw_string(SERIF,Vector2(x,y),value,align,w,fs,c)

func _metrics()->String:
	if art_id==8: return ["聚珠    /    上限 8 颗","左右倒错    /    持续 3 秒","冷却    /    10 秒","流星 %d%%    /    追斩 %d%%"%[roundi(_pack.moves[19].ratio*100),roundi(_pack.chase.ratio*100)],"真伤领域    /    3 – 7 秒"][expanded]
	if expanded==0: return "被动生效    /    无需消耗"
	if expanded==2: return "专属动作    /    无需消耗"
	if expanded==1 and _pack.moves[13].kind=="call": return "召唤生命    /    2 000"
	if expanded==3 and _pack.has("beam_ratios"):
		var ratios:Array=_pack.beam_ratios
		return "攻击倍率    /    %d%% – %d%%"%[roundi(ratios.front()*100),roundi(ratios.back()*100)]
	var move:Dictionary=_pack.moves[13 if expanded==1 else (19 if expanded==3 else 21)]
	var ratio:float=_pack.barrage_ratio if _revealed and expanded==4 else move.ratio
	if ratio==0 and _pack.has("release_seconds"): return "形态转换    /    持续 %d 秒"%_pack.release_seconds
	return "攻击倍率    /    %d%%"%roundi(ratio*100)

func _draw()->void:
	if row_areas.is_empty() or art_id<0: return
	for i in 5:
		var r:=row_areas[i]
		var y:=r.get_center().y-ROW/2
		var active:=expanded==i
		var hovered:bool=get_parent().hover=="skill%d"%i
		var c:=_ink if active or hovered else WARM
		var icon:int=[0,1,0,1,2][i]
		var emblem:=22+icon if art_id==8 else (16+(3 if art_id==7 else 0)+icon) if art_id>=6 else 15 if _revealed and i==4 else mini(art_id,4)*3+icon
		draw_rect(r,Color("243346") if active or hovered else Color("111d2bf6"))
		draw_line(r.position,Vector2(size.x,r.position.y),Color("524c42"))
		if active: draw_rect(Rect2(0,r.position.y,4,r.size.y),_ink)
		seals.seal(self,Vector2(22,y+18),emblem,_ink if active or hovered else WARM)
		_text(["被动","战技","专属","特殊技","大招"][i],119,y+39,19,c)
		var cost:String=["自动","三珠","免费","格＋珠","橙环"][i] if art_id==8 else ["自动","三格" if art_id==6 else "免费","免费","一格","橙环"][i]
		if i: _text(cost,203,y+39,18,MIST)
		_text(_details[i].name,118,y+80,16 if _details[i].name.length()>16 else 28,WHITE)
		var key_width:=SERIF.get_string_size(_labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
		_text(_labels[i],251,y+39,clampi(int(21*155/maxf(key_width,1)),13,21),c,HORIZONTAL_ALIGNMENT_RIGHT,155)
		draw_line(Vector2(429,y+58),Vector2(449,y+58),c,2)
		if not active: draw_line(Vector2(439,y+48),Vector2(439,y+68),c,2)
		if active:
			var top:=r.end.y
			draw_rect(Rect2(0,top,size.x,_body_height),Color("121e2ad1"))
			for k in _lines.size():
				_text(_lines[k],26,top+39+k*38,24,WHITE)
			var base:=top+_body_height-24
			_text(_metrics(),26,base,20,_ink)
			draw_line(Vector2(320,base-6),Vector2(451,base-6),Color(_ink,0.4))
	if scroll_max>0:
		var h:=size.y*size.y/(size.y+scroll_max)
		draw_rect(Rect2(size.x-5,0,5,size.y),NAVY)
		draw_rect(Rect2(size.x-5,scroll/scroll_max*(size.y-h),5,h),WARM)
	elif expanded<0 and size.y>640:
		_text("选择技能以查看详情",0,496,23,MIST,HORIZONTAL_ALIGNMENT_CENTER,size.x)

func select_skill(index:int,toggle:=true)->void:
	_focus=index
	expanded=-1 if toggle and index==expanded else index
	scroll=0
	_layout_rows()
	if expanded>=0 and not row_areas.is_empty():
		scroll=clampf(minf(row_areas[index].position.y,row_areas[index].end.y+_body_height-size.y),0,scroll_max)
	queue_redraw()

func cycle_skill(direction:int)->void:
	select_skill(posmod(_focus+direction,5),false)

func toggle_focus()->void:
	select_skill(_focus)

func scroll_by(displacement:float)->void:
	var to:=clampf(scroll+displacement,0,scroll_max)
	if is_equal_approx(to,scroll): cycle_skill(signi(int(displacement)))
	else: scroll=to

# A click on an icon is deferred until release so that dragging the icon
# can scroll the column without also collapsing the selected description.
func gesture(page,e:InputEvent)->bool:
	if e is InputEventMouseButton and e.pressed:
		var way:=0
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: way=-1
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: way=1
		if way:
			if not artwork_only and PANEL.has_point(e.position): scroll_by(way*68.0)
			else: page.choose_relative(way)
			return true
	var touch:=e is InputEventScreenTouch or e is InputEventScreenDrag
	var is_button:=e is InputEventScreenTouch or e is InputEventMouseButton
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not (touch or is_button or e is InputEventMouseMotion): return false
	var id:int=e.index if touch else -2
	var p:Vector2=e.position
	if is_button and e.pressed:
		if _pointer!=-1: return true
		if not artwork_only and not Rect2(0,110,1920,650).has_point(p): return false
		_pointer=id
		_origin=p
		_scroll_anchor=scroll
		_drag=0
		return true
	if id!=_pointer: return false
	var delta:=p-_origin
	if not _drag and delta.length()>TAP_SLOP:
		_drag=1 if absf(delta.x)>absf(delta.y) else 2
	if _drag==1: pan=clampf(delta.x*0.20,-96,96)
	elif not artwork_only and _drag==2 and PANEL.has_point(_origin):
		scroll=clampf(_scroll_anchor-delta.y,0,scroll_max)
	if is_button:
		if _drag==1 and absf(delta.x)>=SWIPE:
			page.choose_relative(-signi(int(delta.x)))
		elif _drag==2 and PANEL.has_point(_origin) and not scroll_max and absf(delta.y)>SWIPE:
			cycle_skill(-signi(int(delta.y)))
		elif not _drag and artwork_only:
			artwork_only=false
		elif not _drag and PANEL.has_point(_origin):
			for i in row_areas.size():
				if row_areas[i].has_point(p-position):
					select_skill(i)
					break
		clear_drag()
	return true
