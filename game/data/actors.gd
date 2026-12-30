extends RefCounted

# Roots use the sheet's own coordinate space. Pass an actor pack, never a
# character name. The same call draws portraits, fighters and replay ghosts.
const SHEETS = ["body", "extra", "melee"]
const ORIGINS = ["origin", "pivot", "melee_roots"]
const FALLBACK = [1, 10, 11, 3, 8, 4]
const Ink = preload("res://characters/ink_atlas.gd")
# One conversion from calibrated artwork into stage units. Cinematic pushes
# belong to DuelCamera and apply equally to bodies, weapons and platforms.
const FIGHT_SCALE := 0.51
const SaberBlade=preload("res://ui/saber_blade.gd")
static var textures := {}

static func _texture(source: Texture2D, alpha_floor: int) -> Texture2D:
	if alpha_floor <= 0 or DisplayServer.get_name() == "headless":
		return source
	var cache_key := str(source.get_instance_id()) + "/" + str(alpha_floor)
	if not textures.has(cache_key):
		var raw := source.get_image()
		if raw.is_compressed():
			raw.decompress()
		raw.convert(Image.FORMAT_RGBA8)
		var bytes := raw.get_data()
		# Drop the faint matte in a once-per-sheet upload. A narrow feather
		# preserves anti-aliased ink contours without tinting the whole actor.
		for a in range(3, bytes.size(), 4):
			if bytes[a] < alpha_floor:
				bytes[a] = 0
		var image := Image.create_from_data(raw.get_width(),raw.get_height(),false,Image.FORMAT_RGBA8,bytes)
		image.generate_mipmaps()
		textures[cache_key] = ImageTexture.create_from_image(image)
	return textures[cache_key]

static func draw_actor(surface: CanvasItem, pack: Dictionary, cel: int, at: Vector2, zoom: float, facing: int = 1, tint: Color = Color.WHITE, transformed: bool = false) -> void:
	if pack.get("trait","")=="oracle":
		preload("res://ui/sage_art.gd").draw(surface,cel,at,zoom,facing,tint)
		return
	if pack.get("trait","")=="guoshi":
		preload("res://ui/twin_motion.gd").draw(surface,cel,at,zoom,facing,tint,transformed)
		return
	if pack.get("trait","") in ["saber","shengjun"]:
		# The baked atlas has identical grip and sole anchors in both forms.
		# Each ghost passes its recorded form, never the live fighter's.
		var frames:Array=Ink.TABLE[0 if pack.trait=="shengjun" else (2 if transformed else 1)]
		var art:Array=frames[cel if cel>=0 and cel<frames.size() else 0]
		var z:float=art[3]*zoom
		var src:Rect2=art[1]
		var offset:Vector2=art[2]
		var rect:=Rect2(at-offset*Vector2(z*facing,z),src.size*z)
		if facing<0:
			rect.position.x-=rect.size.x
			rect.size.x=-rect.size.x
		surface.draw_texture_rect_region(art[0],rect,src,tint,false,true)
		if pack.trait=="saber":
			SaberBlade.render(surface,art,cel,at,zoom,facing,tint,transformed)
		return
	if cel>=18 or pack.has("atlas"):
		var base_zoom:=zoom
		if cel>=18: zoom*=pack.body_ratios[cel-18]
		var frame:Array=pack.cels[cel-18] if cel>=18 else pack.atlas[cel]
		var region_px:Rect2=frame[1]
		var origin_px:Vector2=frame[2]
		var s:float=zoom*frame[3]
		var sign_x:int=frame[4]*facing
		var start:=at+(region_px.position-origin_px)*Vector2(sign_x*s,s)
		var target:=Rect2(start,region_px.size*s)
		if sign_x<0:
			target.position.x-=target.size.x
			target.size.x=-target.size.x
		if not pack.has("weapon_layer") or not pack.weapon_layer.draw_body(surface,cel-18,frame,at,zoom,facing,tint):
			surface.draw_texture_rect_region(frame[0],target,region_px,tint,false,true)
		if pack.has("weapon_layer"): pack.weapon_layer.render(surface,pack,cel-18,at,base_zoom,facing,tint)
		return
	if cel >= 12 and not pack.has("melee") and not pack.get("regions",{}).has(cel):
		cel = FALLBACK[cel % 6]
	var row := clampi(cel,0,17) / 6
	var index := posmod(cel,6)
	var region: Array = pack.get("regions",{}).get(cel,[])
	var key: String = region[0] if not region.is_empty() else SHEETS[row]
	var sheet: Texture2D = _texture(pack[key],pack.get("alpha_floor", 0) if key=="body" else 0)
	var root: Vector2 = region[2] if not region.is_empty() else pack[ORIGINS[row]][index]
	var corners: PackedVector2Array
	if not region.is_empty():
		var r: Rect2 = region[1]
		corners = PackedVector2Array([r.position, r.position+Vector2(r.size.x,0),r.end,r.position+Vector2(0,r.size.y)])
	else:
		var cuts: Array=pack.get("dividers",{}).get(row,[512,1024,512,1024])
		var cut_i:=2*(index/3)
		var bounds: Array=[0,cuts[cut_i],cuts[cut_i+1],1536]
		var origin := Vector2(bounds[index%3],(index/3)*512)
		var w: float=bounds[(index%3)+1]-bounds[index%3]
		corners = PackedVector2Array([origin,origin+Vector2(w,0),origin+Vector2(w,512),origin+Vector2(0,512)])
	var uv := PackedVector2Array()
	var z := zoom * float(pack.get("scale",{}).get(cel,1.0))
	var stretch := Vector2(z*facing*pack.original_axis,z)
	for i in corners.size():
		uv.append(corners[i]/sheet.get_size())
		corners[i] = at + (corners[i]-root)*stretch
	surface.draw_polygon(corners,PackedColorArray([tint]),uv,sheet)
