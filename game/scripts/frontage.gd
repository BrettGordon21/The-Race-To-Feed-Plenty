extends RefCounted
# Each scheme combines a parcel-edge module and finish. All geometry stays local
# to the lot so the static mesh batcher can merge repeating details.
const FINISH=["d7a263","477682","7e9770","a66c58","e5c88c","55756a","536a80","844d51","c5cec5","688e95","985a3c","6c7985","3e6d74","b49978","8f956d","b16f47","796880"]
const FORM=["portico","arcade","sunshade","veranda","canopy","planters","loading dock","storage yard","awning","pergola","kiosk"]
const GROUPS={
	"Housing":[0,1,2,3,5,9],"Services":[0,1,4,5,8,9,10],"Manufacturing":[4,6,7,8],
	"Food":[5,6,7,8,10],"Power":[4,7],"Water":[4,5,7],"Transport":[1,4,6,10],
	"Recovery":[4,6,7],"Extraction":[6,7]}
static func apply(node:Node3D,category:String,seed_value:int):
	var options=GROUPS.get(category,[0])
	var form=options[seed_value%options.size()]
	var index=(int(seed_value/options.size())+seed_value*3)%FINISH.size()
	var color=Color(FINISH[index])
	var post=Color("44565b")
	var wood=Color("bb966c")
	node.set_meta("frontage",FORM[form]+"-"+str(index))
	var width=.46+.08*(index%3)
	match form:
		0,1,4:
			var bays=3 if form==1 else 1
			var span=width*bays*.72
			for j in range(bays+1):
				AssetFoundry.box(node,Vector3(.028,.24,.028),Vector3(span*(float(j)/bays-.5),.18,.86),post)
			AssetFoundry.box(node,Vector3(span+.08,.05,.21),Vector3(0,.32,.78),color)
			if form==4:AssetFoundry.box(node,Vector3(span,.1,.03),Vector3(0,.28,.68),wood)
		2,8:
			for j in range(5):
				var blade=AssetFoundry.box(node,Vector3(width*.19,.025,.2),Vector3((j-2)*width*.19,.27,.77),color if form==2 or j%2==0 else Color("f0eacb"))
				blade.rotation.x=.38 if form==8 else .12
		3,9:
			AssetFoundry.box(node,Vector3(width,.06,.22),Vector3(0,.10,.78),wood)
			for x in [-.45,.45]:
				AssetFoundry.box(node,Vector3(.025,.19,.025),Vector3(width*x,.21,.85),post)
			for z in range(4):
				AssetFoundry.box(node,Vector3(width,.024,.026),Vector3(0,.32 if form==9 else .16+z*.04,.69+z*.05 if form==9 else .85),color)
		5:
			for x in [-.45,.45]:
				AssetFoundry.box(node,Vector3(width*.48,.08,.12),Vector3(x,.115,.83),color)
				AssetFoundry.box(node,Vector3(width*.40,.08,.105),Vector3(x,.18,.83),Color("648349"))
		6,7:
			AssetFoundry.box(node,Vector3(.77,.07,.24),Vector3(0,.1,.78),post)
			for j in range(3):
				if form==6 and j==1:continue
				AssetFoundry.box(node,Vector3(.20,.14,.17),Vector3((j-1)*.24,.2,.78),color if j!=1 else wood)
			if form==7:AssetFoundry.box(node,Vector3(.2,.14,.17),Vector3(.24,.34,.78),wood)
		10:
			AssetFoundry.box(node,Vector3(.29,.18,.19),Vector3(.39,.16,.78),wood)
			AssetFoundry.box(node,Vector3(.33,.045,.225),Vector3(.39,.29,.78),color)
			AssetFoundry.box(node,Vector3(.21,.07,.012),Vector3(.39,.20,.88),post)
