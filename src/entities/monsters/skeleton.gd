extends Entity

@export_category("Health and Damage")
@export var minimum_health :int = 2
@export var maximum_health :int = 4
@export_category("Movement")
@export var speed :float = 30
@export var lerp_speed :float = 10000
@export var entity_to_follow :Entity
@export var path_creation_cooldown :float = 0.2
@export var facing_threshold :float = 0.1

@onready var hitbox :Area2D = $Hitbox
@onready var animation_player :AnimationPlayer = $AnimationPlayer
@onready var timer :Timer = $Timer
@onready var navigation_agent_2d :NavigationAgent2D = $NavigationAgent2D
@onready var animation_tree = $AnimationTree


var direction :Vector2 = Vector2.ZERO
var last_direction :Vector2 = Vector2.ZERO

func _ready() -> void:
	if not is_instance_valid(entity_to_follow) :
		var nodes_in_player_group = get_tree().get_nodes_in_group("player")
		if nodes_in_player_group.is_empty() :
			entity_to_follow = null
		else :
			entity_to_follow = nodes_in_player_group[0]
	
	timer.wait_time = path_creation_cooldown
	
	hitbox.area_entered.connect(_on_area_entered)
	timer.timeout.connect(_on_timer_timeout)
	
	if max_health == 0 :
		max_health = randi_range(minimum_health, maximum_health)
	
	super()

func _on_area_entered(area :Area2D) -> void:
	if area.is_in_group("player_hurtbox") :
		take_damage(1)

func take_damage(value :float) -> void:
	if is_invincible:
		return
	
	super(value)
	
	if is_dead :
		return
	
	animation_tree.active = false
	
	if last_direction.x >= 0 :
		animation_player.play("take_damage_right")
	else :
		animation_player.play("take_damage_left")
	
	stun_duration = animation_player.current_animation_length + 0.2
	
	await stun(stun_duration)
	
	if is_dead :
		return
	
	animation_tree.active = true

func die() -> void:
	if is_dead == true :
		return
	
	super()
	
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	$HurtBox/CollisionShape2D.set_deferred("disabled", true)
	$SwordHurtBox/CollisionShape2D.set_deferred("disabled", true)
	
	animation_tree.active = false
	
	if last_direction.x >= 0 :
		animation_player.play("die_right")
	else :
		animation_player.play("die_left")
	
	await animation_player.animation_finished
	
	queue_free()

func _on_timer_timeout() :
	create_path()

func _physics_process(delta :float) -> void:
	if is_dead or is_stunned:
		return
	if navigation_agent_2d.is_navigation_finished() :
		direction = Vector2.ZERO
		return
	
	direction = to_local(navigation_agent_2d.get_next_path_position()).normalized()
	var direction_velocity :Vector2 = direction * speed
	
	if abs(direction.x) > facing_threshold :
		last_direction = direction
		var direction_vector :Vector2 = Vector2(direction.x, -direction.y)
		#BlendSpaces 1D
		animation_tree.set("parameters/StateMachine/MoveState/WalkState/blend_position", direction_vector.x)
		animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector.x)
		animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector.x)
	
	velocity = velocity.lerp(direction_velocity, clamp(lerp_speed * delta, 0, 1))
	
	move_and_slide()

func create_path() -> void :
	if not is_instance_valid(entity_to_follow) :
		return
	navigation_agent_2d.target_position = entity_to_follow.global_position
