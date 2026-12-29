extends RefCounted
const B=preload("res://combat/buttons.gd")
const PAD2=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4,KEY_KP_5,KEY_KP_6,KEY_KP_0]
const STANDARD=[B.DEFAULTS,PAD2]
const FILE="user://battle-v1.cfg"
var keys=[B.DEFAULTS.duplicate(),PAD2.duplicate()]
var records={}
var endurance:={}
var touch:={"enabled":OS.has_feature("web") and (OS.has_feature("web_android") or OS.has_feature("web_ios") or DisplayServer.is_touchscreen_available()),"size":1,"alpha":1,"mirror":false}
var levels=[7,2,2]
var music_level:=5
var voice_level:=8
var filename:String
var save_error:=false

static func read_bindings(saved,version:=0)->Array:
	if not saved is Array or saved.size()!=2: return []
	if not saved[0] is Array or not saved[1] is Array: return []
	if saved[0].size() not in [11,B.DEFAULTS.size()] or saved[1].size()!=PAD2.size(): return []
	var seen:={}
	for row in saved:
		for code in row:
			if not code is int or code<=0 or seen.has(code): return []
			seen[code]=true
	if saved[0].size()==11:
		# Only replace the old stock W/K/O trio. Preserve custom actions,
		# both players' other bindings and any keys already used by P2.
		var first:Array=saved[0]
		var old_up:int=first[2]
		if old_up==KEY_W and first[5]==KEY_K and first[9]==KEY_O:
			seen.erase(KEY_O)
			first[5]=KEY_W
			first[9]=KEY_K
		else:
			seen.erase(old_up)
		first[2]=0
		first.append_array([0,0])
		for slot in [2,11,12]:
			for code in [B.DEFAULTS[slot],KEY_H,KEY_Y,KEY_F,KEY_G,KEY_T,old_up]:
				if seen.has(code): continue
				first[slot]=code
				seen[code]=true
				break
			if not first[slot]:
				var spare:=KEY_A
				while seen.has(spare): spare+=1
				first[slot]=spare
				seen[spare]=true
	# Only upgrade the previous default pair once. Later manual swaps persist.
	if version<1 and saved[0][6]==KEY_L and saved[0][9]==KEY_K:
		saved[0][6]=KEY_K
		saved[0][9]=KEY_L
	return saved

func _init(path:=FILE):
	filename=path
	var cfg=ConfigFile.new()
	if cfg.load(filename)!=OK: return
	var saved:=read_bindings(cfg.get_value("settings","bindings",[]),cfg.get_value("settings","bindings_version",0))
	if not saved.is_empty(): keys=saved
	var values=cfg.get_value("settings","levels",[])
	if values is Array and values.size()==3:
		for i in 3:
			if values[i] is int: levels[i]=clampi(values[i],0,10 if i==0 else 3)
	var volume=cfg.get_value("settings","music",5)
	if volume is int: music_level=clampi(volume,0,10)
	var dialogue=cfg.get_value("settings","voice",8)
	if dialogue is int: voice_level=clampi(dialogue,0,10)
	if cfg.has_section("endurance"):
		for key in cfg.get_section_keys("endurance"):
			var run=cfg.get_value("endurance",key)
			if run is Dictionary and ["points","elapsed","best","damage","tech"].all(func(k): return run.get(k) is int and run[k]>=0):
				endurance[key]=run
	for k in touch:
		var opt=cfg.get_value("touch",k,touch[k])
		if typeof(opt)==typeof(touch[k]): touch[k]=clampi(opt,0,2) if opt is int else opt
	if cfg.has_section("records"):
		for key in cfg.get_section_keys("records"):
			var value=cfg.get_value("records",key)
			if value is int: records[key]=clampi(value,0,10000)

func save()->void:
	var cfg=ConfigFile.new()
	cfg.set_value("settings","bindings",keys)
	cfg.set_value("settings","bindings_version",1)
	cfg.set_value("settings","levels",levels)
	cfg.set_value("settings","music",music_level)
	cfg.set_value("settings","voice",voice_level)
	for k in touch: cfg.set_value("touch",k,touch[k])
	for k in endurance: cfg.set_value("endurance",k,endurance[k])
	for k in records: cfg.set_value("records",k,records[k])
	save_error=cfg.save(filename)!=OK

func rebind(seat:int,index:int,key:int)->void:
	# Swap duplicate bindings, including keys assigned to the other local seat.
	for row in keys:
		var old=row.find(key)
		if old>=0: row[old]=keys[seat][index]
	keys[seat][index]=key
	save()

func best(id:String,tier:int)->int:
	return records.get(id+"_"+str(tier),0)

func record(id:String,tier:int,amount:int)->bool:
	if best(id,tier)>=amount: return false
	records[id+"_"+str(tier)]=amount
	save()
	return true

func record_run(key:String,run:Dictionary)->bool:
	if endurance.has(key) and endurance[key].points>=run.points: return false
	endurance[key]=run
	save()
	return true

func names(seat:int)->Array:
	var labels:Array=[]
	for key in keys[seat]:
		var text=OS.get_keycode_string(key).replace("Kp ","小键盘 ").replace("Kp","小键盘")
		labels.append({KEY_LEFT:"←",KEY_RIGHT:"→",KEY_UP:"↑",KEY_DOWN:"↓",KEY_SPACE:"空格"}.get(key,text))
	return labels
