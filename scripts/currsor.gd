extends Node


# Load the custom images for the mouse cursor.
var spritesheet = load("res://assets/cursors.png")


func _ready():
	# Changes only the arrow shape of the cursor.
	# This is similar to changing it in the project settings.
	var cursor_atlas = AtlasTexture.new()
	cursor_atlas.atlas = spritesheet
	cursor_atlas.region = Rect2(0,0,32,32)
	Input.set_custom_mouse_cursor(cursor_atlas)
	

	
