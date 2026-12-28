extends Entity
class_name Player

@export_category("Movement")
@export var speed :int = 55
@export var lerp_speed :float = 10000

@onready var animation_tree :AnimationTree = $AnimationTree
@onready var playback :Variant = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var hit_box :Area2D = $HitBox
@onready var sprite_2d :Sprite2D = $Sprite2D

var input_vector :Vector2 = Vector2.ZERO
var direction_vector :Vector2 = Vector2.ZERO

func _ready() -> void :
	hit_box.area_entered.connect(_on_area_entered)
	
	super()

func take_damage(value :float) -> void :
	
	if is_invincible :
		return
	
	super(value)
	
	$HurtBoxDown/CollisionShape2D.set_deferred("disabled", true)
	$HurtBoxUp/CollisionShape2D.set_deferred("disabled", true)
	$HurtBoxRight/CollisionShape2D.set_deferred("disabled", true)
	$HurtBoxLeft/CollisionShape2D.set_deferred("disabled", true)
	
	if is_dead :
		return
	
	
	input_vector = Vector2.ZERO
	
	animation_tree.active = false
	
	sprite_2d.modulate = Color.DARK_RED
	
	await stun(default_stun_time)
	
	sprite_2d.modulate = Color.WHITE
	
	if is_dead :
		return
	
	animation_tree.active = true
	
	playback.start("MoveState")

func _physics_process(delta :float) -> void :
	if is_stunned :
		return
	
	var state :String = playback.get_current_node()
	
	if state == "MoveState" :
		move_state(delta)

	elif state == "AttackState" :
		attack_state(delta)

func _on_area_entered(area :Area2D) -> void :
	if not area.is_in_group("enemy_hurtbox") :
		return
	take_damage(0.5)

func die() -> void :
	super()
	queue_free() #(for now)

func move_state(delta :float) -> void :
	input_vector = Input.get_vector("left","right","up","down")
	
	var input_velocity :Vector2 = input_vector * speed
	
	if input_vector != Vector2.ZERO :
		direction_vector = Vector2(input_vector.x, -input_vector.y)
		animation_tree.set("parameters/StateMachine/MoveState/WalkState/blend_position", direction_vector)
		animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector)
		animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)
	
	velocity = velocity.lerp(input_velocity, clamp(lerp_speed * delta, 0, 1))
	
	if Input.is_action_just_pressed("attack") :
		playback.travel("AttackState")
	move_and_slide()

func attack_state(delta :float) -> void :
	input_vector = Vector2.ZERO
	
	velocity = velocity.lerp(Vector2.ZERO, clamp(lerp_speed * delta, 0, 1))
	move_and_slide()
