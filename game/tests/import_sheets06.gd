extends SceneTree
# Offline importer for complete transparent drawings. No articulated body parts.
# -- <source directory> [preview] or -- <single PNG> [columns] [rows]
const OUT="res://art/motions/"
const Blade=preload("res://ui/saber_blade.gd")
const DIRS=["shengjun","saber","saber_crown"]
const SIDE=2048
const PAD=5
const ALPHA=6
const QA="res://../builds/qa/"
var qa:=ProjectSettings.globalize_path(QA)
var warnings:=0
var cols:=3
var rows:=3

func issue(text:String):
	warnings+=1
	push_warning(text)

# Connected horizontal runs. The union includes diagonal neighbours, so an
# angled sword crossing an imaginary grid line stays with its owner's body.
func root_of(parent:Array,id:int)->int:
	while parent[id]!=id:
		parent[id]=parent[parent[id]]
		id=parent[id]
	return id

func components(pic:Image,limit:int=ALPHA)->Array:
	var w:=pic.get_width()
	var h:=pic.get_height()
	var data:=pic.get_data()
	var runs:=[]
	var parents:=[]
	var previous:=[]
	for y in h:
		var line:=[]
		var x:=0
		var k:=0
		var offset:=y*w*4+3
		while x<w:
			while x<w and data[offset+x*4]<limit: x+=1
			if x==w: break
			var start:=x
			while x<w and data[offset+x*4]>=limit: x+=1
			while k<previous.size() and previous[k][1]<start: k+=1
			var i:=k
			var id:=-1
			while i<previous.size() and previous[i][0]<=x:
				var from:=root_of(parents,previous[i][3])
				if id==-1: id=from
				elif id!=from: parents[from]=id
				i+=1
			if id==-1:
				id=parents.size()
				parents.append(id)
			var r:=[start,x,y,id]
			line.append(r)
			runs.append(r)
		previous=line
	var items:={}
	for r in runs:
		var id:=root_of(parents,r[3])
		var box:=Rect2i(r[0],r[2],r[1]-r[0],1)
		if not items.has(id): items[id]={"box":box,"mass":0,"lines":[],"center":Vector2.ZERO}
		var part:Dictionary=items[id]
		part.box=part.box.merge(box)
		part.mass+=box.size.x
		part.center+=Vector2(box.get_center())*float(box.size.x)
		part.lines.append(r)
	var result:Array=items.values()
	for item in result: item.center/=float(item.mass)
	result.sort_custom(func(a,b): return a.mass>b.mass)
	return result

func index_of(center:Vector2,step:Vector2)->int:
	var pos:=center/step
	return clampi(floori(pos.x),0,cols-1)+cols*clampi(floori(pos.y),0,rows-1)

# A detached ahoge, ornament or a piece of wind has no body pixels to
# connect it to. Use the nearest occupied bounding box with a centre bias.
func collect(groups:Array,pic:Image,strict:bool=false)->Array:
	var step:=Vector2(pic.get_size())/Vector2(cols,rows)
	var anchors:=[]
	anchors.resize(cols*rows)
	var details:=[]
	var cutoff:=step.x*step.y*0.021
	for group in groups:
		var slot:=index_of(group.center,step)
		if not anchors[slot] and group.mass>=cutoff:
			anchors[slot]=group
		elif group.mass>=4:
			details.append(group)
	for i in anchors.size():
		if not anchors[i]:
			if strict: issue("No distinct silhouette in slot %d. Check overlapping drawings."%(i+1))
			return []
		var box:Rect2i=anchors[i].box
		if box.size.x>step.x*1.55 or box.size.y>step.y*1.55:
			if strict: issue("Silhouette %d spans multiple cells: %s"%[i+1,box])
			return []
	for obj in details:
		if obj.mass<8: continue
		var best:=1e10
		var chosen:=-1
		for i in anchors.size():
			var a:Dictionary=anchors[i]
			var box:Rect2i=a.box
			var clamped:Vector2=obj.center.clamp(Vector2(box.position),Vector2(box.end))
			var score:float=((obj.center-clamped)/step).length()+((obj.center-a.center)/step).length()*0.20
			if i!=index_of(obj.center,step): score+=0.12
			if score<best:
				best=score
				chosen=i
		if best>0.44 and obj.mass<cutoff*0.1: continue
		var dst:Dictionary=anchors[chosen]
		dst.lines.append_array(obj.lines)
		dst.box=dst.box.merge(obj.box)
	return anchors

