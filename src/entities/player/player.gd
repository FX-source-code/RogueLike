extends Entity

@export_category("Movement")
@export var speed :int = 55
@export var lerp_speed :float = 10000

@onready var animation_tree :AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback

var input_vector :Vector2 = Vector2.ZERO
var direction_vector :Vector2 = Vector2.ZERO


func _physics_process(delta :float) -> void:
	var state = playback.get_current_node()
	
	if state == "MoveState" :
		input_vector = Input.get_vector("left","right","up","down")
		
		var input_velocity = input_vector * speed
		
		if input_vector != Vector2.ZERO:
			direction_vector = Vector2(input_vector.x, -input_vector.y)
			animation_tree.set("parameters/StateMachine/MoveState/WalkState/blend_position", direction_vector)
			animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector)
			animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)
		
		velocity = velocity.lerp(input_velocity, clamp(lerp_speed * delta, 0, 1))
		
		if Input.is_action_just_pressed("attack") :
				playback.travel("AttackState")
		
		move_and_slide()

	elif state == "AttackState":
		input_vector = Vector2.ZERO
		
		velocity = velocity.lerp(Vector2.ZERO, clamp(lerp_speed * delta, 0, 1))
		move_and_slide()
