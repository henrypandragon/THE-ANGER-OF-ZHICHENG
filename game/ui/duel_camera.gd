extends RefCounted

const Stage=preload("res://combat/skybridge.gd")
const WIDTH:=1920.0
const HALF:=WIDTH/2
const SIDE_SPACE:=180.0
const TOP_SPACE:=169.0
const LOW_SPACE:=908.0
const MARKER_HEIGHT:=282.0
const NEAR_ZOOM:=1.18
const FAR_ZOOM:=0.78
var zoom:=1.0
var center:=HALF
var origin:=Vector2.ZERO
var ready:=false
var anchor_y:=float(Stage.FLOOR)

func project(point:Vector2)->Vector2:
	return origin+point*zoom

func follow(a:Dictionary,b:Dictionary,parry:bool,cinema:=0.0)->void:
	var left:=minf(a.x,b.x)
	var right:=maxf(a.x,b.x)
	var gap:=right-left
	var top:=minf(a.y,b.y)-MARKER_HEIGHT
	var low:=maxf(a.y,b.y)
	var span:=low-top
	var target:=lerpf(NEAR_ZOOM,FAR_ZOOM,smoothstep(170,2090,gap))
	# A single smooth push for the entire sequence. World and fighters always
	# use the same projection, including the first and last frames of hitstop.
	if parry: target+=0.032
	target+=0.215*cinema
	var fit_x:=(WIDTH-144)/(gap+2*SIDE_SPACE)
	var fit_y:=(LOW_SPACE-TOP_SPACE)/span
	var limit:=minf(fit_x,fit_y)
	target=minf(target,minf((WIDTH-206)/(gap+420),(LOW_SPACE-TOP_SPACE-38)/(span+23)))
	zoom=minf(limit,lerpf(zoom,target,0.139)) if ready else target
	# Follow the midpoint anywhere on the map. At either wall part of the
	# surrounding city remains visible, keeping a margin around the fighter.
	var aim:=(left+right)*0.5
	var half_view:=HALF/zoom
	var edge:=maxf(0,(Stage.MAX_X-Stage.MIN_X)*0.5+285-half_view)
	aim=clampf(aim,HALF-edge,HALF+edge)
	center=lerpf(center,aim,0.143) if ready else aim
	center=clampf(center,right+SIDE_SPACE-half_view+72/zoom,left-SIDE_SPACE+half_view-72/zoom)
	# Pan vertically before zooming out. On upper decks leave headroom for a
	# second jump and show the landing lane below, even when both stand still.
	var low_line:=lerpf(757,LOW_SPACE,smoothstep(Stage.FLOOR-Stage.STEP*1.4,Stage.FLOOR,low))
	var desired:=low+(LOW_SPACE-low_line)/zoom
	anchor_y=lerpf(anchor_y,desired,0.16) if ready else desired
	anchor_y=clampf(anchor_y,low,top+(LOW_SPACE-TOP_SPACE)/zoom)
	origin=Vector2(HALF-center*zoom,LOW_SPACE-anchor_y*zoom)
	ready=true
