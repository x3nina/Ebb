class_name Enemy
extends CharacterBody2D
#hp, texture, damage, etc
@export var data: EnemyData
var hp: int
var is_dead: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hp = data.maxHP

func take_dmg(amount: int) -> void:
	hp -= amount
	print("Enemy hp: ", hp)
	if(hp <= 0):
		is_dead = true
		death()
	
func death() -> void:
	#death animation and stuff before
	queue_free()
	
	
