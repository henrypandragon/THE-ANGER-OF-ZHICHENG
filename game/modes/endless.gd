extends RefCounted
# All time is in active ticks. Replay snapshots contain the rolling move history.
static func level(ticks:int)->int:
	return mini(10,ticks/1800)

static func attack(ticks:int)->float:
	return 1.50+level(ticks)*0.15

static func defense(ticks:int)->float:
	return minf(2.0,1.30+level(ticks)*0.10)

static func speed(ticks:int)->float:
	return 1.10+level(ticks)*0.02

static func clock(ticks:int)->String:
	return "%02d:%02d"%[ticks/3600,ticks/60%60]

static func points(book:Dictionary)->int:
	return book.damage*3+book.tech

static func hit(history:Dictionary,ticks:int,id:int,combo:int,aerial:bool,broke:bool)->int:
	var recent:Array=history.get(id,[])
	while recent.size() and ticks-recent[0]>=600: recent.pop_front()
	var value:=mini(120,20*(combo-1))+60*int(aerial)+150*int(broke)
	if id==19: value+=100
	if id==21: value+=300
	value=value*(4-recent.size())/4
	recent.append(ticks)
	if recent.size()>3: recent.pop_front()
	history[id]=recent
	return value
