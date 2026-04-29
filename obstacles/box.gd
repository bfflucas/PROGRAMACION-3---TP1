extends CharacterBody2D

@export var push_speed := 120.0

var player = null
var being_pushed := false
var push_direction := Vector2.ZERO

@onready var raycast = $RayCast2D
@onready var drag_sound: AudioStreamPlayer2D = $DragSound

func _physics_process(_delta):
	if being_pushed and player != null:
		push_direction = (global_position - player.global_position).normalized()

		raycast.target_position = push_direction * 20
		raycast.force_raycast_update()

		if not raycast.is_colliding():
			velocity = push_direction * push_speed
			if not drag_sound.playing:
				drag_sound.play()
		else:
			velocity = Vector2.ZERO
			if drag_sound.playing:
				drag_sound.stop()
	else:
		velocity = Vector2.ZERO
		if drag_sound.playing:
				drag_sound.stop()

	move_and_slide()

func _on_detection_zone_body_entered(body):
	print("PLAYER ENTRO A LA CAJA:", body.name)
	if body.is_in_group("player"):
		player = body
		being_pushed = true

func _on_detection_zone_body_exited(body):
	print("PLAYER SALIO DE LA CAJA:", body.name)
	if body.is_in_group("player"):
		if body == player:
			player = null
			being_pushed = false
