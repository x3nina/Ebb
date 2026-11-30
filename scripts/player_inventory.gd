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
	#offest is defined as a circle around the player 
	#generate random offset 
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	#minimum distance, ka je lahko item stran od playerja
	var minimum_distance = 40
	#max distance ka je lahko stran od playerja
	var max_radius = 125
	var angle := rng.randf_range(0, TAU)
	var radius := rng.randf_range(minimum_distance, max_radius)  
	var offset := Vector2(cos(angle), sin(angle)) * radius

	item_spawn.global_position = player_position + offset
	get_tree().current_scene.add_child(item_spawn)
		


	
	
	
