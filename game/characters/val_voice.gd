extends RefCounted
# Gain trims in dB for the original files. No pitch/time remapping.
const CLIPS={
	"10":[preload("res://audio/voice/valencina/9SV-BAT8-10.wav"),-1.0],
	"06-1":[preload("res://audio/voice/valencina/9SV-BAT8-06-1.wav"),-4.0],
	"06-3":[preload("res://audio/voice/valencina/9SV-BAT8-06-3.wav"),-5.5],
	"06-4-01":[preload("res://audio/voice/valencina/9SV-BAT8-06-4-01.wav"),-5.5],
	"07-1":[preload("res://audio/voice/valencina/9SV-BAT8-07-1.wav"),-4.0],
	"07-2":[preload("res://audio/voice/valencina/9SV-BAT8-07-2.wav"),-5.5],
	"08":[preload("res://audio/voice/valencina/9SV-BAT8-08.wav"),-2.5],
	"09":[preload("res://audio/voice/valencina/9SV-BAT8-09.wav"),0.0],
	"09-01":[preload("res://audio/voice/valencina/9SV-BAT8-09-01.wav"),-5.0],
	"10-01":[preload("res://audio/voice/valencina/9SV-BAT8-10-01.wav"),1.0],
	"11-2":[preload("res://audio/voice/valencina/9SV-BAT8-11-2.wav"),-0.5],
	"12-01":[preload("res://audio/voice/valencina/9SV-BAT8-12-01.wav"),-1.5],
	"14-1":[preload("res://audio/voice/valencina/9SV-BAT8-14-1.wav"),-4.0],
	"BR4-2":[preload("res://audio/voice/valencina/9SV-BAT8-BR4-2.wav"),-5.0],
	"BR4-4":[preload("res://audio/voice/valencina/9SV-BAT8-BR4-4.wav"),-3.5],
	"BR5-2-01":[preload("res://audio/voice/valencina/9SV-BAT8-BR5-2-01.wav"),-5.0]
}

# Cue -> priority, repeat lock in combat ticks, clip sequence.
const CUES={
	"intro":[2,0,["09-01"]],
	"challenge":[5,240,["BR4-2","BR4-4"]],
	"pierce":[5,260,["BR5-2-01"]],
	"hunt":[6,270,["06-1","06-3"]],
	"shatter":[5,240,["06-4-01"]],
	"execution":[9,0,["07-1"]],
	"rage":[9,0,["07-2"]],
	"foresight":[7,540,["08"]],
	"guard":[2,300,["10-01"]],
	"read":[3,720,["10"]],
	"hurt":[1,270,["11-2"]],
	"broken":[3,360,["12-01"]],
	"victory":[8,0,["09"]],
	"defeat":[8,0,["14-1"]]
}

var executions:=0
var blocks:=0
var rage_first:=false

func opening()->String:
	return "intro"

func result(won:bool)->String:
	return "victory" if won else "defeat"

func played(cue:String)->void:
	if cue in ["execution","rage"]: executions+=1

func react(e:Dictionary,sim,seat:int)->String:
	var self_event:bool=e.who==seat
	var fighter=sim.fighters[seat]
	match e.type:
		"finish":
			# Finish is emitted once for the three-bar hit. e.n is damage.
			if self_event:
				if executions==0: rage_first=fighter.hp*100<=sim.stats(fighter).hp*35
				return "rage" if (executions%2==1)!=rage_first else "execution"
		"move":
			if self_event and e.n==19: return "challenge"
		"hit":
			# Hit and break events belong to the defender, unlike move and finish.
			if self_event:
				if e.n>=75 and fighter.hp>0: return "hurt"
			else:
				match fighter.act:
					16: return "pierce"
					20: return "hunt"
		"break":
			return "broken" if self_event else "shatter"
		"parry":
			if self_event: return "guard" if e.get("tag","")=="完美防反" else "foresight"
		"block":
			if self_event:
				blocks+=1
				return "read" if blocks%3==0 else "guard"
	return ""
