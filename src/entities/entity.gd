class_name Entity

extends CharacterBody2D

signal max_health_increased
signal max_health_decreased
signal health_healed
signal damage_taken
signal death
@export var max_health :float
var health :float
var is_dead :bool = false
var invincibility :bool = false
var is_stunned :bool = false
