class_name UndyneBarrier
extends Area2D

# "up", "down", "left" o "right" — de qué lado protege (informativo)
@export var direction_name: String = ""

@onready var _collision: CollisionShape2D = $CollisionShape2D

# Arranca en "true" a propósito: así la primera llamada a set_active(false) en
# _ready() cuenta como cambio y sí deshabilita la colisión.
var _active: bool = true

func _ready():
	monitoring = true
	monitorable = true
	area_entered.connect(_on_area_entered)
	set_active(false)

# Muestra/oculta la barrera Y activa/desactiva su colisión (un Area2D oculto
# sigue detectando colisiones en Godot).
func set_active(value: bool):
	if value == _active:
		return
	_active = value
	visible = value
	_collision.disabled = not value

# Una barrera inactiva tiene la colisión deshabilitada, así que solo bloquea
# cuando está activa.
func _on_area_entered(area: Area2D):
	if area is MinigameProjectile:
		area.queue_free()
