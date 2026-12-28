extends "res://tests/showcase.gd"
# Choreography only. All hits and effects are produced by the live 60 Hz engine.
const F=B.RIGHT
const H=B.LEFT
const J=B.J
const U=B.U
const D=B.DOWN
const I=B.I
const K=B.K
const L=B.L
const O=B.O
const R=B.SPEC
const X=D|I
const SEQ=[
	[360,3,4,885,{14:R,56:U,106:I,138:[F,66],201:J,215:J,231:J,249:F|U,281:D|U},{38:[F,19],81:[F,18],276:J}],
	[685,3,1,680,{8:I,40:[F,39],89:J,103:J,118:J,142:U,182:[F,18],208:U},{4:[F,10],66:O|L,130:U,170:F|U}],
	[934,3,0,914,{12:X,218:[F,35],266:U},{4:[F,34],222:F|U}],
	[1220,4,3,1110,{11:I,60:[F,39],110:R,146:F|U,179:J,196:J,215:I,285:U},{8:[F,22],81:U,148:U,246:U}],
	[1540,4,1,904,{10:X,90:[F,26],126:F|U,162:J,175:J,195:B.LAUNCH,218:K,231:J,250:U,288:[F,42],337:F|U},{62:[F,29],146:J,204:U,298:[F,24]}],
	[1910,1,4,680,{6:[F,30],45:X,201:[F,32],247:U},{2:[F,12],176:U,222:J}],
	[2200,0,3,750,{9:U,32:R,46:J,58:J,72:J,88:I,146:[F,17],201:[F,29],249:F|U,267:J},{1:[F,32],133:U,174:U,232:U}],
	[2500,2,4,676,{11:R,65:F|U,82:J,92:J,105:D|U,132:U,182:F|J,201:J,214:J,226:J,241:J},{55:[F,31],151:[F,10]}],
	[2780,2,3,715,{12:X,231:U},{6:[F,17],204:U}],
	[3040,3,4,932,{4:[F,12],34:U,84:I,128:[F,54],194:F|U,222:D|U,266:U},{4:[F,14],58:[O,14],85:U,156:J,255:F|U}],
	[3340,4,3,990,{10:X,85:[F,32],131:F|U,164:J,179:J,195:J,213:J,252:[F,16],286:X,390:I},{66:[F,31],156:J,264:[O,115]}],
	[3770,3,4,962,{14:X,218:U},{6:[F,21]}],
	[4010,4,3,1220,{7:X,92:X,190:[F,43],244:F|U},{30:[F,22],78:[O,110],207:U}]
]
var index:=-1
var shots:={"seal":0,"acid":0,"barrage":0,"excalibur":0,"transform":0}
func buttons(plan:Dictionary,t:int,flip:bool)->int:
	var result:=0
	for start in plan:
		var value=plan[start]
		if value is Array:
			if t>=start and t<start+value[1]: result|=value[0]
		elif t==start: result|=value
	if flip: result=(result&~(H|F))|((F if result&H else 0)|(H if result&F else 0))
	return result

func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	if frame>=4290:
		verify(shots.barrage==12 and shots.excalibur==2 and shots.transform==3 and shots.seal>=2 and shots.acid==2,"all new mechanics shown")
		print("REEL ",shots," errors=",errors)
		app.shutdown()
		done=true
		return false
	if frame<360:
		if frame==0: app.goto(App.Screen.ARCHIVE)
		if frame in [0,60,120,180,270]: app.pointer("hero%d"%[0,1,2,3,4][[0,60,120,180,270].find(frame)])
		frame+=1
		return false
	if index+1<SEQ.size() and frame==SEQ[index+1][0]:
		index+=1
		app.mode=Match.LOCAL
		app.picks=[SEQ[index][1],SEQ[index][2]]
		app.new_match()
		app.duel.intro=0
		var pair=app.duel.sim.fighters
		for n in 2:
			var face:int=1-2*n
			pair[n].x=960-face*SEQ[index][3]/2
			pair[n].dir=face
			pair[n].enemy_side=face
			pair[n].power=300
			app.poses[n].facing=face
		for i in 50: app.rig.follow(pair[0],pair[1],false)
	var t:int=frame-SEQ[index][0]
	# Refill to demonstrate the second cast in a short local recording.
	if (index==10 and t==270) or (index==12 and t==82): app.duel.sim.fighters[0].power=300
	app.advance_match(buttons(SEQ[index][4],t,false),buttons(SEQ[index][5],t,true))
	for e in app.duel.events:
		if e.type=="transform": shots[e.type]+=1
		if e.type=="launch" and e.tag in shots: shots[e.tag]+=1
		if e.type in ["hit","finish","parry","block","escape","roar","move","seal","launch","transform","boost"]:
			print(frame," ",e.who," ",e.type," ",e.tag," ",e.n)
	if OS.get_cmdline_user_args().has("stills") and frame in [360,390,422,503,515,533,585,740,980,1027,1060,1257,1263,1571,1583,1618,1690,1788,2000,2255,2627,2930,3104,3415,3671,3700,4138,4150,4160]:
		snap("v06_%04d"%frame)
	frame+=1
	return false
