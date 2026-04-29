extends CharacterBody2D

@export var speed := 100.0
@export var stop_distance := 30.0
@export var damage := 1
@export var damage_cooldown := 1.0
@export var vida_maxima := 3
@export var aumento_velocidad_por_golpe := 25.0

var vida_actual := 3
var player = null
var chasing := false
var can_damage := true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	vida_actual = vida_maxima
	sprite.stop()

func _physics_process(_delta):
	if not chasing or player == null:
		velocity = Vector2.ZERO
		sprite.stop()
		move_and_slide()
		return

	var direction = player.global_position - global_position
	var distance = direction.length()

	if distance <= stop_distance:
		velocity = Vector2.ZERO
		sprite.stop()
	else:
		velocity = direction.normalized() * speed
		sprite.play("walk")

	move_and_slide()
	check_player_collision()

func check_player_collision():
	if not can_damage:
		return

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var body = collision.get_collider()

		if body != null and body.is_in_group("player"):
			if body.has_method("take_damage"):
				body.take_damage(damage)
				start_damage_cooldown()
			return

func start_damage_cooldown():
	can_damage = false
	await get_tree().create_timer(damage_cooldown).timeout
	can_damage = true

func _on_detection_zone_body_entered(body):
	print("ENTRO AL AREA:", body.name)
	if body.is_in_group("player"):
		player = body
		chasing = true

func _on_detection_zone_body_exited(body):
	print("SALIO DEL AREA:", body.name)
	if body.is_in_group("player"):
		if body == player:
			player = null
			chasing = false

func take_damage(amount: int):
	vida_actual -= amount
	speed += aumento_velocidad_por_golpe

	print("Vida enemigo: ", vida_actual)
	print("Velocidad enemigo: ", speed)

	if vida_actual == 2:
		sprite.modulate = Color.YELLOW
	elif vida_actual == 1:
		sprite.modulate = Color.RED
	elif vida_actual <= 0:
		queue_free()
