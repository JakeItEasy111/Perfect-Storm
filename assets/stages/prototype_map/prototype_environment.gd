extends Node3D

@export var music : AudioStream

func _ready() -> void: 
	AudioManager.play_music(music, SoundEffect.SOUND_EFFECT_TYPE.MUSIC_AMBIENT, 135.0)