func slice(path:String)->Array:
	var source:=Image.load_from_file(path)
	if not source or source.is_empty():
		issue("Cannot read "+path)
		return []
	source.convert(Image.FORMAT_RGBA8)
	var groups:Array
	var bodies:Array
	for level in [ALPHA,18,40,72]:
		groups=components(source,level)
		bodies=collect(groups,source,level==72)
		if not bodies.is_empty(): break
	print(path.get_file()," size=",source.get_size()," components=",groups.size()," poses=",bodies.size())
	var output:=[]
	for body in bodies:
		var box:Rect2i=body.box
		var tile:=Image.create(box.size.x+2*PAD,box.size.y+2*PAD,false,Image.FORMAT_RGBA8)
		for line in body.lines:
			var rect:=Rect2i(line[0],line[2],line[1]-line[0],1)
			tile.blit_rect(source,rect,rect.position-box.position+Vector2i(PAD,PAD))
		# Derive the pivot from the visible body only. Weapons and loose
		# effects must neither shift the soles nor change facing on reflection.
		var local:Vector2=body.center-Vector2(box.position)+Vector2(PAD,PAD)
		var origin:=Vector2(roundf(local.x),tile.get_height()-PAD)
		output.append({"pic":tile,"origin":origin,"mass":body.mass,"scale":1.0,"flip":1,
			"source":[box.position.x,box.position.y,box.size.x,box.size.y],"file":path.get_file()})
		print("  %02d    %s   pivot %s   mass %d"%[output.size()-1,box,origin,body.mass])
	return output

const DIGITS=["75557","26227","71747","71717","55711","74717","74757","71111","75757","75717"]
func stamp(img:Image,p:Vector2i,index:int):
	var color:=Color("e5cca2")
	for i in [index/10,index%10]:
		for y in 5:
			var bits:=int(DIGITS[i][y])
			for x in 3:
				if bits&(4>>x):
					img.fill_rect(Rect2i(p.x+x*4,p.y+y*4,4,4),color)
		p.x+=16

func proof(tiles:Array,name:String,columns:int,fitted:bool):
	var cell:=Vector2i(408,360)
	var out:=Image.create(cell.x*columns,cell.y*ceili(float(tiles.size())/columns),false,Image.FORMAT_RGBA8)
	out.fill(Color("272935"))
	for n in tiles.size():
		var t:Dictionary=tiles[n]
		var p:=Vector2i((n%columns)*cell.x,(n/columns)*cell.y)
		if (n+n/columns)%2==0: out.fill_rect(Rect2i(p,cell),Color("303948"))
		var pic:Image=t.pic.duplicate()
		var z:float=minf(1.0,minf(388.0/pic.get_width(),328.0/pic.get_height()))
		var anchor:=p+Vector2i(cell.x/2,cell.y-(40 if fitted else 22))
		var x:=roundi(pic.get_width()*z)*0.5
		if fitted:
			z=t.scale*0.48
			x=roundi(t.origin.x*z)
			out.fill_rect(Rect2i(anchor.x-199,anchor.y-227,398,1),Color("6b6f75"))
			out.fill_rect(Rect2i(anchor.x-2,anchor.y-6,4,15),Color("d4b481"))
		out.fill_rect(Rect2i(anchor.x-199,anchor.y,398,1),Color("afa38b"))
		pic.resize(maxi(1,roundi(pic.get_width()*z)),maxi(1,roundi(pic.get_height()*z)),Image.INTERPOLATE_LANCZOS)
		var dest:=anchor-Vector2i(int(x),roundi(t.origin.y*z))
		out.blend_rect(pic,Rect2i(Vector2i.ZERO,pic.get_size()),dest)
		stamp(out,p+Vector2i(12,13),t.get("id",n))
	out.save_png(qa+name+".png")


