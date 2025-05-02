extends Node3D

# Referencia al AnimationPlayer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
# Referencia al flash del disparo
@onready var muzzle_flash: GPUParticles3D = $Sketchfab_Scene/Muzzle

# Munición máxima del arma
@export var max_ammo = 12
# Munición actual del arma
var ammo = 12

# Función para reproducir animación 'idle'
func play_idle():
	# Si la animación actual es 'move' o 'idle'
	if anim_player.current_animation != "shoot" and anim_player.current_animation != "reload":
		anim_player.play("idle")

# Función para reproducir animación 'move'
func play_move():
	# Si la animación actual es 'move' o 'idle'
	if anim_player.current_animation != "shoot" and anim_player.current_animation != "reload":
		anim_player.play("move")

# Función para disparar
func shoot():
	if ammo > 0 and anim_player.current_animation != "reload":
		# Detiene la animación anterior y reproduce 'shoot'
		anim_player.stop()
		anim_player.play("shoot")
		# Reproduce el efecto de partículas
		muzzle_flash.restart()
		muzzle_flash.emitting = true
		# Decrementa la munición actual
		ammo -= 1

# Función para reproducir
func reload():
	if ammo < max_ammo and anim_player.current_animation != "reload":
		# Reproduce la animación, y no hace nada hasta que termine
		anim_player.stop()
		anim_player.play("reload")


# Cuando haya terminado una animación
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	# Si la animación finalizada es 'reload'
	if anim_name == "reload":
		ammo = max_ammo
	# Si la animación terminada es 'shoot' y no queda munición
	if anim_name == "shoot" and ammo <= 0:
		reload()
