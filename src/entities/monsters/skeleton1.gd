extends Entity
class_name Skeleton1

@export_category("Health and Damage")
@export var minimum_health :int = 2
@export var maximum_health :int = 4
@export_category("Movement")
@export var speed :float = 30
@export var lerp_speed :float = 10000
@export var entity_to_follow :Entity
@export var path_creation_cooldown :float = 0.2
@export var facing_threshold :float = 0.1
@export_category("Attack")
@export var target :Entity
@export var attack_cooldown_duration :float = 1.0
@export var attack_range :float = 14.0

@onready var hitbox :Area2D = $Hitbox
@onready var sword_hurt_box :Area2D = $SwordHurtBox
@onready var animation_player :AnimationPlayer = $AnimationPlayer
@onready var timer :Timer = $Timer
@onready var navigation_agent_2d :NavigationAgent2D = $NavigationAgent2D
@onready var animation_tree :AnimationTree = $AnimationTree
@onready var playback :AnimationNodeStateMachinePlayback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var self_collision_shape_2d :CollisionShape2D = $HurtBox/CollisionShape2D
@onready var sword_collision_shape_2d :CollisionShape2D = $SwordHurtBox/CollisionShape2D
@onready var hitbox_collision_shape_2d :CollisionShape2D = $Hitbox/CollisionShape2D
@onready var sprite_2d :Sprite2D = $Sprite2D


var direction :Vector2 = Vector2.ZERO
var last_direction :Vector2 = Vector2.ZERO
var can_attack :bool = true
var want_attack :bool = false

func _ready() -> void :
	if not is_instance_valid(entity_to_follow) :
		entity_to_follow = get_tree().get_first_node_in_group("player")
	
	if not is_instance_valid(target) :
		target = get_tree().get_first_node_in_group("player")
	
	timer.wait_time = path_creation_cooldown
	
	hitbox.area_entered.connect(_on_area_entered)
	timer.timeout.connect(_on_timer_timeout)
	
	if max_health == 0 :
		max_health = randi_range(minimum_health, maximum_health)
	
	super()

func _on_area_entered(area :Area2D) -> void :
	if not area.is_in_group("player_hurtbox") :
		return
	take_damage(1)

func take_damage(value :float) -> void :
	if is_invincible :
		return
	
	super(value)
	
	self_collision_shape_2d.set_deferred("disabled", true)
	sword_collision_shape_2d.set_deferred("disabled", true)
	
	if is_dead :
		return
	
	animation_tree.active = false
	
	sprite_2d.modulate = Color.DARK_RED
	
	if last_direction.x >= 0 :
		animation_player.play("take_damage_right")
	else :
		animation_player.play("take_damage_left")
	
	var stun_duration :float = animation_player.current_animation_length + 0.2
	
	await stun(stun_duration)
	
	if is_dead :
		return
	
	self_collision_shape_2d.set_deferred("disabled", false)
	
	sprite_2d.modulate = Color.WHITE
	
	animation_tree.active = true
	
	playback.start("MoveState")

func die() -> void :
	if is_dead == true :
		return
	
	super()
	
	hitbox_collision_shape_2d.set_deferred("disabled", true)
	self_collision_shape_2d.set_deferred("disabled", true)
	sword_collision_shape_2d.set_deferred("disabled", true)
	
	animation_tree.active = false
	
	if last_direction.x >= 0 :
		animation_player.play("die_right")
	else :
		animation_player.play("die_left")
	
	await animation_player.animation_finished
	
	queue_free()

func _on_timer_timeout() -> void :
	create_path()

func _physics_process(delta :float) -> void :
	if is_dead or is_stunned :
		return
	
	var state :String = playback.get_current_node()
	
	want_attack = is_instance_valid(target) and global_position.distance_to(target.global_position) <= attack_range
	
	if state == "AttackState" :
		direction = Vector2.ZERO
		
		velocity = velocity.lerp(Vector2.ZERO, clamp(lerp_speed * delta, 0, 1))
		move_and_slide()
		
		if last_direction.x < 0 :
			sword_hurt_box.position = Vector2(-8.0, -4.0)
		else :
			sword_hurt_box.position = Vector2(8.0, -4.0)
		
		return
	
	if can_attack and want_attack :
		var direction_to_vector :Vector2 = global_position.direction_to(target.global_position)
		face(direction_to_vector)
		
		playback.travel("AttackState")
		start_cooldown()
		return
	
	if navigation_agent_2d.is_navigation_finished() :
		direction = Vector2.ZERO
		return
	
	direction = to_local(navigation_agent_2d.get_next_path_position()).normalized()
	var direction_velocity :Vector2 = direction * speed
	
	if state == "MoveState" :
		face(direction)
		
		velocity = velocity.lerp(direction_velocity, clamp(lerp_speed * delta, 0, 1))
		move_and_slide()


func create_path() -> void :
	if not is_instance_valid(entity_to_follow) :
		return
	navigation_agent_2d.target_position = entity_to_follow.global_position

func start_cooldown() -> void :
	can_attack = false
	await get_tree().create_timer(attack_cooldown_duration + animation_player.get_animation("attack_left").length).timeout
	can_attack = true

func face(dir :Vector2) -> void :
	if abs(dir.x) > facing_threshold :
		last_direction = dir
		var direction_vector :Vector2 = Vector2(dir.x, -dir.y)
		#BlendSpaces 1D
		animation_tree.set("parameters/StateMachine/MoveState/WalkState/blend_position", direction_vector.x)
		animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector.x)
		animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector.x)