# Measurements in the source image. Sample a continuous band rather than
# a single pixel, so the tip of a sword or a floor spark is not a toe.
func measure(t:Dictionary):
	var pic:Image=t.pic
	var w:=pic.get_width()
	var h:=pic.get_height()
	var data:=pic.get_data()
	var count:=PackedInt32Array()
	var moment:=PackedInt64Array()
	count.resize(h)
	moment.resize(h)
	var widest:=0
	for y in h:
		var total:=0
		var x_sum:=0
		var row:=w*y*4+3
		for x in w:
			if data[row+4*x]<120: continue
			total+=1
			x_sum+=x
		widest=maxi(widest,total)
		count[y]=total
		moment[y]=x_sum
	var floor_y:=h-PAD
	var crown_y:=PAD
	var shoe_width:=clampi(int(widest*0.018),2,4)
	for y in range(h-PAD-1,h/2,-1):
		if count[y]>=shoe_width and count[y-1]>=shoe_width:
			floor_y=y+1
			break
	var minimum:=clampi(int(widest*0.24),15,58)
	for y in range(PAD,h/2):
		if count[y]>=minimum and count[y+1]>=minimum:
			crown_y=y
			break
	var body:=float(floor_y-crown_y)
	var x_moment:=0.0
	var area:=0.0
	for y in range(roundi(crown_y+0.43*body),floor_y):
		var weight:=1.4 if y>=floor_y-body*0.17 else 1.0
		x_moment+=moment[y]*weight
		area+=count[y]*weight
	t.origin=Vector2(roundf(lerpf(t.origin.x,x_moment/maxf(1,area),0.78)),floor_y)
	t.height=body
	t.upper=crown_y
	t.width=widest

# Whole-body calibration only. A record's fields are target body height
# (excluding raised weapons), horizontal pivot as a fraction, vertical pivot
# offset in source pixels, and facing relative to the rest of the page.
const HEIGHTS={
	"1_9":[440,437,434,352,361,357,380,403,438],
	"2_8":[433,389,421,424,413,393,357,364,423],
	"2_9":[434,428,430,361,359,363,402,370,438],
	"1_7":[305,301,375,419,412,410,451,408,385],
	"1_8":[444,420,420,415,421,411,353,385,433],
	"2_7":[297,299,343,424,379,408,447,415,462],
	"2_6":[430,385,364,412,375,366,421,419,346],
	"2_5":[415,414,404,206,310,410,424,394,429],
	"1_5":[409,403,365,201,310,423,414,393,433],
	"1_6":[446,407,375,414,370,421,430,407,352],
	"2_4":[300,370,409,350,382,391,357,287,434],
	"1_4":[300,382,436,331,379,355,358,276,434],
	"0_8":[500,488,487,486,490,467,423,417,496],
	"0_9":[493,491,496,486,475,438,423,465,497],
	"2_3":[320,344,335,347,348,363,365,365,388],
	"0_7":[419,357,423,359,428,441,463,409,335],
	"1_3":[337,347,332,350,357,377,338,374,384],
	"1_2":[445,430,435,439,428,369,285,359,398],
	"0_6":[450,421,408,436,408,439,406,409,348],
	"0_2":[510,505,508,495,503,491,438,433,431],
	"0_4":[345,395,450,377,406,405,416,312,480],
	"0_5":[435,412,348,209,335,437,443,408,445],
	"2_1":[351,392,290,396,349,370,368,350,343],
	"2_2":[438,434,436,431,420,374,305,349,399],
	"0_3":[385,414,419,416,423,426,423,428,432],
	"1_1":[378,394,277,391,352,405,368,350,339],
	"0_1":[409,428,302,440,382,399,463,326,323],
	"0_0":[513,442,375,450,440,500,377,442,338],
	"1_0":[446,425,381,356,346,442,352,412,363],
	"2_0":[435,410,359,380,349,423,348,383,348],
}
const ADJUST={}
func fit(tiles:Array,who:int):
	for n in tiles.size():
		var t:Dictionary=tiles[n]
		measure(t)
		var id:int=t.id
		var key:="%d_%d"%[who,id/9]
		var manual:Array=ADJUST.get("%d:%d"%[who,id],[])
		var targets:Array=HEIGHTS.get(key,[])
		var goal:float=(523.0 if who==0 else 463.0) if targets.is_empty() else targets[id%9]
		if not manual.is_empty() and manual[0]>0: goal=manual[0]
		if manual.size()>1 and manual[1]>0: t.origin.x=roundf(t.pic.get_width()*manual[1])
		if who!=0:
			Blade.erase(t.pic,who,id,t.source,PAD)
			# Preserve the scale derived from the original drawing, but pin
			# the body to its own floor if the source blade hung lower.
			var image:Image=t.pic
			var width:=image.get_width()
			var pixels:=image.get_data()
			for y in range(int(t.origin.y)-1,image.get_height()/2,-1):
				var solid:=0
				for x in width:
					if pixels[4*(y*width+x)+3]>=120: solid+=1
				if solid>=4:
					t.origin.y=y+1
					break
		if manual.size()>2: t.origin.y=t.pic.get_height()-PAD+manual[2]
		if manual.size()>3 and manual[3]<0:
			t.pic.flip_x()
			t.origin.x=t.pic.get_width()-t.origin.x
			t.flip=-1
		t.scale=goal/maxf(1.0,t.height)
		print("%d:%03d  h=%d   zoom=%.3f   axis %s   ink %s"%[who,id,t.height,t.scale,t.origin,t.pic.get_size()])

