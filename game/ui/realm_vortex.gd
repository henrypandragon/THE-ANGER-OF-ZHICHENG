extends BackBufferCopy

const SHADER=preload("res://ui/vortex.gdshader")
const SIDE=1080.0
const SEGMENTS=48
const SLOW_LIMIT=3
var surface:=Polygon2D.new()
var effect:=ShaderMaterial.new()
var lightweight:=false
var slow_frames:=0

func _init()->void:
	name="RealmVortex"
	# Circumscribe the actual 0.49-radius effect rather than shading its outer corners.
	var points:=PackedVector2Array()
	var radius:=SIDE*0.49/cos(PI/SEGMENTS)
	for i in SEGMENTS:
		points.append(Vector2(960,540)+Vector2.from_angle(i*TAU/SEGMENTS)*radius)
	surface.polygon=points
	effect.shader=SHADER
	surface.material=effect
	add_child(surface)
	stop()

func stop()->void:
	visible=false
	copy_mode=COPY_MODE_DISABLED
	slow_frames=0

func reset()->void:
	stop()
	lightweight=false

func monitor_frame(dt:float)->void:
	if not visible: return
	slow_frames=slow_frames+1 if dt>0.080 else 0
	if slow_frames>=SLOW_LIMIT:
		lightweight=true
		stop()

func render(strength:float,flash:float)->void:
	if lightweight or strength<=0.0:
		if visible: stop()
		return
	effect.set_shader_parameter("swirl",strength)
	effect.set_shader_parameter("flash",flash)
	# Copy the viewport only on transition frames. Partial copies can clip when
	# the logical canvas and physical framebuffer have different dimensions.
	if not visible:
		copy_mode=COPY_MODE_VIEWPORT
		visible=true