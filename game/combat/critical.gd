extends RefCounted
# Roll once per damage packet. The two streams are independent, serializable
# and use the same integer arithmetic in native and Web exports.
const MULTIPLIER=1.75
const MOD=2147483647
const BONUS={"mark":20,"roar":12,"saber":10}

static func rate(f:Dictionary,base:int,ability:String)->int:
	if f.get("helper",false): return 0
	match ability:
		"mark": return base+BONUS.mark if f.boost else base
		"roar": return base+BONUS.roar if f.roar else base
		"saber": return base+BONUS.saber if f.form_ticks else base
	return base

static func roll(f:Dictionary,chance:int)->bool:
	if chance<=0: return false
	f.crit_state=f.crit_state*48271%MOD
	return f.crit_state%100<chance
