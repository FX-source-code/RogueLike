extends Camera2D

@export var room :Room
@export var player :Player

func _ready() -> void :
	if not is_instance_valid(player) :
		player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta :float) -> void :
	if not is_instance_valid(room) or not is_instance_valid(player):
		return
	
	var half_screen :Vector2 = get_viewport_rect().size / 2
	
	verify_axis(half_screen)
	

func verify_axis(half_screen :Vector2) -> void :
	if room.bounds.size.x <= get_viewport_rect().size.x :
		position.x = room.bounds.get_center().x
	else :
		position.x = clamp(player.position.x, room.bounds.position.x + half_screen.x, room.bounds.end.x - half_screen.x)
	
	if room.bounds.size.y <= get_viewport_rect().size.y :
		position.y = room.bounds.get_center().y
	else :
		position.y = clamp(player.position.y, room.bounds.position.y + half_screen.y, room.bounds.end.y - half_screen.y)
