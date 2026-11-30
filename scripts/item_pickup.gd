extends Area2D
@export var item: Item
@onready var icon_sprite: Sprite2D = $SpriteIcon


var nearby_body: Node2D = null
var can_pick_up: bool = false

func _ready() -> void:
	ItemIcons.register_from_sprite(item.item_ID,icon_sprite)


	
func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		can_pick_up = true
		print("item can be picked up")


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		can_pick_up = false
		print("item can no longer be picked up")
