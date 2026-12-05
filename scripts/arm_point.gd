extends Marker2D
# blood splatter vfx!!!!
@export var offset_right := Vector2(7, -56) # coords roke ko aimas desno
@export var offset_left := Vector2(11, -52) # coords roke ko aimas levo
@export var splat_tilt := 0.05

@onready var blood_fx: AnimatedSprite2D = $BloodFX

const BULLET = preload("res://scenes/bullet.tscn") #bullet scene

func _ready() -> void:
	blood_fx.visible = false
	blood_fx.animation_finished.connect(func(): blood_fx.visible = false)

func fire(aim_dir: Vector2, side: String) -> void:
	if aim_dir == Vector2.ZERO:
		return

	var facing_left := side == "left"
	position = offset_left if facing_left else offset_right
	rotation = aim_dir.angle()

	var flip_y := -1.0 if facing_left else 1.0
	blood_fx.scale.y = flip_y * [0.5, -0.5].pick_random()
	blood_fx.rotation = randf_range(-splat_tilt, splat_tilt)

	blood_fx.visible = true
	blood_fx.frame = 0
	blood_fx.play("splat")
	
	var bullet_instance = BULLET.instantiate()
	get_tree().root.add_child(bullet_instance)
	bullet_instance.global_position = global_position
	bullet_instance.rotation = rotation
	
	
