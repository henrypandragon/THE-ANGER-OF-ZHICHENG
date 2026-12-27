extends SceneTree
# Fixed-scale contact sheet. Use normal combat rendering without camera or VFX.
const Registry=preload("res://characters/registry.gd")
const Actors=preload("res://data/actors.gd")
const FACE=preload("res://fonts/NotoSerifSC-Bold.ttf")
const FILE="res://../builds/qa/body_scale.png"
const VIEW=Vector2i(2520,1310)
const LABELS=[
	["待机","出发","前倾跑","斜斩","回斩","收势"],
	["起跳","空劈","交叉斩","受击","落地","防御"],
	["待机","双刃跑","高位起势","立刀","直刺","终击"]]
const FRAMES=[
	[["idle",0],["walk",0],["walk",4],["slash",4],["reverse",3],["",5]],
	[["jump",1],["air",1],["cross",4],["hurt",0],["jump",5],["",2]],
	[["idle",0],["walk",3],["execution",1],["execution",2],["execution",6],["execution",7]]]

class Review:
	extends Node2D
	var actors:=Registry.build()
	func _draw():
		var ink:=Color("ecd8b5")
		var muted:=Color("adb5c2")
		draw_rect(Rect2(Vector2.ZERO,VIEW),Color("10131d"))
		draw_string(FACE,Vector2(58,66),"角色比例核对    /    固定镜头",HORIZONTAL_ALIGNMENT_LEFT,-1,34,ink)
		draw_string(FACE,Vector2(1500,63),"同一绘制倍率     ·     横线标记站姿头顶和脚底     ·     无震屏与残影",HORIZONTAL_ALIGNMENT_RIGHT,958,22,muted)
		for row in 3:
			var actor=actors[0 if row==1 else 1]
			var y:int=[380,748,1196][row]
			var accent:Color=actor.accent
			draw_rect(Rect2(44,y-278,2432,312),Color("343843" if row!=1 else "293848"))
			draw_rect(Rect2(44,y-278,6,312),accent)
			for line in [0,0.5,1]:
				var line_y:float=y-472*Actors.FIGHT_SCALE*line
				draw_line(Vector2(60,line_y),Vector2(2460,line_y),Color(accent,0.14 if line==0.5 else 0.44),1.4)
			for slot in 6:
				var cell=FRAMES[row][slot]
				var number:int=actor.sequences[cell[0]][cell[1]] if cell[0]!="" else cell[1]
				var x:int=[225,580,963,1370,1835,2256][slot] if row==2 else 260+slot*400
				var tag:String=LABELS[row][slot]
				Actors.draw_actor(self,actor,number,Vector2(x,y),Actors.FIGHT_SCALE,-1)
				draw_string(FACE,Vector2(x-140,y+69),tag,HORIZONTAL_ALIGNMENT_CENTER,280,23,ink)
func _initialize(): call_deferred("run")

func run():
	var target:=SubViewport.new()
	target.size=VIEW
	target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(target)
	target.add_child(Review.new())
	await process_frame
	await RenderingServer.frame_post_draw
	var path:=ProjectSettings.globalize_path(FILE)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	quit(target.get_texture().get_image().save_png(path))
