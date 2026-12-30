extends RefCounted
# One deterministic bitmask per seat per 1/60 s. Direction bits are absolute.
const LEFT=1
const RIGHT=2
const UP=4
const DOWN=8
const J=16
const K=32
const L=64
const U=128
const I=256
const O=512
const SPEC=1024
const DIR=15
const ATTACK=J|U|I
# Keep the original action bits for pads, bots and recorded matches. P1
# shortcuts have their own press edges, even when J or U is still held.
const LAUNCH=1<<11
const ANTI_AIR=1<<12
const HEAVY=1<<13
const TWO_BAR=HEAVY # Compatibility with saved v0.5.1 bindings.
const SHORTCUTS=LAUNCH|ANTI_AIR|HEAVY
const DEFAULTS=[KEY_A,KEY_D,KEY_Q,KEY_S,KEY_J,KEY_W,KEY_K,KEY_U,KEY_I,KEY_L,KEY_SPACE,KEY_E,KEY_R]
const P1_BITS=[LEFT,RIGHT,0,DOWN,J,K,L,U,I,O,SPEC,0,HEAVY]
const SLOTS=[[0,1,3,4,5,6,7,8,9,10,12],[0,1,2,3,4,5,6,7,8,9,10]]
const NAMES=["左","右","上 / 重击方向","下","攻击","跳跃","冲刺","常规技能","特殊技","防御 / 防反","专属","","重击派生"]
const PAD=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_X,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_Y,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_STICK]
const TEXT=["←","→","↑","↓","J","W","K","U","I","L","SP","Q","E","R"]

static func describe(bits:int,bindings:Array=[])->String:
	var parts := PackedStringArray()
	if bindings.size()==P1_BITS.size():
		for i in P1_BITS.size():
			if bits&P1_BITS[i]: parts.append(bindings[i])
		if bits&UP: parts.insert(0,"↑")
		return "+".join(parts)
	for i in TEXT.size():
		if bits & (1<<i):
			parts.append(TEXT[i])
	return "+".join(parts)

static func horizontal(bits:int)->int:
	return int(bool(bits&RIGHT))-int(bool(bits&LEFT))

static func keyboard_bit(keys:Array,index:int)->int:
	return P1_BITS[index] if keys.size()==P1_BITS.size() else 1<<index

static func human(keys:Array, pad:int, keyboard:bool=true)->int:
	var mask := 0
	if keyboard:
		for i in keys.size():
			if Input.is_key_pressed(keys[i]): mask|=keyboard_bit(keys,i)
	if pad>=0:
		if Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_STICK): mask|=HEAVY
		for i in PAD.size():
			if Input.is_joy_button_pressed(pad,PAD[i]): mask|=1<<i
		var x=Input.get_joy_axis(pad,JOY_AXIS_LEFT_X)
		var y=Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y)
		if absf(x)>0.4:
			mask |= LEFT if x<0 else RIGHT
		if absf(y)>0.5:
			mask |= UP if y<0 else DOWN
	return mask
