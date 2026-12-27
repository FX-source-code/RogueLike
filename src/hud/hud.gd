extends CanvasLayer

@export var full_heart :Texture2D
@export var half_heart :Texture2D
@export var empty_heart :Texture2D

@export var player :Player

@onready var heart_container :HBoxContainer = $HeartContainer

func _ready():
	if not is_instance_valid(player) :
		player = get_tree().get_first_node_in_group("player")
	
	update(player.health, player.max_health)
	
	player.damage_taken.connect(process_update)
	player.health_healed.connect(process_update)
	player.max_health_increased.connect(process_update)
	player.max_health_decreased.connect(process_update)

func process_update(_first_value :float, _second_value :float) :
	update(player.health, player.max_health)

func update(health :float, max_health :float) :
	for children :TextureRect in heart_container.get_children() :
		children.queue_free()
	
	var numbers_of_full_hearts :int = int(health)
	
	for i in numbers_of_full_hearts :
		add_heart(full_heart)
	
	if health - numbers_of_full_hearts > 0 :
		add_heart(half_heart)
	
	for i in range(max_health - ceil(health)) :
		add_heart(empty_heart)

func add_heart(texture :Texture2D) :
	var texture_rect :TextureRect = TextureRect.new()
		
	texture_rect.texture = texture
		
	heart_container.add_child(texture_rect)
