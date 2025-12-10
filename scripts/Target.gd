extends StaticBody3D

const TARGET_HEALTH = 1
const TARGET_RESPAWN_TIME = 14

var current_health = TARGET_HEALTH
var broken_target_holder
var target_collition_shape
var target_respawn_timer = 0

@export var destroyed_target: PackedScene

func _ready():
	broken_target_holder = get_parent().get_node("Broken_Target_Holder")
	target_collition_shape = $Collision_Shape
	
func _physics_process(delta):
	if target_respawn_timer > 0:
		target_respawn_timer -= delta
		
		if target_respawn_timer <= 0:
			for child in broken_target_holder.get_children():
				child.queue_free()
			target_collition_shape.disabled = false
			visible = true
			current_health = TARGET_HEALTH
			
func bullet_hit(damage, bullet_transform):
	current_health -= damage
	if current_health <= 0:
		var clone = destroyed_target.instantiate()
		broken_target_holder.add_child(clone)
		
		for rigid in clone.get_children():
			if rigid is RigidBody3D:
				var center_in_rigid_space = broken_target_holder.global_transform.origin - rigid.global_transform.origin
				var direction = (rigid.transform.origin - center_in_rigid_space).normalized()
				rigid.apply_impulse(center_in_rigid_space, direction * 12 * damage)
		target_respawn_timer = TARGET_RESPAWN_TIME
		target_collition_shape.disabled = true
		visible = false
