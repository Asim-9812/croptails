extends NodeState


@export var character: NonPlayableCharacter
@export var animated_sprite_2d: AnimatedSprite2D
@export var navigation_agent_2d: NavigationAgent2D
@export var min_speed: float = 5.0
@export var max_speed: float = 10.0
@export var min_target_distance: float = 16.0

var speed : float
var max_target_attempts: int = 10
var has_movement_target: bool = false
var movement_target_request_id: int = 0

func _ready() -> void:
	navigation_agent_2d.velocity_computed.connect(on_safe_velocity_computed)
	
func setup_movement_target(request_id: int) -> void:
	await get_tree().physics_frame
	if request_id != movement_target_request_id:
		return
	
	set_movement_target()

func set_movement_target() -> void:
	var target_position: Vector2 = character.global_position
	
	for _attempt in range(max_target_attempts):
		target_position = NavigationServer2D.map_get_random_point(navigation_agent_2d.get_navigation_map(), navigation_agent_2d.navigation_layers, false)
		if character.global_position.distance_to(target_position) >= min_target_distance:
			break
	
	navigation_agent_2d.target_position = target_position
	
	speed = randf_range(min_speed, max_speed)
	has_movement_target = true

func _on_process(_delta : float) -> void:
	pass


func _on_physics_process(_delta : float) -> void:
	if !has_movement_target:
		return
	
	if navigation_agent_2d.is_navigation_finished():
		character.current_walk_cycle += 1
		set_movement_target()
		return 
	
	
	var next_path_position: Vector2 = navigation_agent_2d.get_next_path_position()
	var target_position: Vector2 = next_path_position
	
	if character.global_position.distance_to(next_path_position) < 1.0:
		target_position = navigation_agent_2d.target_position
	
	var target_direction: Vector2 = character.global_position.direction_to(target_position)
	
	var velocity : Vector2 = target_direction * speed
	
	if navigation_agent_2d.avoidance_enabled:
		animated_sprite_2d.flip_h = velocity.x < 0 
		navigation_agent_2d.velocity = velocity
	else:
		character.velocity = velocity
		character.move_and_slide()
	
	
func on_safe_velocity_computed(safe_velocity: Vector2) -> void :
	animated_sprite_2d.flip_h = safe_velocity.x < 0 
	character.velocity = safe_velocity
	character.move_and_slide()
	


func _on_next_transitions() -> void:
	if character.current_walk_cycle == character.walk_cycles:
		character.velocity = Vector2.ZERO
		transition.emit("Idle")


func _on_enter() -> void:
	animated_sprite_2d.play("walk")
	character.current_walk_cycle = 0
	has_movement_target = false
	movement_target_request_id += 1
	call_deferred("setup_movement_target", movement_target_request_id)


func _on_exit() -> void:
	movement_target_request_id += 1
	has_movement_target = false
	character.velocity = Vector2.ZERO
	animated_sprite_2d.stop()
