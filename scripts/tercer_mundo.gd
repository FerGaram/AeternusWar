extends Node3D

# Referencia al reproductor de música
@onready var bgmPlayer: AudioStreamPlayer = $bgmPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


# Cuando termina de reproducirse la canción
func _on_bgm_player_finished() -> void:
	# Volver a reproducir con offset
	bgmPlayer.play(3)
	pass # Replace with function body.
