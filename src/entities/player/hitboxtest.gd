extends Area2D

var damage :float = 1.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area :Area2D) -> void:
	print("allo")
	if area.is_in_group("player_hurtbox"):
		print("touché")
