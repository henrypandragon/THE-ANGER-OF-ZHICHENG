extends "res://tests/showcase.gd"
# Live 60 Hz local inputs. Start each exchange with a fresh meter.
const F=B.RIGHT
const H=B.LEFT
const J=B.J
const U=B.U
const D=B.DOWN
const W=B.UP
const I=B.I
const K=B.K
const O=B.O
const L=B.L
const R=B.SPEC
const SCENES=[
	[0,0,676,{11:R,65:F|U,82:J,92:J,105:D|U,132:U,182:F|J,201:J,214:J,226:J,241:J},{55:[F,31],151:[F,10]}],
	[310,1,610,{9:[F,31],43:J,54:W|J,69:K,73:J,86:J,99:D|J,154:[F,18],176:F|U,195:I},{9:[F,14],138:U}],
	[552,0,285,{18:[O,6],35:F|U,48:D|I},{4:U}],
	[837,1,635,{15:[F,17],37:O|L,104:[F,22],133:J,144:J,156:J,171:W|I},{11:F|U,49:J,62:J,78:J,92:J,168:U}],
	[1100,0,580,{9:D|I,92:[F,31],135:D|U,162:U,182:[F,32],219:F|U,237:J,250:J,264:J,280:J},{6:[O,48],75:U,131:W|J}],
	[1430,1,990,{6:R,59:D|U,109:[F,34],153:[O,17],177:F|U,197:J,210:J,224:J,238:J,279:U},{36:[F,34],111:[F,9],145:U,267:J}],
	[1780,1,245,{10:W|U,163:[F,25],190:F|J,209:D|U,239:U},{1:D|I,164:[F,25]}],
	[2060,0,740,{1:[F,29],41:D|U,114:O|L,161:F|U,180:I},{1:[F,20],16:K,26:F|J,85:F|U,115:J}],
	[2300,1,720,{1:R,58:[F,31],94:F|U,113:J,124:J,138:D|I},{49:[F,16],107:J}]
]
var index:=-1
var moves:={}
var pipes:=0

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
	if frame>=2680:
		verify(pipes==2,"both confirmed volleys")
		print("TONG ",moves," pipes=",pipes)
		app.shutdown()
		done=true
		return false
	if index+1<SCENES.size() and frame==SCENES[index+1][0]:
		index+=1
		app.mode=Match.LOCAL
		app.picks=[2,SCENES[index][1]]
		app.new_match()
		app.duel.intro=0
		var pair=app.duel.sim.fighters
		for n in 2:
			var face:int=(-1 if index in [3,6] else 1)*(1-2*n)
			pair[n].x=960-face*SCENES[index][2]/2
			pair[n].dir=face
			pair[n].enemy_side=face
			pair[n].power=300
			if index==4: pair[n].y=325
		for i in 50: app.rig.follow(pair[0],pair[1],false)
	var t:int=frame-SCENES[index][0]
	var flip:=index in [3,6]
	app.advance_match(buttons(SCENES[index][3],t,flip),buttons(SCENES[index][4],t,not flip))
	for e in app.duel.events:
		if e.type=="move" and e.who==0: moves[e.n]=1
		if e.type=="finish" and e.who==0: pipes+=1
		if e.type in ["hit","finish","parry","block","escape","roar","move"]:
			print(index,"+",t," ",e.who," ",e.type," ",e.tag)
	if OS.get_cmdline_user_args().has("stills") and frame in [15,52,85,132,479,617,634,676,735,820,1133,1583,1890,2490]:
		snap("tong_%04d"%frame)
	frame+=1
	return false
