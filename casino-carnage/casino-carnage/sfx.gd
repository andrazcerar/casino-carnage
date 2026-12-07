extends Node
# SOUND MANAGER (Autoload). Any script can call:  Sfx.play("coin")

var music_player = AudioStreamPlayer.new()   # NEW: one player only for the music

	
# name -> sound file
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
	process_mode = Node.PROCESS_MODE_ALWAYS   # keep playing sounds even when the game is paused

	# background music - starts once when the game launches and never restarts
	music_player.stream = preload("res://assests/sounds/second_dealing_loop.ogg")
	music_player.volume_db = -14   # quiet, so it doesn't drown out the sound effects
	add_child(music_player)
	music_player.play()
# volume_db: 0 = normal, -10 = quieter, +5 = louder
func play(sound_name, volume_db = 0.0):
	var player = AudioStreamPlayer.new()   # a fresh player for every sound
	player.stream = sounds[sound_name]
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.9, 1.1)   # slightly different pitch every time = less repetitive
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)   # delete the player when the sound is done
