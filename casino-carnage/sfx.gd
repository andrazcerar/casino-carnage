extends Node
# ZVOK (Autoload). Vsaka skripta lahko pokliče: Sfx.play("coin")
# tukaj sem si pomagal z AI, ideja z autoloadom in novim AudioStreamPlayerjem za vsak zvok je od AI

var music_player = AudioStreamPlayer.new()   # en predvajalnik samo za glasbo

	
# ime -> zvočna datoteka
var sounds = {
	"shoot": preload("res://assests/sounds/shoot.wav"),
	"hit": preload("res://assests/sounds/hit.wav"),
	"enemy_die": preload("res://assests/sounds/enemy_die.wav"),
	"coin": preload("res://assests/sounds/coin.wav"),
	"spin_tick": preload("res://assests/sounds/spin_tick.wav"),
	"jackpot": preload("res://assests/sounds/jackpot.wav"),
	"bust": preload("res://assests/sounds/bust.wav"),
	"game_over": preload("res://assests/sounds/game_over.wav"),
	"win": preload("res://assests/sounds/win.wav"),
	"click": preload("res://assests/sounds/click.wav"),
}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS   # zvoki se predvajajo tudi, ko je igra ustavljena

	# glasba v ozadju se zažene enkrat ob zagonu igre in se nikoli ne začne znova
	music_player.stream = preload("res://assests/sounds/second_dealing_loop.ogg")
	music_player.volume_db = -14   # tiho, da ne preglasi zvočnih učinkov
	add_child(music_player)
	music_player.play()
# volume_db: 0 = normalno, -10 = tišje, +5 = glasneje
func play(sound_name, volume_db = 0.0):
	var player = AudioStreamPlayer.new()   # nov predvajalnik za vsak zvok
	player.stream = sounds[sound_name]
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.9, 1.1)   # vsakič malo drugačen ton, da ni tako enolično
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)   # izbriši predvajalnik, ko se zvok konča
