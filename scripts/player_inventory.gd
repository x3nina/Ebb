class_name PlayerInventory
extends Node

var inventory_ui
const MAX_SLOTS = 5
var inventory_array: Array[Item] = [null, null, null, null, null]


func add_item(item: Item) -> bool:
	for i in inventory_array.size():
		if inventory_array[i] == null:
			inventory_array[i] = item
			#update the inventory hotbar when a new item gets added
			inventory_ui.update_inventory(i,item.item_ID)
			return true
	print("inventory is full") 
	return false
	
func destroy_item(index: int) -> void:
	#remove the icon from the hotbar
	inventory_ui.remove_texture(index)
	inventory_array[index] = null
	
func use_item(index: int, player: Node) -> void:
	var item = inventory_array[index]
	item.use(player)
	#some items will need to be checked if they were used, before deciding to destroy them
	destroy_item(index)
	
	
	
func drop_item(index: int, player_position: Vector2) -> void:
	#retrive the item before delting it from the inventory
	var item = inventory_array[index]
	destroy_item(index)
	var item_scene = load(item.path_to_scene) as PackedScene
	if(item_scene == null):
		return
	
	var item_spawn = item_scene.instantiate()
	#add offset so player does no immediately pick up the item
	#generate random offset 
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var randomX = rng.randi_range(-80,80);
	var randomY = rng.randi_range(-150,150);
	
	item_spawn.global_position = player_position + Vector2(randomX + 10,randomY + 10)
	get_tree().current_scene.add_child(item_spawn)
		

func throw_item(index: int, player_position: Vector2, mouse_position: Vector2) -> void:
	var item = inventory_array[index]
	if(inventory_array[index] != null):
		inventory_array[index] = null
	inventory_ui.remove_texture(index)
	var item_throw_scene = load(item.path_to_scene) as PackedScene
	if(item_throw_scene == null):
		return
	var item_throw_spawn = item_throw_scene.instantiate()
	item_throw_spawn.global_position = player_position
	get_tree().current_scene.add_child(item_throw_spawn)
	var direction = (mouse_position - item_throw_spawn.global_position)
	item_throw_spawn.throw(direction)
	
	
	
