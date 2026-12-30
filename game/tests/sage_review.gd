extends SceneTree

class Plates extends Node2D:
	const Art=preload("res://ui/sage_art.gd")
	var block:=0
	func _draw()->void:
		draw_rect(Rect2(0,0,1920,1080),Color("172638"))
		for n in 7:
			var idx=7*block+n
			var x:=240+480*(n%4)+240*(n/4)
			var y:=477+531*(n/4)
			draw_line(Vector2(x-200,y+5),Vector2(x+200,y+5),Color("45617b"))
			Art.draw(self,idx,Vector2(x,y),0.85,1,Color.WHITE)
			draw_string(ThemeDB.fallback_font,Vector2(x-8,y+35),str(idx),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)

func _initialize()->void: call_deferred("show_poses")

func show_poses()->void:
	var page:=Plates.new()
	root.add_child(page)
	var folder:=ProjectSettings.globalize_path("res://../.tools/sage/")
	DirAccess.make_dir_recursive_absolute(folder)
	for i in 4:
		page.block=i
		page.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"poses%d.png"%i)
	quit()
