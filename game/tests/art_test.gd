extends SceneTree

const Actors = preload("res://data/actors.gd")
const Registry = preload("res://characters/registry.gd")
const DEST = "res://../preview/fighters/"
# Include the whole reach of the upright holy sword and the teacher's pointer.
const ROOT = Vector2(724,840)
const SINGLE = Vector2i(1448,1250)
const ATLAS = Vector2i(2520,990)
const LABELS = ["idle","prepare","guard","fire","recover","reset","run","stride","jump","hit","launch","sweep","draw","slash","backhand","thrust","dive","finish"]

class Pose:
	extends Node2D
	var pack: Dictionary
	var cel := -1
	var side := 1
	func _draw() -> void:
		if cel >= 0:
			Actors.draw_actor(self,pack,cel,ROOT,1.0,side)
			return
		draw_rect(Rect2(Vector2.ZERO,ATLAS),Color("21262a"))
		for i in LABELS.size():
			var x := 210 + (i%6)*420
			var y := 284 + (i/6)*330
			var t: Color = Color("e4ded2") if i%2 else Color("f1ecdf")
			draw_rect(Rect2(x-208,y-280,416,322),t)
			draw_line(Vector2(x-180,y+1),Vector2(x+180,y+1),Color("b0a28a"),1)
			Actors.draw_actor(self,pack,i,Vector2(x,y),0.32 if pack.trait in ["saber","shengjun"] else 0.39,side)
			draw_string(ThemeDB.fallback_font,Vector2(x-168,y+29),"%02d  %s"%[i,LABELS[i]],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("3b332c"))

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Use an active renderer for atlas verification")
		quit(2)
		return
	var packs := Registry.build()
	var target := SubViewport.new()
	target.transparent_bg=true
	target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(target)
	var pose := Pose.new()
	target.add_child(pose)
	for profile in packs:
		pose.pack=profile
		pose.side=profile.original_axis
		var dir := ProjectSettings.globalize_path(DEST+str(profile.id)+"/")
		DirAccess.make_dir_recursive_absolute(dir)
		for i in range(-1,LABELS.size()):
			target.size=ATLAS if i==-1 else SINGLE
			pose.cel=i
			pose.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var image := target.get_texture().get_image()
			var name := "atlas" if i==-1 else "%02d_%s"%[i,LABELS[i]]
			if image.save_png(dir+name+".png") != OK:
				push_error("Save failed "+name)
				quit(2)
				return
			if i>=0:
				var pix := image.get_data()
				var min_x:=SINGLE.x
				var max_x:=0
				var min_y:=SINGLE.y
				var max_y:=0
				for a in range(3,pix.size(),4):
					if pix[a]<64: continue
					var x := (a/4)%SINGLE.x
					var y := a/(4*SINGLE.x)
					min_x=mini(min_x,x)
					max_x=maxi(max_x,x)
					min_y=mini(min_y,y)
					max_y=maxi(max_y,y)
				print("%s %-16s  x%4d-%4d y%4d-%4d"%[profile.id,name,min_x,max_x,min_y,max_y])
				# A blade can sweep below the floor. The foot contact must
				# still intersect the fighter's sole pin.
				var foot:bool=abs(max_y-ROOT.y)<=10
				if profile.trait in ["saber","shengjun"]:
					for y in range(int(ROOT.y)-5,int(ROOT.y)+6):
						for x in range(int(ROOT.x)-320,int(ROOT.x)+320):
							if pix[4*(y*SINGLE.x+x)+3]>120:
								foot=true
								break
						if foot: break
				if min_x<=0 or min_y<=0 or max_x>=SINGLE.x-1 or max_y>=SINGLE.y-1 or not foot:
					push_error("Bounds check failed "+name)
					quit(2)
					return
	print("PASS: all frames exported. Root ",ROOT,", extent ",SINGLE)
	quit(0)
