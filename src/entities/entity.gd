class_name Entity

extends CharacterBody2D

signal max_health_increased(max_health :float, value :float)
signal max_health_decreased(max_health :float, value :float)
signal health_healed(health :float, value :float)
signal damage_taken(health :float, value :float)
signal death

@export_category("Health")
@export var max_health :float = 0
@export_category("Stun and Invincibility")
@export var default_invincible_time :float = 1.7
@export var default_stun_time :float = 0.5
@export var default_stun_attack_time :float = 0.5

var health :float
var is_dead :bool = false
var is_invincible :bool = false
var is_stunned :bool = false

func _ready() -> void :
	health = max_health

func invincible(time :float) -> void :
	is_invincible = true
	await get_tree().create_timer(time).timeout
	is_invincible = false

func stun(time :float) -> void :
	is_stunned = true
	await get_tree().create_timer(time).timeout
	is_stunned = false

func take_damage(value :float) -> void :
	if is_invincible or is_dead :
		return
	
	health -= value
	
	if health <= 0 :
		health = 0
		damage_taken.emit(0, value)
		die()
		return
	
	damage_taken.emit(health, value)
	
	invincible(default_invincible_time)

func decrease_max_health(value :float) -> void :
	if is_dead :
		return
	max_health -= value
	if health > max_health :
		health = max_health
	
	if max_health <= 0 :
		health = 0
		max_health_decreased.emit(0, value)
		die()
		return
	
	max_health_decreased.emit(max_health, value)
	
	invincible(default_invincible_time)

func increase_max_health(value :float) -> void :
	if is_dead :
		return
	max_health += value
	max_health_increased.emit(max_health, value)

func heal(value :float) -> void :
	if is_dead :
		return
	health += value
	
	if health > max_health :
		health = max_health
	
	health_healed.emit(health, value)

func die() -> void :
	if is_dead :
		return
	
	is_dead = true
	death.emit()
