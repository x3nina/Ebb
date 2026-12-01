class_name PlayerInventory
extends Node

var inventory_ui
const MAX_SLOTS = 5
var inventory_array: Array[Item] = [null, null, null, null, null]


func add_item(item: Item, slot_index: int) -> bool:
	#put the item into the selected index:
	if inventory_array[slot_index] == null:
		inventory_array[slot_index] = item
		inventory_ui.update_inventory(slot_index,item.item_ID)
		return true
	else:
		#if the selected slot is not free, find first slot that is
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
	#retrive the item before deleting it from the inventory
	var item = inventory_array[index]
	destroy_item(index)
	var item_scene = load(item.path_to_scene) as PackedScene
	
	if(item_scene == null):
		return
	
	var item_spawn = item_scene.instantiate()
	#add the item to group so it can be picked up again by the player
	item_spawn.add_to_group("item")
	#add offset so player does no immediately pick up the item
	#offest is defined as a circle around the player 
	#generate random offset 
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	item_spawn.get_node("CollisionShape2D")
	#minimum distance, ka je lahko item stran od playerja
	var minimum_distance = 40
	#max distance ka je lahko stran od playerja
	var max_radius = 125
	var final_offset = Vector2.ZERO
	
	#check if item is overlaping with another itemp
	#keep trying to find a position for the item to spawn at
	#slight chance of being an infinite loop if the player has a lot of items around him
	var can_spawn = false
	while(can_spawn == false):
		var angle := rng.randf_range(0, TAU)
		var radius := rng.randf_range(minimum_distance, max_radius)  
		var test_offset := Vector2(cos(angle), sin(angle)) * radius
		var test_position = player_position + test_offset
		can_spawn = true
		#check if the item can spawn, by comparing distances to other spawned items
		for spawned_item in get_tree().get_nodes_in_group("item"):
			if test_position.distance_to(spawned_item.global_position) < 25.0:
				can_spawn = false
				break
		#if we get here item can be spawned
		if(can_spawn):
			final_offset = test_offset
			
	item_spawn.global_position = player_position + final_offset
	get_tree().current_scene.add_child(item_spawn)
		


	
	
	