func atlas(tiles:Array,who:int)->String:
	var folder:String=OUT+DIRS[who]+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var sheet:=Image.create(SIDE,SIDE,false,Image.FORMAT_RGBA8)
	var sheet_id:=0
	var x:=0
	var y:=0
	var h:=0
	var code:="[\n"
	for tile in tiles:
		var pic:Image=tile.pic
		var used:=Rect2i(Vector2i.ZERO,pic.get_size())
		assert(used.size.x<=SIDE and used.size.y<=SIDE)
		if x+used.size.x>SIDE:
			x=0
			y+=h
			h=0
		if y+used.size.y>SIDE:
			var err:=sheet.get_region(Rect2i(0,0,SIDE,y+h)).save_png(folder+str(sheet_id)+".png")
			assert(err==OK)
			sheet.fill(Color.TRANSPARENT)
			sheet_id+=1
			x=0
			y=0
			h=0
		sheet.blit_rect(pic,used,Vector2i(x,y))
		var pin:Vector2=tile.origin
		code+='[preload("%s"),Rect2(%d,%d,%d,%d),Vector2(%.1f,%.1f),%.8f,Vector4(%d,%d,%d,%d)],\n'%[folder+str(sheet_id)+".png",x,y,used.size.x,used.size.y,pin.x,pin.y,tile.scale,tile.source[0],tile.source[1],PAD,tile.flip]
		x+=used.size.x
		h=maxi(h,used.size.y)
	var err:=sheet.get_region(Rect2i(0,0,SIDE,y+h)).save_png(folder+str(sheet_id)+".png")
	assert(err==OK)
	print(DIRS[who],": ",tiles.size()," complete drawings on ",sheet_id+1," pages")
	return code+"],\n"

func _initialize():
	DirAccess.make_dir_recursive_absolute(qa)
	var args:=OS.get_cmdline_user_args()
	var path:=ProjectSettings.globalize_path("res://tests/sheets06")
	if not args.is_empty() and args[0]!="preview": path=args[0]
	if path.ends_with(".png"):
		if args.size()>=3:
			cols=int(args[1])
			rows=int(args[2])
		var poses:=slice(path)
		if not poses.is_empty():
			proof(poses,"source_"+path.get_file().get_basename(),cols,false)
			var measurements:=[]
			for pose in poses:
				measure(pose)
				measurements.append([pose.height,pose.pic.get_width()-2*PAD,pose.pic.get_height()-2*PAD,pose.mass,pose.origin.x,pose.pic.get_height()-PAD-pose.origin.y])
			print("Metrics ",JSON.stringify(measurements))
		quit(1 if warnings else 0)
		return
	var pages:=[]
	var metadata:={}
	var preview:=args.has("preview")
	for who in 3:
		var tiles:=[]
		for num in 32:
			var source:=path.path_join("%d_%d.png"%[who,num])
			if not FileAccess.file_exists(source): continue
			var sheet:=slice(source)
			if sheet.is_empty(): continue
			if tiles.size()!=num*9 and not preview: issue("Missing earlier drawings for "+source)
			for i in sheet.size(): sheet[i].id=num*9+i
			tiles.append_array(sheet)
		if not tiles.is_empty():
			fit(tiles,who)
			for tile in tiles:
				metadata["%d:%d"%[who,tile.id]]={"file":tile.file,"source":tile.source,
					"pivot":[tile.origin.x,tile.origin.y],"scale":tile.scale,"padding":PAD,"flip":tile.flip}
			proof(tiles,DIRS[who]+"-poses",9,true)
		pages.append(tiles)
		if not preview and tiles.is_empty(): issue("Missing sheets for "+DIRS[who])
	var manifest:=FileAccess.open(qa+"ink_map.json",FileAccess.WRITE)
	manifest.store_string(JSON.stringify(metadata,"  "))
	manifest.close()
	if not preview and not warnings:
		var code:="# Generated by tests/import_sheets06.gd. Complete drawings and sole pivots.\nextends RefCounted\nconst TABLE=[\n"
		for who in 3: code+=atlas(pages[who],who)
		var output:=FileAccess.open("res://characters/ink_atlas.gd",FileAccess.WRITE)
		output.store_string(code+"]\n")
		output.close()
	quit(1 if warnings else 0)

