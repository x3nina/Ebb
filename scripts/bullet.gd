extends Node2D
@export var bullet: Bullet

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += transform.x * bullet.speed * delta
	

func _on_body_entered(body: Node2D) -> void:
		#enemey check
		if body is CharacterBody2D:
			print("body_entered fired: ", body.name)
			body.take_dmg(bullet.damage)
			destroy()
		#wall check 
		#object check (if collided with rock or someshit)
func destroy():
	queue_free()
#destroy bullet when it leaves the screen
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
