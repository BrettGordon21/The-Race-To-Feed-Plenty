extends Node

# Short, loopable ambient beds. Private seed keeps audio independent of the world.
const RATE=16000
var motorway:AudioStreamPlayer
var rain:AudioStreamPlayer
var traffic:AudioStreamPlayer
var chime:AudioStreamPlayer
var calm:AudioStreamPlayer
var urgent:AudioStreamPlayer
var surf:AudioStreamPlayer
var works:AudioStreamPlayer
var alert:AudioStreamPlayer
var alert_db=-18.0
var traffic_db=-25.0
var ui_db=-24.0
var music_db=-32.0

# Both loops have the same twelve-second meter and share their bass notes.
func score(t:float,tense:bool)->float:
	var chords=[[48,55,64,71],[45,52,60,67],[41,48,57,64],[43,50,59,62]]
	var chord=chords[int(t/3)]
	var beat=.375 if tense else .75
	var local=fmod(t,beat)
	var note=chord[int(t/beat)%4]+(0 if tense else 12)
	var tone=TAU*440*pow(2.0,(note-69)/12.0)*local
	var envelope=(1-exp(-80*local))*exp(-6*local)*smoothstep(0,.08,beat-local)
	var pad=TAU*440*pow(2.0,(chord[0]-69)/12.0)*t
	var swell=sin(PI*fmod(t,3)/3)
	var bass=sin(pad)*.24*swell*swell
	var pulse=.15*sin(tone*.5)*envelope if tense else 0.0
	return bass+pulse+envelope*(.34*sin(tone)+.10*sin(tone*2.0))

func layer(kind:String)->AudioStreamPlayer:
	var generator=RandomNumberGenerator.new()
	generator.seed=931
	var duration=.18 if kind=="confirm" else 12.0 if kind in ["calm","urgent"] else 3.0
	var count=int(RATE*duration)
	var bytes=PackedByteArray()
	bytes.resize(count*2)
	var low=0.0
	for i in count:
		var t=float(i)/RATE
		var noise=generator.randf_range(-1,1)
		low=lerpf(low,noise,.08)
		var value=noise*.16+low*.4
		if kind in ["calm","urgent"]:
			value=score(t,kind=="urgent")
		elif kind=="surf":
			value=(low+noise*.13)*(.35+.28*sin(TAU*t/3))
		elif kind=="alert":
			value=.16*sin(TAU*(440 if t<.28 else 330)*t)*exp(-8*fmod(t,.28)) if t<.56 else 0.0
		elif kind=="works":
			value=(.35*sin(TAU*145*t)+.42*noise)*exp(-22*fmod(t,.6))
		elif kind=="motorway":
			# Approaching engine pitch drops after the closest point.
			var travel=t-1.5
			var range_to_car=sqrt(.08+travel*travel)
			var phase=TAU*115*(t-.14*range_to_car)
			value=(.055*sin(phase)+.032*sin(phase*2)+.14*low+.035*noise)*.28/range_to_car
		elif kind=="traffic":
			value=(low+.12*sin(TAU*76*t)+.05*sin(TAU*93*t))*(.53-.35*cos(TAU*t/duration))
		elif kind=="confirm":
			value=(sin(TAU*560*t)+.52*sin(TAU*840*t))*.25*exp(-21*t)
		value*=minf(1.0,minf(t,duration-t)*200)
		bytes.encode_s16(i*2,int(clampf(value,-1,1)*32767))
	var stream=AudioStreamWAV.new()
	stream.mix_rate=RATE
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.data=bytes
	stream.loop_end=count
	if kind!="confirm":stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	var player=AudioStreamPlayer.new()
	player.stream=stream
	player.volume_db=-80
	add_child(player)
	if kind!="confirm":player.play()
	return player

func _ready():
	alert=layer("alert")
	rain=layer("rain")
	traffic=layer("traffic")
	motorway=layer("motorway")
	chime=layer("confirm")
	surf=layer("surf")
	works=layer("works")
	calm=layer("calm")
	urgent=layer("urgent")

func update_mix(world,db:float,delta:float):
	var near=1.0-smoothstep(5,43,world.zoom)
	var density=minf(1,world.road_count/8.0)
	var factor=1-exp(-3*delta)
	rain.volume_db=lerpf(rain.volume_db,maxf(-80,db+linear_to_db(world.weather_amount)),factor)
	traffic.volume_db=lerpf(traffic.volume_db,maxf(-80,traffic_db+linear_to_db(near*density) if traffic_db>-60 else -80),factor)
	var highway_mix=0.0
	if near>0 and traffic_db>-60:
		for v in world.vehicles:
			if v.get("lane",0)<1:continue
			var dist=world.target.distance_to(v.node.position)
			highway_mix=maxf(highway_mix,near*(1.0-smoothstep(1.0,7.0,dist))*clampf(v.get("velocity",0)*3.0,0,1))
	motorway.volume_db=lerpf(motorway.volume_db,maxf(-80,traffic_db+linear_to_db(highway_mix)),factor)
	chime.volume_db=ui_db if ui_db>-60 else -80
	var region=world.sim.regions[world.region]
	var risk=1.0 if region.hazard!="" else clampf((1.0-minf(region.stats.food,minf(region.stats.water,region.stats.power)))*12,0,1)
	alert.volume_db=alert_db if alert_db>-60 and region.hazard!="" else -80
	var mix=1-exp(-delta*.7)
	var music=0.0 if music_db<=-60 else db_to_linear(music_db)
	calm.volume_db=lerpf(calm.volume_db,maxf(-80,linear_to_db(music*sqrt(1.0-risk))),mix)
	urgent.volume_db=lerpf(urgent.volume_db,maxf(-80,linear_to_db(music*sqrt(risk))),mix)
	var coast=world.sim.geography[world.region].terrain=="coastal"
	var waves=smoothstep(18,35,world.target.x)*near if coast else 0.0
	surf.volume_db=lerpf(surf.volume_db,maxf(-80,db+linear_to_db(waves)),factor)
	var active=world.building_mode or world.sim.get_tile(world.region,world.selected).get("remaining",0)>0
	works.volume_db=lerpf(works.volume_db,db-3 if active and near>.3 else -80.0,factor)

func _exit_tree():
	for player in [motorway,rain,traffic,chime,calm,urgent,surf,works,alert]:
		player.stop()
		player.stream=null
