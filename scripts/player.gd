extends CharacterBody2D

const SPEED = 400.0
var last_direction = 0
var selected_slot = 0
var maxHP = 100
var hp = maxHP
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var inventory = get_node("Inventory")

func _physics_process(delta: float) -> void:
	# Get the input direction from the movement actions (WASD / Arrow keys)
	var direction : Vector2 = Vector2.ZERO
	direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	
	
	
	
	# play animations
	if direction.x == 0 && direction.y == 0:
		animated_sprite.flip_h = false
		animated_sprite.play("idle")
	else:
		# flip sprite left & right
		if direction.x != 0:
			last_direction = direction.x
		animated_sprite.flip_h = last_direction < 0
		animated_sprite.play("moving")
		
	
	velocity = direction * SPEED

	move_and_slide()
	
#handle player input (maybe Inputmap, i dont understand it currenlty and i'm to lazy too read it)
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var inventory_ui = get_tree().get_first_node_in_group("inventoryUI")
		if Input.is_action_just_pressed("select_item1"):
			selected_slot = 0
		if Input.is_action_just_pressed("select_item2"):
			selected_slot = 1
		if Input.is_action_just_pressed("select_item3"):
			selected_slot = 2
		if Input.is_action_just_pressed("select_item4"):
			selected_slot = 3
		if Input.is_action_just_pressed("select_item5"):
			selected_slot = 4
		
		if Input.is_action_just_pressed("use_item"):
			if(inventory.inventory_array[selected_slot] != null):
				inventory.use_item(selected_slot,self)
		
		inventory_ui.select_item(selected_slot);
		if Input.is_action_just_pressed("item_drop"):
			#ignore input, if slot is null, otherwise game will go boom :(
			if(inventory.inventory_array[selected_slot] != null):
				inventory.drop_item(selected_slot,global_position)
				print("drop item")
		if Input.is_action_just_pressed("switch_itemleft"):
			selected_slot = wrapi(selected_slot - 1,0,4)
		if Input.is_action_just_pressed("switch_itemright"):
			selected_slot = wrapi(selected_slot + 1, 0 , 4)
			
		#removed for now
		#if Input.is_action_just_pressed("itemdrop"):
			#var mouse_position = get_global_mouse_position()
			#ignore input, if slot is null, otherwise game will go boom :(
			#if(inventory.inventory_array[selected_slot] != null):
				#inventory.throw_item(selected_slot,global_position,mouse_position);

func heal(amount: int) -> void:
	print(hp)
	var newHP = hp + amount
	if newHP >= maxHP:
		print("health is full")
		#just assign hp back to maxHP, in case we get cases like 99 or shite like that
		hp = maxHP
		return;
	hp = newHP
	
