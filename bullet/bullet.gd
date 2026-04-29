extends Area2D

@export var speed = 500.0
@export var damage := 1
var velocity = Vector2.ZERO

func _ready():
	velocity = Vector2.RIGHT * speed
	queue_redraw()
	connect("body_entered", _on_body_entered)
	
	
func _physics_process(delta):
	position += velocity * delta

func _draw():
	draw_circle(Vector2.ZERO, 3, Color.WHITE)

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
	#para que se destruya cuando choque algo
	
	
