extends SceneTree
# Verify all timelines, sole pins and sprite extents. With a renderer available,
# also verify every frame and its reflected counterpart on the same viewport.
const Actors=preload("res://data/actors.gd")
const Motion=preload("res://ui/fighter_motion.gd")
const Registry=preload("res://characters/registry.gd")
const Face=preload("res://fonts/NotoSerifSC-Bold.ttf")
const SIDE=Vector2i(1440,668)
const LINEUP=Vector2i(3160,1510)
const CELL=Vector2i(450,390)
class Contact:
	extends Node2D
	var pack:Dictionary
	var form:=false
	func _draw():
		for i in 90:
			var row:=i/9
			var col:=i%9
			var corner:=Vector2(col*CELL.x,row*CELL.y)
			var pin:=corner+Vector2(220,296)
			draw_rect(Rect2(corner,CELL),Color("323849") if (row+col)%2 else Color("262833"))
			draw_line(pin+Vector2(-209,0),pin+Vector2(220,0),Color("877665"),1.5)
			draw_line(pin+Vector2(-209,-170),pin+Vector2(220,-170),Color("505868"),1)
			draw_string(Face,corner+Vector2(20,43),"%02d"%i,HORIZONTAL_ALIGNMENT_LEFT,74,28,pack.accent)
			Actors.draw_actor(self,pack,i,pin,0.36,1,Color.WHITE,form)

class Lineup:
	extends Node2D
	var roster:=Registry.build()
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,LINEUP),Color("151722"))
		draw_string(Face,Vector2(64,67),"战斗动作    /    同一镜头下的角色比例",HORIZONTAL_ALIGNMENT_LEFT,-1,36,Color("f6e6c6"))
		draw_string(Face,Vector2(2100,65),"待机    ·    特殊技能    ·    大招",HORIZONTAL_ALIGNMENT_RIGHT,990,26,Color("bea681"))
		for col in 6:
			var pack:Dictionary=roster[mini(4,col)]
			var x:=52+510*col
			var accent:Color=pack.accent
			var title:String=pack.title if col!=5 else "Saber   /   真名解放"
			draw_rect(Rect2(x,105,502,3),accent)
			draw_string(Face,Vector2(x,160),title,HORIZONTAL_ALIGNMENT_CENTER,502,31,accent)
			for row in 3:
				var y:=492+465*row
				var height:=303 if row==0 else 399
				draw_rect(Rect2(x,y-height,502,height+45),Color("333746") if (row+col)%2 else Color("282c39"))
				for ratio in [0.0,0.5,1.0]:
					var guide:float=y-472*Actors.FIGHT_SCALE*ratio
					draw_line(Vector2(x+2,guide),Vector2(x+500,guide),Color(accent,0.31 if ratio!=0.5 else 0.11),1.2)
				var cel:int=pack.sequences.idle[0]
				var caption:="待机"
				var center:=x+248
				if row:
					var act:=19 if row==1 else 21
					var frame:Dictionary={"act":act,"connected":true,"blocked":false,"age":pack.moves[act].start,"barrage":col==5,"ground":true}
					if act==21 and col==0: frame.age-=5
					if act==19 and col==1: frame.age-=4
					if act==21 and col==5: frame.age+=10
					cel=Motion.attack(frame,pack)
					if act==21 and col==1: cel=Motion.dance_cel(pack,42)
					if act==21 and col==3: cel=Motion.Fresh.acid(104)
					caption=pack.moves[act].name if act==19 or col!=5 else pack.awakened.name
					if col==1: center=x+210
					if col>3 and (act==19 or col==5): center=x+187
				Actors.draw_actor(self,pack,cel,Vector2(center,y),Actors.FIGHT_SCALE,1,Color.WHITE,col==5 or (col==4 and row==2))
				draw_string(Face,Vector2(x,y+32),caption,HORIZONTAL_ALIGNMENT_CENTER,502,21,Color("efdfcd"))

class Pair:
	extends Node2D
	var pack:Dictionary
	var form:=false
	var cel:=0
	func _draw():
		for d in [1,-1]:
			Actors.draw_actor(self,pack,cel,Vector2(720-360*d,456),0.5,d,Color.WHITE,form)

