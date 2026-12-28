extends RefCounted
# Both fighters use matching numerical cels so the practice viewer, combat
# and mirrored ghosts can address exactly the same hand-authored keyframes.
const LABELS=["待机","戒备","格挡","平击","回势","收招","疾步","撤步","悬空","受击","挑击","下扫","蓄力","突进","反击","上挑","空袭","终击"]
const IDLE=[18,19,20]
const WALK=[27,28,29,30,31,32,33,34,35]
const JUMP=[36,37,38,39,40,41,42,43,44]
const HURT=[45,46,47,48,49,50,51,52,53]
const LIGHT=[54,55,56,57,58,59,60,61,62]
const HEAVY=[63,64,65]
const AIR=[66,67,68,69,70,71]
const SKILL=[72,73,74,75,76,77,78,79,80]
const SHENG={"idle":IDLE,"chalk":[21,22,23,24,25,26],"walk":WALK,"jump":JUMP,"hurt":HURT,"lesson":LIGHT,"discipline":HEAVY,"air":AIR,"seal":SKILL,"acid":[81,82,83,84,85,86,87,88,89]}
const SABER={"idle":IDLE,"wind":[21,22,23,24,25,26],"walk":WALK,"jump":JUMP,"hurt":HURT,"knight":LIGHT,"aura":HEAVY,"air":AIR,"excalibur":SKILL,"awaken":[81,82,83,84],"barrage":[85,86,87,88,89]}

# Five painted keys per normal attack. The third key holds over the hitstop.
const CLASH=[
	[54,55,56,4,5], [59,84,85,86,5], [12,55,3,4,5], [60,61,17,62,5],
	[63,10,65,15,5], [36,63,64,11,5], [6,55,56,3,5], [53,52,14,4,1],
	[8,66,67,68,41], [68,69,70,16,41], [66,69,71,16,41], [39,69,71,70,41],
	[12,60,61,62,5], [54,55,3,4,5], [63,10,15,65,5], [12,63,11,64,5],
	[6,55,13,56,5], [7,52,14,4,1], [8,66,67,68,41], [72,77,78,79,80],
	[63,10,65,15,5], [81,82,83,84,5], [51,52,56,13,5], [2,1,14,1,5]
]
const LECTURE={
	0:[54,55,56,4,5], 1:[57,55,58,59,5], 2:[60,43,61,3,5], 3:[12,60,17,4,5],
	6:[6,55,3,56,5], 7:[53,60,14,4,1], 9:[66,39,68,67,41],
	11:[39,69,71,16,41], 12:[60,12,61,17,5], 13:[21,24,25,26,5],
	15:[63,10,11,64,4], 16:[6,55,13,3,5], 17:[53,24,25,26,5],
	18:[8,24,25,26,41], 20:[63,10,65,51,4], 22:[52,60,14,61,5], 23:[2,60,61,59,5],
}
const BURST=[
	[84,85,86],[87,88,84],[84,85,86],[87,88,84],[84,85,86],[87,88,89]
]
static func attack(f:Dictionary,m:Dictionary,royal:bool)->int:
	var t:int=f.age-m.start
	if f.act==19:
		if t<0: return 72+clampi(int(6.0*f.age/m.start),0,5)
		if t<m.active: return 78
		return 79 if t<m.active+7 else (80 if t<m.active+16 else 5)
	if f.act==21:
		if not royal:
			if t<0: return 81+clampi(int(6.0*f.age/m.start),0,5)
			return 87 if t<m.active+6 else (88 if t<m.active+19 else 89)
		if f.barrage:
			if t<0: return [81,82,83,84][clampi(f.age/8,0,3)]
			if t<48: return BURST[t/8][mini((t%8)/3,2)]
			return 89 if t<56 else 5
		if t<0: return [21,81,82,83][clampi(f.age/8,0,3)]
		return [83,82,84,89][clampi(t/6,0,3)]
	var row:Array=CLASH[f.act] if royal else LECTURE.get(f.act,CLASH[f.act])
	if t<0: return row[0 if f.age<m.start*0.48 else 1]
	if t<m.active: return row[2]
	return row[3] if t<m.active+int(m.end*0.58) else row[4]

static func acid(tick:int)->int:
	var cuts:=[0,10,18,28,38,49,60,68,78,87,96,104,116,126,132]
	var frames:=[84,85,86,87,84,85,86,87,88,84,85,86,87,88,89]
	for i in range(cuts.size()-1,-1,-1):
		if tick>=cuts[i]: return frames[i]
	return 84
