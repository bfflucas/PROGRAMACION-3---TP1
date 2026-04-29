extends Node2D

@onready var victory_label = $HUD/VictoryLabel
@onready var life_label = $HUD/LifeLabel
@onready var weapon_ammo_label = $HUD/WeaponAmmoLabel
@onready var backpack_ammo_label = $HUD/BackpackAmmoLabel
@onready var reload_message_label = $HUD/ReloadMessageLabel
var jugador = null
var blink_timer := 0.0

func _ready():
	get_tree().paused = false
	
	jugador = get_node_or_null("player")
	print("Nodo actual:", name)
	print("Hijos de game:")
	for child in get_children():
		print("-", child.name)

	print("Resultado de buscar player:", jugador)

	if jugador != null:
		jugador.shoot.connect(_on_player_shoot)
		jugador.player_dead.connect(_on_player_dead)
	else:
		print("NO se encontro el nodo player")
		
	$Door.level_completed.connect(_on_level_completed)
	victory_label.visible = false
	reload_message_label.visible = false
	actualizar_hud()
	
func _process(delta):
	actualizar_hud()	
	actualizar_mensaje_recarga(delta)

func _on_player_shoot(bullet_scene, direction, location):
	var bullet = bullet_scene.instantiate()
	add_child(bullet)
	bullet.global_position = location
	bullet.rotation = direction
	bullet.velocity = bullet.velocity.rotated(direction)
	actualizar_hud()

func _on_level_completed():
	print("GANASTE EL NIVEL")
	victory_label.visible = true
	victory_label.text = "Ganaste"
	get_tree().paused = true

func _on_player_dead():
	print("PERDISTE")
	victory_label.visible = true
	victory_label.text = "Perdiste"
	get_tree().paused = true

func actualizar_hud():
	if jugador == null:
		return

	life_label.text = "Vida: " + str(jugador.vida_actual) + "/" + str(jugador.vida_maxima)
	weapon_ammo_label.text = "Arma: " + str(jugador.balas_arma) + "/" + str(jugador.cantidad_balas)
	backpack_ammo_label.text = "Mochila: " + str(jugador.balas_mochila)

func actualizar_mensaje_recarga(delta):
	if jugador == null:
		return

	if jugador.balas_arma > 0:
		reload_message_label.visible = false
		blink_timer = 0.0
		return

	if jugador.balas_mochila > 0:
		reload_message_label.text = "Presiona R para recargar"
	else:
		reload_message_label.text = "Sin municion"

	blink_timer += delta
	if blink_timer >= 0.4:
		blink_timer = 0.0
		reload_message_label.visible = not reload_message_label.visible
