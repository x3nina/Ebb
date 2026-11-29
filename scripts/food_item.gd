class_name FoodItem 
extends Item

@export var heal_amount: int

func use(user: Node) -> void:
	if user.has_method("heal"):
		print("item used")
		user.heal(heal_amount)
