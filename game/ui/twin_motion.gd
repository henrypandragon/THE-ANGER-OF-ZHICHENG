extends RefCounted
const Sheets=preload("res://characters/twin_atlas.gd")
const ROWS=[20,24,28,32,40,44,36,24,48,48,52,52,56,60,64,68,72,72,76,80,32,88,36,56]
const GROUPS=["base","受击","连击","突进","空中","破防","常规技","追击","异变","双生"]

static func draw(surface:CanvasItem,cel:int,at:Vector2,zoom:float,face:int,tint:Color,dragon:bool)->void:
	# Sheet 10 holds the eight high-resolution summon drawings. Human 100–107
	# access the attack drawings at the beginning of the final combat sheet.
	cel=clampi(cel,0,99 if dragon else 115)
	var summon:=not dragon and cel>=80 and cel<88
	var rush:=cel>=108
	var index:=cel-108 if rush else (cel-20 if cel>=100 else cel)
	var sheet=Sheets.ATLAS[11 if rush else (10 if summon else index/20+(5 if dragon else 0))]
	var b=sheet[1][index%20]
	var scale_factor:=1.87
	if dragon:
		scale_factor=2.05
		if cel>=80 and cel<88: scale_factor*=1.35
	elif rush: scale_factor=1.25
	elif summon: scale_factor=1.13
	elif cel<20: scale_factor=1.67 if cel<4 else 1.80
	var z:=zoom*scale_factor
	var anchor:int=b[4]
	var rect:=Rect2(at-Vector2(anchor if face>0 else b[2]-anchor,b[3])*z,Vector2(b[2],b[3])*z)
	if not dragon and Sheets.SEAMS.has(cel):
		draw_interleaved(surface,sheet[0],b,Sheets.SEAMS[cel],rect.position,z,face,tint)
		return
	rect.size.x*=face
	surface.draw_texture_rect_region(sheet[0],rect,Rect2(b[0],b[1],b[2],b[3]),tint,false,true)

static func draw_interleaved(surface:CanvasItem,texture:Texture2D,b:Array,seam:Array,origin:Vector2,z:float,face:int,tint:Color)->void:
	for row in 2:
		var y:int=b[1] if row==0 else seam[0]
		var bottom:int=seam[0] if row==0 else b[1]+b[3]
		var spans:Array=seam[1+row]
		if spans.is_empty(): spans=[b[0],b[0]+b[2]]
		for j in range(0,spans.size(),2):
			var x:int=spans[j]
			var w:int=spans[j+1]-x
			var dx:int=x-b[0] if face>0 else b[0]+b[2]-x-w
			var src:=Rect2(x,y,w,bottom-y)
			var dst:=Rect2(origin+Vector2(dx,y-b[1])*z,Vector2(w*face,bottom-y)*z)
			surface.draw_texture_rect_region(texture,dst,src,tint,false,true)

static func pose(f:Dictionary,sim)->int:
	if f.down or f.hp<=0: return 15
	if f.stun: return 12 if f.bound else (14 if not f.ground else 12+int(f.stun<14))
	if f.defend or f.window: return 3 if f.parry else 2
	if f.act>=0:
		var m=sim.move_of(f)
		var t:int=f.age
		match m.kind:
			"descent":
				if f.intro_ticks: return 80+mini(3,(sim.Twins.INTRO-f.intro_ticks)/9)
				return 83+mini(t/7,3) if not f.ground else (87 if t<32 else 16)
			"summon","call":
				if t<12: return 80+t/3
				if t<17: return 84
				if t<20: return 85
				return 86 if t<23 else 87
			"ink_cut":
				if t<8: return 108+t/4
				if t<12: return 110 if t<11 else 111
				if t<17: return 112 if t<14 else 113
				return 114 if t<20 else 115
			"specter": return 88+mini(3,t/6)
			"wrath","follow_fist": return 92 if t<9 else (93 if t<15 else (94 if t<23 else 95))
			"twins": return 88+mini(3,t/5) if t<20 else 92+mini(3,(t-20)/4)
		var base:int=ROWS[f.act]
		var impact:=3 if f.act in [1,3,11,15,20] else 2
		if t<m.start: return base+t*impact/m.start
		if t<m.start+m.active: return base+impact
		return base+3 if t<m.start+m.active+8 else 18
	if f.dash: return (76+mini(3,(6-f.dash)/2) if f.dragon else 7)
	if not f.ground: return 9 if f.vy<-10 else (10 if f.vy<7 else 11)
	if f.walk: return [4,5,6,5][sim.frame/4%4]
	return (sim.frame/35)%2
