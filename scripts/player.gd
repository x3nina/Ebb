extends CharacterBody2D

const WALK_SPEED = 400.0
const DODGE_SPEED = 800.0
const VERTICAL_ANGLE = 30.0  # degrees to each side of straight up/down

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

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