func _initialize(): call_deferred("run")
func run():
	var packs:=Registry.build()
	var target:=SubViewport.new()
	target.transparent_bg=true
	target.size=SIDE
	target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(target)
	var pair:=Pair.new()
	target.add_child(pair)
	var render:=DisplayServer.get_name()!="headless"
	var count:=0
	var ticks:=0
	for form in 3:
		var table:Array=Actors.Ink.TABLE[form]
		var pack:Dictionary=packs[3 if form==0 else 4]
		pair.pack=pack
		pair.form=form==2
		assert(table.size()==pack.cels.size()+18)
		for key in pack.sequences:
			assert(Motion.LABELS.has(key))
			for number in pack.sequences[key]:
				assert(pack.cels[number-18]==number)
		for i in pack.moves.size():
			var move:Dictionary=pack.moves[i]
			for t in move.start+move.active+move.end+(40 if i==21 and form==2 else 0):
				var frame:=Motion.attack({"act":i,"age":t,"barrage":form==2},pack)
				assert(frame>=0 and frame<table.size())
				ticks+=1
		var seen:={}
		for i in table.size():
			count+=1
			var art:Array=table[i]
			var texture:Texture2D=art[0]
			var src:Rect2=art[1]
			var anchor:Vector2=art[2]
			assert(Rect2(Vector2.ZERO,texture.get_size()).encloses(src),"Bounds %s %d %s vs %s"%[pack.id,i,src,texture.get_size()])
			assert(anchor.y>0 and anchor.y<=src.size.y-5,"Missing sole pin %s %d"%[pack.id,i])
			if i==0:
				var height:float=(anchor.y-5)*art[3]
				assert(absf(height-(523.0 if form==0 else 463.0))<5.0,"Idle mismatch %s %f"%[pack.id,height])
			if not render: continue
			pair.cel=i
			pair.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var img:=target.get_texture().get_image()
			var bounds:=img.get_used_rect()
			assert(bounds.has_area() and bounds.position.y>1 and bounds.end.y<SIDE.y-1)
			assert(bounds.position.x>0 and bounds.end.x<SIDE.x)
			# Look for the actual foot contact rather than the extreme tip
			# of a sword, loose cape, or airborne particle under the soles.
			var contact:=false
			for y in range(453,459):
				for x in range(bounds.position.x,720):
					if img.get_pixel(x,y).a>0.35:
						contact=true
						break
				if contact: break
			assert(contact,"No sole contact on %s %d"%[pack.id,i])
			var signature:=hash(img.get_data())
			assert(not seen.has(signature),"Duplicate frame %d"%i)
			seen[signature]=true
			var diff:=0.0
			var sum:=0.0
			for y in range(bounds.position.y,bounds.end.y,5):
				for x in range(bounds.position.x,720,5):
					var a:=img.get_pixel(x,y).a
					var b:=img.get_pixel(1439-x,y).a
					sum+=a
					diff+=absf(a-b)
			assert(sum>50 and diff/sum<0.03,"Mirror mismatch %s %d"%[pack.id,i])
		print(pack.id," transformed=",pair.form," poses=",table.size())
	if render:
		pair.hide()
		var qa:=ProjectSettings.globalize_path("res://../builds/qa/")
		DirAccess.make_dir_recursive_absolute(qa)
		target.size=Vector2i(CELL.x*9,CELL.y*10)
		var contact:=Contact.new()
		target.add_child(contact)
		for variant in 3:
			contact.pack=packs[3 if variant==0 else 4]
			contact.form=variant==2
			contact.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var file:String=["shengjun","saber","saber_crown"][variant]+"-combat.png"
			var result:=target.get_texture().get_image().save_png(qa+file)
			assert(result==OK)
		contact.hide()
		target.size=LINEUP
		target.add_child(Lineup.new())
		await process_frame
		await RenderingServer.frame_post_draw
		var path:=ProjectSettings.globalize_path("res://../builds/qa/ink_lineup.png")
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var err:=target.get_texture().get_image().save_png(path)
		assert(err==OK)
	print("Ink tests OK, poses=",count," move ticks=",ticks," mirror pairs=",count if render else 0)
	quit(0)
