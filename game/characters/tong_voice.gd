extends RefCounted
# Drop the owner's recording at this path and reimport before exporting.
const PATH="res://audio/tong/wo_fang_huo.wav"
const CUES={"ignite":[3,120,["wo_fang_huo"]]}
var CLIPS:={}

func _init()->void:
	if ResourceLoader.exists(PATH,"AudioStream"):
		CLIPS["wo_fang_huo"]=[load(PATH),0.0]

func opening()->String: return ""
func result(_won:bool)->String: return ""
func played(_cue:String)->void: pass

func react(e:Dictionary,_sim,seat:int)->String:
	return "ignite" if e.who==seat and e.type=="ignite" and not CLIPS.is_empty() else ""
