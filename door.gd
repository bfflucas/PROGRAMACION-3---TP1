extends Area2D

signal level_completed
@onready var collision_shape = $CollisionShape2D
@onready var sprite = $Sprite2D

func _ready():
	body_entered.connect(_on_body_entered)
	var shape = collision_shape.shape

	if shape is RectangleShape2D and sprite.texture != null:
		var area_size = shape.size
		var texture_size = sprite.texture.get_size()

		sprite.scale = Vector2(
			area_size.x / texture_size.x,
			area_size.y / texture_size.y
		)

func _on_body_entered(body):
	if body.is_in_group("player"):
		level_completed.emit()
