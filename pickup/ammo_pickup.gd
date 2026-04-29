extends Area2D

@export var cantidad_balas := 10

@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body is CharacterPlayer:
		body.add_ammo(cantidad_balas)
		sprite.visible = false
		collision_shape.set_deferred("disabled", true)
		pickup_sound.play()
		await pickup_sound.finished #que termine de sonar 
		queue_free()
