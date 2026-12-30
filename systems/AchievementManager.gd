extends RefCounted
const TITLES=["First shift","Green wave","First responder","City planner","Traffic god"]
const DESCRIPTIONS=["Clear 10 vehicles","Reach a ×5 combo","Clear 10 priority vehicles","Unlock level 11","Complete level 50"]
func check(d):
	var tests=[d.cars>=10,d.best>=5,d.priority>=10,d.open>=11,d.stars.has("50")]
	for i in tests.size():
		if tests[i] and not TITLES[i] in d.badges:
			d.badges.append(TITLES[i])
			d.coins+=30
func rank_title(d):
	return ["Rookie","Officer","Inspector","Captain","Commissioner"][mini(4,int(d.xp/500.0))]
