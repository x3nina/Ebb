extends CharacterBody2D


var last_direction = 0
var selected_slot = 0
var maxHP = 100
var hp = maxHP
const WALK_SPEED = 400.0
const DODGE_SPEED = 800.0
const VERTICAL_ANGLE = 30.0  # degrees to each side of straight up/down

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var inventory = get_node("Inventory")

var is_dodging: bool = false
var dodge_direction: Vector2 = Vector2.ZERO

func _ready() -> void:
	var frames: SpriteFrames = animated_sprite.sprite_frames
	for anim in frames.get_animation_names():
		for i in frames.get_frame_count(anim):
			var texture := frames.get_frame_texture(anim, i)
			if texture is AtlasTexture:
				texture.filter_clip = true

func _physics_process(delta: float) -> void:
	# While dodging, ignore movement input and keep the locked direction
	if is_dodging:
		velocity = dodge_direction * DODGE_SPEED
		move_and_slide()
		return

	var direction: Vector2 = Input.get_vector("left", "right", "up", "down")

	if direction == Vector2.ZERO:
		animated_sprite.play("idle")
	elif Input.is_action_just_pressed("dodge"):
		start_dodge(direction)
	else:
		animated_sprite.play("walk_" + get_direction_name(direction))

	velocity = direction * WALK_SPEED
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
			
	

func heal(amount: int) -> void:
	print(hp)
	var newHP = hp + amount
	if newHP >= maxHP:
		print("health is full")
		#just assign hp back to maxHP, in case we get cases like 99 or shite like that
		hp = maxHP
		return;
	hp = newHP
	

func start_dodge(direction: Vector2) -> void:
	is_dodging = true
	dodge_direction = direction.normalized()
	animated_sprite.play("dodge_" + get_direction_name(direction))
	await animated_sprite.animation_finished
	is_dodging = false

func get_direction_name(direction: Vector2) -> String:
	if abs(direction.x) <= abs(direction.y) * tan(deg_to_rad(VERTICAL_ANGLE)):
		return "down" if direction.y > 0 else "up"
	else:
		return "right" if direction.x > 0 else "left"
