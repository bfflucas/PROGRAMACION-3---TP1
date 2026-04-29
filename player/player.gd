extends CharacterBody2D

class_name CharacterPlayer

signal shoot(bullet_scene, direction, location)
signal player_dead

var BulletScene = preload("res://Bullet/bullet.tscn")

@onready var bullet_spawn_point: Marker2D = $BulletSpawnPoint
@onready var shoot_sound: AudioStreamPlayer2D = $ShootSound
@onready var reload_sound: AudioStreamPlayer2D = $ReloadSound

@export var speed = 160.0
@export var cantidad_balas := 5
@export var balas_mochila := 20
@export var vida_maxima := 5

var vida_actual := 5
var balas_arma := 5

func _ready():
	balas_arma = cantidad_balas
	vida_actual = vida_maxima
	print_ammo()

func _physics_process(_delta):
	var input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_bottom")
	velocity = input_direction * speed
	move_and_slide()
	#utilizo lo que me dice la documentacion

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			disparar()

	if event is InputEventMouseMotion:
		look_at(get_global_mouse_position())

	if event.is_action_pressed("reload"):
		recargar_arma()

func disparar():
	if balas_arma <= 0:
		print("Sin balas en el arma. Presiona R para recargar.")
		return

	balas_arma -= 1

	shoot_sound.play()
	shoot.emit(BulletScene, rotation, bullet_spawn_point.global_position)

	print_ammo()

func recargar_arma():
	if balas_arma == cantidad_balas:
		print("El arma ya esta llena.")
		return

	if balas_mochila <= 0:
		print("No quedan balas en la mochila.")
		return

	var balas_faltantes = cantidad_balas - balas_arma
	var balas_a_recargar = min(balas_faltantes, balas_mochila)

	balas_arma += balas_a_recargar
	balas_mochila -= balas_a_recargar

	reload_sound.play()
	print("Recargaste ", balas_a_recargar, " balas.")
	print_ammo()

func add_ammo(amount: int):
	balas_mochila += amount
	print("Agarraste municion: +", amount)
	print_ammo()

func print_ammo():
	print("Arma: ", balas_arma, "/", cantidad_balas, " | Mochila: ", balas_mochila)

func take_damage(amount: int):
	vida_actual -= amount
	print("Jugador recibio daño. Vida: ", vida_actual)

	if vida_actual <= 0:
		print("PERDISTE")
		player_dead.emit()
