class_name Item
extends Resource
@export var item_ID: int
@export var item_name: String
@export var path_to_scene: String
@export var throwable: bool

#abstract function
#need some way to check if item can be used, consumables can be used anytime, since helath is depliting cosntantly
func use(user: Node) -> void:
	pass
