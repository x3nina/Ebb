extends CharacterBody2D

var selected_slot = 0
var maxHP = 100
var hp = maxHP
var scroll_cooldown: float = 0

const WALK_SPEED = 400.0
const RUN_SPEED = 650.0
const RUN_ANIM_SPEED = 1.3 # sped up walk animation for running up and down
const DODGE_SPEED = 800.0
const VERTICAL_ANGLE = 30.0  # degrees to each side of straight up/down
const KNOCKBACK_SPEED = 300.0 # knockback when shooting
const KNOCKBACK_DECAY = 1500.0
const SCROLL_DELAY = 0.15 #number of ms before the user can scroll again

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player_interact_zone: Area2D = $InteractArea
@onready var inventory = get_node("Inventory")
@onready var arm_point: Marker2D = $ArmPoint

var is_dodging: bool = false
var dodge_direction: Vector2 = Vector2.ZERO

var is_shooting: bool = false
var shoot_side: String = "right"
var knockback: Vector2 = Vector2.ZERO

var is_picking_up: bool = false

var cursor_spritesheet = load("res://assets/cursors.png")

func _ready() -> void:
	var frames: SpriteFrames = animated_sprite.sprite_frames
	for anim in frames.get_animation_names():
		for i in frames.get_frame_count(anim):
			var texture := frames.get_frame_texture(anim, i)
			if texture is AtlasTexture:
				texture.filter_clip = true
	animated_sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	animated_sprite.speed_scale = 1.0

	if is_picking_up:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if is_dodging:
		velocity = dodge_direction * DODGE_SPEED
		move_and_slide()
		return

	var is_aiming: bool = Input.is_action_pressed("aim")
	var is_running: bool = Input.is_action_pressed("run")
	var can_move: bool = not is_aiming and not is_shooting
	var direction: Vector2 = Vector2.ZERO
	if can_move:
		direction = Input.get_vector("left", "right", "up", "down")

	if direction != Vector2.ZERO and Input.is_action_just_pressed("dodge"):
		start_dodge(direction)
	elif is_aiming and not is_shooting and Input.is_action_just_pressed("shoot"):
		start_shoot()

	elif not is_shooting:
		if is_aiming:
			play_if_changed("aim_" + get_aim_side())
			change_cursor(1)
		elif direction == Vector2.ZERO:
			play_if_changed("idle")
			change_cursor(0)
		elif is_running:
			var dir_name: String = get_direction_name(direction)
			if dir_name == "up" or dir_name == "down":
				play_if_changed("walk_" + dir_name)
				animated_sprite.speed_scale = RUN_ANIM_SPEED
			else:
				play_if_changed("run_" + dir_name)
		else:
			play_if_changed("walk_" + get_direction_name(direction))

	var speed: float = RUN_SPEED if is_running else WALK_SPEED
	knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
	velocity = direction * speed + knockback
	move_and_slide()

#for mouse cooldown
func _process(delta:float) -> void:
	if scroll_cooldown > 0.0:
		scroll_cooldown -= delta

#handle player input (i understand InputMap now :)
func _input(event):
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
	if Input.is_action_just_pressed("item_pickup") and not is_picking_up and not is_dodging and not is_shooting:
		#check the surronding area around the player's area2D for items
		#if we find an item then add it to the inventory
		for body in player_interact_zone.get_overlapping_areas():
			if body.is_in_group("item"):
				#avoid double pickups
				if body.is_queued_for_deletion():
					continue
				if inventory.add_item(body.item):
					#if item was able to be picked up destroy the item
					body.queue_free()
					start_pickup()
					break #add only one item at a time

	inventory_ui.select_item(selected_slot);
	if Input.is_action_just_pressed("item_drop"):
		#ignore input, if slot is null, otherwise game will go boom :(
		if(inventory.inventory_array[selected_slot] != null):
			inventory.drop_item(selected_slot,global_position)
			print("drop item")

	#check if cooldown is over, before switching slots
	if scroll_cooldown > 0.0:
		return
	if Input.is_action_just_pressed("switch_itemleft"):
		selected_slot = wrapi(selected_slot - 1,0,5)
		#scroll cooldown, otherwise it will skip some slots
		if event is InputEventMouseButton:
			scroll_cooldown = SCROLL_DELAY

	if Input.is_action_just_pressed("switch_itemright"):
		selected_slot = wrapi(selected_slot + 1, 0 , 5)
		if event is InputEventMouseButton:
			scroll_cooldown = SCROLL_DELAY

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
	knockback = Vector2.ZERO
	dodge_direction = direction.normalized()
	animated_sprite.play("dodge_" + get_direction_name(direction))
	await animated_sprite.animation_finished
	is_dodging = false

func get_direction_name(direction: Vector2) -> String:
	if abs(direction.x) <= abs(direction.y) * tan(deg_to_rad(VERTICAL_ANGLE)):
		return "down" if direction.y > 0 else "up"
	else:
		return "right" if direction.x > 0 else "left"

func get_aim_side() -> String:
	return "right" if get_global_mouse_position().x >= global_position.x else "left"

func play_if_changed(anim_name: String) -> void:
	if animated_sprite.animation != anim_name:
		animated_sprite.play(anim_name)

func start_shoot() -> void:
	is_shooting = true
	shoot_side = get_aim_side()
	var shot_direction: Vector2 = (get_global_mouse_position() - global_position).normalized()
	knockback = -shot_direction * KNOCKBACK_SPEED
	animated_sprite.play("shoot_" + shoot_side)
	arm_point.fire(shot_direction, shoot_side)

func start_pickup() -> void:
	is_picking_up = true
	knockback = Vector2.ZERO
	animated_sprite.play("pickup")

func change_cursor(type: int):
	var cursor_atlas = AtlasTexture.new()
	cursor_atlas.atlas = cursor_spritesheet
	# 0 => point, 1 => crosshair
	if type == 0:
		cursor_atlas.region = Rect2(0,0,32,32)
	else:
		cursor_atlas.region = Rect2(32,0,32,32)
	Input.set_custom_mouse_cursor(cursor_atlas)

func _on_animation_finished() -> void:
	if animated_sprite.animation.begins_with("shoot_"):
		is_shooting = false
	elif animated_sprite.animation == "pickup":
		is_picking_up = false
