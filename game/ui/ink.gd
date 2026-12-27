extends Control


const BACK = preload("res://art/menu/pier_07.png")
const SERIF = preload("res://fonts/NotoSerifSC-Bold.ttf")
const SLASH = preload("res://audio/blade.wav")
const PARRY = preload("res://audio/guard.wav")
const IVORY := Color("f9e8cc")
const GOLD := Color("efb672")
const DIM := Color("b4b6b6")
const INK := Color("0a1018")
const RED := Color("c8301a")
const CANVAS:=Rect2(0,0,1920,1080)
const Actors=preload("res://data/actors.gd")
const Match=preload("res://modes/match.gd")
const B=preload("res://combat/buttons.gd")
const Sim=Match.Sim
const Profile=preload("res://data/profile.gd")
const STAGE=preload("res://art/menu/stage.png")
const HEAVY=preload("res://audio/impact.wav")
var data=Profile.new()
var roster=Sim.Registry.build()
var duel
var brush:=PackedVector2Array()
var hit_areas:={}
var notices:AcceptDialog
var ambient:=0.0
var hover:=""
var silent:=false
var speech:=preload("res://audio/battle_voice.gd").new()
var sounds:Array=[]
var channel:=0

func _ready()->void:
	add_child(speech)
	for i in 12:
		var voice=AudioStreamPlayer.new()
		add_child(voice)
		sounds.append(voice)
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


func sfx(sample:AudioStream,db:float,pitch:=1.0,skip:=0.0)->void:
	if silent or data.levels[0]==0: return
	var player=sounds[channel]
	channel=(channel+1)%sounds.size()
	player.stop()
	player.stream=sample
	player.pitch_scale=pitch
	player.volume_db=db+linear_to_db(data.levels[0]*0.1)-(3.5 if speech.remaining>0 else 0.0)
	player.play(skip)

func hush()->void:
	for voice in sounds: voice.stop()

func line(x,y,x2,y2,c=GOLD,width=1.5)->void:
	draw_line(Vector2(x,y),Vector2(x2,y2),c,width,true)

func poly(verts:Array,color:Color)->void:
	draw_colored_polygon(PackedVector2Array(verts),color)

func plate(rect:Rect2,c:Color,slant:=12.0)->void:
	var p=rect.position
	var e=rect.end
	poly([p+Vector2(slant,0),Vector2(e.x,p.y),e-Vector2(slant,0),Vector2(p.x,e.y)],c)

func button(code:String,title:String,area:Rect2,active:=false,sz:=30)->void:
	var lit:bool=active or hover==code
	hot(code,area)
	plate(area,Color("b12f19") if lit else Color("0b121eee"))
	var mid=area.get_center()
	if lit:
		diamond(area.position.x+19,mid.y,5,IVORY)
	line(area.position.x+1,area.end.y,area.end.x-12,area.end.y,GOLD if lit else Color("816a53"))
	label(title,mid.x,mid.y+sz*0.36,sz,IVORY if lit else Color("e1cfac"),true)

func shadow(feet:Vector2,radius:float)->void:
	draw_set_transform(feet,0,Vector2(1,0.1))
	draw_circle(Vector2.ZERO,radius,Color("080811ad"))
	draw_set_transform(Vector2.ZERO)

func header(title:String,subtitle:String)->void:
	box(CANVAS,Color("0309118e"))
	box(Rect2(77,68,7,86),RED)
	label(subtitle,108,91,20,GOLD,false,true)
	label(title,105,153,51)
	line(81,182,1838,182,Color("967b58"))
	diamond(1841,182,6,GOLD)
	button("back","Esc   返回",Rect2(1636,80,204,65),false,24)

func embers(offset:float)->void:
	for i in 42:
		var x=fposmod(i*193.3+offset*(14+i%9),1970.0)-15
		var y=fposmod(850+i*67-offset*(12+i%14),1120)
		var c=Color(1,0.45,0.19,0.45+sin(i+offset)*0.30)
		line(x,y,x+4+i%8,y-3,c,1.7+i%3)

func leaves(t:float)->void:
	for i in 9:
		var x=fposmod(410*i+75*t,2060)-50
		var y=fposmod(260*i+53*t+20*sin(t+i),1050)
		draw_set_transform(Vector2(x,y),t+i,Vector2(0.9+0.4*sin(3*t+i),0.86))
		poly([Vector2(0,11),Vector2(-14,4),Vector2(-6,1),Vector2(-11,-9),Vector2(-3,-4),Vector2(0,-16),Vector2(4,-5),Vector2(14,-10),Vector2(7,2),Vector2(11,4)],Color("bd3d23ca"))
		line(0,14,0,-8,Color("792313a4"),1)
	draw_set_transform(Vector2.ZERO)
