extends SceneTree
const Actors=preload("res://data/actors.gd")
const Registry=preload("res://characters/registry.gd")
const DEST="res://../preview/motion-03/"
const ROOT=Vector2(764,910)
const SIDE=Vector2i(1528,1320)

class Pose:
	extends Node2D
	var pack:Dictionary
	var id:=-1
	var face:=-1
	var group:=""
	var numbers:=[]
	var tags:=[]
	func _draw():
		if id>=0:
			Actors.draw_actor(self,pack,id,ROOT,1,face)
			return
		for j in numbers.size():
			var x:=180+360*(j%5)
			var y:=218+278*(j/5)
			draw_rect(Rect2(x-179,y-216,358,275),Color("36343e") if j%2 else Color("272832"))
			draw_line(Vector2(x-120,y),Vector2(x+120,y),Color("837976"),1)
			Actors.draw_actor(self,pack,numbers[j],Vector2(x,y),0.274,-1)
			draw_string(ThemeDB.fallback_font,Vector2(x-147,y+43),tags[j],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("edc18b"))
func _initialize(): call_deferred("run")

func run():
	var target:=SubViewport.new()
	target.transparent_bg=true
	target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(target)
	var art=Pose.new()
	target.add_child(art)
	var failures:=0
	var checks:=0
	for pack in Registry.build():
		if OS.get_cmdline_user_args().has("tong") and pack.trait!="roar": continue
		art.pack=pack
		art.numbers=[]
		art.tags=[]
		var ink:bool=pack.trait in ["saber","shengjun"]
		var path_root:String="res://../preview/motion-06/" if ink else ("res://../preview/motion-05/" if pack.has("atlas") else DEST)
		var dir:=ProjectSettings.globalize_path(path_root+pack.id+"/")
		var skip:=0 if pack.has("atlas") or ink else 18
		if not skip:
			for j in 18:
				art.numbers.append(j)
				art.tags.append("base  %02d"%(j+1))
		DirAccess.make_dir_recursive_absolute(dir)
		for key in pack.sequences:
			for j in pack.sequences[key].size():
				art.numbers.append(pack.sequences[key][j])
				art.tags.append("%s  %02d"%[key,j+1])
		print(pack.title," ",art.numbers.size()," frames ",pack.sequences.keys())
		for start in range(0,art.numbers.size(),25):
			var numbers=art.numbers
			var tags=art.tags
			art.id=-1
			art.numbers=numbers.slice(start,start+25)
			art.tags=tags.slice(start,start+25)
			target.size=Vector2i(1800,278*ceili(art.numbers.size()/5.0))
			art.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var out=target.get_texture().get_image()
			if out.save_png(dir+"page%d.png"%(1+start/25))!=OK: failures+=1
			art.numbers=numbers
			art.tags=tags
		target.size=SIDE
		var hashes:={}
		for i in skip+art.numbers.size():
			art.id=i
			var left:Image
			for face in [-1,1]:
				art.face=face
				art.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				var pix=target.get_texture().get_image()
				var bounds=pix.get_used_rect()
				if not bounds.has_area() or bounds.position.x==0 or bounds.position.y==0 or bounds.end.x>=SIDE.x or bounds.end.y>=SIDE.y:
					push_error("%s %d bounds %s"%[pack.id,i,bounds])
					failures+=1
				if face<0:
					left=pix
					var code=hash(pix.get_data())
					if hashes.has(code):
						push_error("Duplicate %s %d %d"%[pack.id,i,hashes[code]])
						failures+=1
					hashes[code]=i
					if i>=skip:
						var path=dir+art.tags[i-skip].replace("  ","_")+".png"
						if pix.save_png(path)!=OK: failures+=1
				else:
					# Compare displayed alpha at corresponding positions, independent of metadata.
					var diff:=0.0
					var sum:=0.0
					for y in range(4,SIDE.y,7):
						for x in range(4,SIDE.x,7):
							var a=left.get_pixel(x,y).a
							var b=pix.get_pixel(SIDE.x-x-1,y).a
							sum+=a
							diff+=absf(a-b)
					if sum<8 or diff/sum>0.02:
						push_error("%s %d reflected error %f"%[pack.id,i,diff/maxf(sum,1)])
						failures+=1
					checks+=1
	print("Mirror pairs ",checks," failures ",failures)
	quit(mini(1,failures))
