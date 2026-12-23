extends Node

# Short, loopable ambient beds. Private seed keeps audio independent of the world.
const RATE=16000
var rain:AudioStreamPlayer
var traffic:AudioStreamPlayer
var chime:AudioStreamPlayer

func layer(kind:String)->AudioStreamPlayer:
	var generator=RandomNumberGenerator.new()
	generator.seed=931
	var duration=.18 if kind=="confirm" else 3.0
	var count=int(RATE*duration)
	var bytes=PackedByteArray()
	bytes.resize(count*2)
	var low=0.0
	for i in count:
		var t=float(i)/RATE
		var noise=generator.randf_range(-1,1)
		low=lerpf(low,noise,.08)
		var value=noise*.16+low*.4
		if kind=="traffic":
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
	rain=layer("rain")
	traffic=layer("traffic")
	chime=layer("confirm")

func update_mix(world,db:float,delta:float):
	var near=1.0-smoothstep(5,43,world.zoom)
	var density=minf(1,world.road_count/8.0)
	var factor=1-exp(-3*delta)
	rain.volume_db=lerpf(rain.volume_db,maxf(-80,db+linear_to_db(world.weather_amount)),factor)
	traffic.volume_db=lerpf(traffic.volume_db,maxf(-80,db+linear_to_db(near*density)),factor)
	chime.volume_db=db

func _exit_tree():
	for player in [rain,traffic,chime]:
		player.stop()
		player.stream=null
