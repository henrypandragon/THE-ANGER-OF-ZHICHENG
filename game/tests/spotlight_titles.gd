extends Control
const FONT=preload("res://fonts/NotoSerifSC-Bold.ttf")
const INK=Color("080e18")
const IVORY=Color("fff4dd")
const ACCENTS=[Color("92d7ff"),Color("ffc37b"),Color("ffb954"),Color("cae781"),Color("a7e5ff")]
const NAMES=["宇智波佐助","瓦伦希娜","童志诚","圣君","Saber"]
const ROMAN=["SASUKE   UCHIHA","VALENCINA","TONG   ZHICHENG","SHENGJUN","ARTORIA   PENDRAGON"]
const ULT=["天穹崩解","刀剑乱舞","万管归宗","硫酸倾覆","圣剑连斩"]
const PROFILE=["雷印追斩   /   易位突袭","预知眼   /   枪剑连携","捶胸战吼   /   拳尺相接","慢性侵蚀   /   试卷封印","风王结界   /   真名解放"]
var hero:int
var art:Texture2D
var last:Texture2D
var ticks:=0
var id:=0
var age:=0
var chapter:=""
var color:Color
var input:Array=[]
var is_saber:=false
var code:=""
var tip:=""
var ended:=false
var progress:=0.0
var best:=0

func init(i:int):
	hero=i
	color=ACCENTS[i]
	art=load("res://art/dossiers/%d.png"%i)
	last=load("res://art/dossiers/5.png") if i==4 else art
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func word(s:String,x:float,y:float,size:int,c:=IVORY,center:=false,width:=1600.0,eng:=false):
	var font:Font=ThemeDB.fallback_font if eng else FONT
	var length:=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var fs:=mini(size,floori(size*width/maxf(1,length)))
	var pos:=Vector2(x-(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x*0.5 if center else 0.0),y)
	draw_string(font,pos+Vector2(2,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("00000088"))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,c)

func slab(x:float,y:float,w:float,h:float,k:float,c:Color):
	draw_colored_polygon(PackedVector2Array([Vector2(x+k,y),Vector2(x+w+k,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)

func vignette():
	draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(1350,0),Vector2(910,1080),Vector2(0,1080)]),PackedColorArray([Color("030912ec"),Color("050d1800"),Color("050c1600"),Color("03060bf5")]))
	draw_polygon(PackedVector2Array([Vector2(0,540),Vector2(1920,540),Vector2(1920,1080),Vector2(0,1080)]),PackedColorArray([Color("05091000"),Color("05091000"),Color("03071191"),Color("030711f9")]))

func cover(fin:bool):
	var t:=ticks-3480 if fin else ticks
	var dx:=pow(1-clampf(t/23.0,0,1),3)
	var stretch:=1.075+0.07*t/120.0
	draw_texture_rect(last if fin else art,Rect2(960-960*stretch+57,460-460*stretch,1920*stretch,1080*stretch),false)
	vignette()
	if fin: draw_rect(Rect2(0,0,1920,1080),Color("070a1335"))
	var x:=108-184*dx
	draw_rect(Rect2(0,0,1920,38),INK)
	draw_rect(Rect2(0,1042,1920,38),INK)
	word("THE ANGER OF ZHICHENG",109,116,25,IVORY,false,600,true)
	slab(x,542,84,38,8,color)
	word("%02d"%(hero+1),x+45,572,26,INK,true,70,true)
	word("终  结  技" if fin else "角 色 演 示",x+113,572,29,color)
	word(ULT[hero] if fin else NAMES[hero],x-5,747,142,IVORY,false,840)
	draw_rect(Rect2(x,788,565,2),color)
	word(ROMAN[hero],x,841,31,color,false,680,true)
	word(NAMES[hero]+"     /     K.O." if fin else PROFILE[hero],x,924,42,IVORY,false,800)
	for n in 41:
		var k:=fposmod(t*0.004+n*0.631,1)
		var position2:=Vector2(1970*k,985-fposmod(n*235+t*1.57,918))
		draw_line(position2,position2+Vector2(8+n%6,-4),Color(color,0.64*sin(k*PI)),2,true)
	if t<10: draw_rect(Rect2(0,0,1920,1080),Color(1,0.94,0.78,0.44*(1-t/10.0)))
	if fin and t>94: draw_rect(Rect2(0,0,1920,1080),Color(0,0,0,smoothstep(94,118,t)))

func _draw():
	if ticks<120 or ticks>=3480:
		cover(ticks>=3480)
		return
	var a:=Color("ffda86") if is_saber else color
	# Replace the round timer and pause hints in the recording. Keep both health, guard and power displays.
	slab(784,14,338,157,14,INK)
	slab(801,16,312,3,2,a)
	word("招 式    %02d   /   12"%(id+1),960,57,22,a,true,297)
	word(chapter,960,109,33,IVORY,true,287)
	for i in 12:
		slab(821+i*23,141,19,5,2,a if i<=id else Color("35404a"))
	slab(811,961,280,98,11,INK)
	if not input.is_empty():
		var left:=maxi(0,input.size()-3)
		var n:=input.size()-left
		for j in n:
			var current:bool=j==n-1
			var x:=960+83*(j-(n-1)*0.5)
			slab(x-38,980,72,43,5,a if current else Color("293744"))
			word(input[left+j],x,1012,26,INK if current else IVORY,true,65)
		word("P1   /   按键",960,1049,17,a,true,205)
	else:
		word("P1",960,1004,21,a,true)
		word(NAMES[hero],960,1037,26,IVORY,true,255)
	if not tip.is_empty() and age<137:
		var opacity:=1.0-smoothstep(118,137,age)
		var w:=FONT.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+76
		slab(960-w*0.5,182,w,46,9,Color(INK,0.9*opacity))
		word(tip,960,214,24,Color(a,opacity),true,680)
	draw_rect(Rect2(0,1073,1920*progress,7),a)
	if age<9:
		var p:=smoothstep(0.0,9.0,age)
		slab(1920*p-2420,0,2190,1080,248,INK)
		slab(1920*p-219,0,14,1080,248,a)
