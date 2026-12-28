extends SceneTree
# Contact sheets drawn by the combat renderer, including the two sword states.
const Actors=preload("res://data/actors.gd")
const Registry=preload("res://characters/registry.gd")
const FONT=preload("res://fonts/NotoSerifSC-Bold.ttf")
const TITLES=["圣君","Saber","Saber · 真名解放"]
const CELL=Vector2i(444,352)
const SIZE=Vector2i(3996,3620)
class Contact:
	extends Node2D
	var form:int
	var roster=Registry.build()
	func _draw():
		var f=roster[3 if form==0 else 4]
		var tint:Color=f.accent
		draw_rect(Rect2(Vector2.ZERO,SIZE),Color("0f151f"))
		draw_string(FONT,Vector2(45,68),TITLES[form],HORIZONTAL_ALIGNMENT_LEFT,-1,48,Color("f6ecd6"))
		draw_string(FONT,Vector2(2500,64),"战斗动作分解     /     90    FRAMES      ·      0.6.0",HORIZONTAL_ALIGNMENT_RIGHT,1450,28,tint)
		for i in 90:
			var origin:=Vector2((i%9)*CELL.x,100+(i/9)*CELL.y)
			draw_rect(Rect2(origin+Vector2.ONE,Vector2(CELL)-Vector2(2,2)),Color("293240") if (i%9+i/9)%2 else Color("212935"))
			draw_line(origin+Vector2(18,283),origin+Vector2(426,283),Color(tint,0.2),1,true)
			draw_string(FONT,origin+Vector2(18,36),"%02d"%i,HORIZONTAL_ALIGNMENT_LEFT,-1,19,tint)
			Actors.draw_actor(self,f,i,origin+Vector2(222,283),0.355,1,Color.WHITE,form==2)

func _initialize(): call_deferred("capture")
func capture():
	var stage:=SubViewport.new()
	stage.size=SIZE
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var sheet:=Contact.new()
	stage.add_child(sheet)
	var out:=ProjectSettings.globalize_path("res://../preview/v0.6.0/动作/")
	DirAccess.make_dir_recursive_absolute(out)
	for i in 3:
		sheet.form=i
		sheet.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var err:=stage.get_texture().get_image().save_png(out+TITLES[i]+"-90.png")
		if err!=OK:
			push_error("Cannot save contact sheet")
			quit(1)
			return
	print("Contact sheets rendered")
	quit()
