extends SceneTree
const Clips = preload("res://data/motions.gd")
const Preview = preload("res://ui/preview.gd")
const Scene = preload("res://ui/preview.tscn")
var demo: Preview
var out_dir := ProjectSettings.globalize_path("res://../preview/")
var render := false

class Cell:
	extends Node2D
	var move: int
	var index: int
	func _draw() -> void:
		Clips.pose(self,move,index,Vector2(352,528),1.0)

func _initialize() -> void:
	call_deferred("run")

func snap(file: String) -> void:
	demo.queue_redraw()
	await process_frame
	if render:
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var error := image.save_png(out_dir+file+".png")
		assert(error == OK)

func run() -> void:
	render = DisplayServer.get_name() != "headless"
	demo = Scene.instantiate()
	root.add_child(demo)
	demo.still = true
	await snap("menu")
	for j in 2:
		var clip: Dictionary = Clips.CLIPS[j]
		assert(Clips.SHEETS[j].get_size() == Vector2(1536,1024))
		demo.action(str(j))
		assert(demo.page == Preview.Page.PLAY and demo.playing)
		for index in 6:
			demo.action("c"+str(index))
			assert(not demo.playing)
			assert(Clips.cel_at(j,demo.tick) == index)
			assert(Clips.cel_at(j,Clips.first_tick(j,index+1)-1) == index)
			assert(Geometry2D.triangulate_polygon(Clips.outline(j,index)).size()>0)
			if (j == 0 and index == 3) or (j == 1 and index == 2):
				await snap(clip.id)
		demo.action("flip")
		demo.action("next")
		assert(demo.direction == -1 and demo.tick == 0)
		demo.action("prev")
		assert(Clips.cel_at(j,demo.tick) == 5)
		demo.action("play")
		assert(demo.playing)
		demo.action("switch")
		assert(demo.move != j)
		demo.action("flip")
		demo.action("back")
		assert(demo.page == Preview.Page.MENU)
	demo.action("2")
	assert(demo.page == Preview.Page.SCENE)
	demo.action("back")
	assert(demo.page == Preview.Page.MENU)
	if render:
		var viewport := SubViewport.new()
		viewport.size = Vector2i(800,560)
		viewport.transparent_bg = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)
		var cell := Cell.new()
		viewport.add_child(cell)
		for j in 2:
			var folder := out_dir+"frames/"+str(Clips.CLIPS[j].id)+"/"
			DirAccess.make_dir_recursive_absolute(folder)
			for i in 6:
				cell.move = j
				cell.index = i
				cell.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				var img := viewport.get_texture().get_image()
				var err := img.save_png(folder+"%02d.png"%(i+1))
				assert(err == OK)
				assert(img.get_pixel(0,0).a < 0.02)
	print("PASS: controls, timing, UV polygons, output ",render)
	quit()
