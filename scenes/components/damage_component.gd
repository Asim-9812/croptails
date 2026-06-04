class_name DamageComponent
extends Node2D

@export var maximum_damage = 1
@export var current_damage = 0

signal max_damage_reached

func apply_damage(damage:int) -> void:
	current_damage = clamp(current_damage + damage,0,maximum_damage)
	
	if current_damage == maximum_damage:
		max_damage_reached.emit()
