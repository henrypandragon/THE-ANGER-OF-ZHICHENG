extends "res://tests/combat_test.gd"
func _initialize():
	var times=[]
	for i in 6:
		for j in 6:
			var s=Sim.new(packs,i,j)
			s.seed_crits(9701+i*6+j)
			var a=Brain.new(0,2,97+i*61+j)
			var b=Brain.new(1,3,701+i*2+j)
			var seen=[i==4,j==4]
			for t in 6000:
				s.step(a.sample(s),b.sample(s))
				for seat in 2:
					if not seen[seat] and s.fighters[seat].ring>=1000:
						times.append((t+1)/60.0)
						seen[seat]=true
				if s.result>=0 or (seen[0] and seen[1]): break
	times.sort()
	print("SUMMARY first charge ",times.size(),"/60 median ",times[times.size()/2] if times else -1)
	quit()