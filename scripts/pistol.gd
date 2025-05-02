extends Node3D

# Referencia al AnimationPlayer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
# Referencia al flash del disparo
@onready var muzzle_flash: GPUParticles3D = $Sketchfab_Scene/Muzzle

# Función para reproducir animación 'idle'
func play_idle():
	# Si la animación actual es 'move' o 'idle'
	if anim_player.current_animation != "shoot":
		anim_player.play("idle")

# Función para reproducir animación 'move'
func play_move():
	# Si la animación actual es 'move' o 'idle'
	if anim_player.current_animation != "shoot":
		anim_player.play("move")

# Función para reproducir animación 'shoot'
func play_shoot():
	# Independientemente de la animación anterior
	anim_player.stop()
	anim_player.play("shoot")
	muzzle_flash.restart()
	muzzle_flash.emitting = true
