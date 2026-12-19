class_name GalagaPlayerBullet
extends Area2D

# Bala del jugador en el Galaga: sube en línea recta y daña al primer enemigo que
# toque. No extiende MinigameProjectile a propósito: así el alma no la detecta
# como un golpe.

@export var speed: float = 420.0
@export var damage: int = 1

# Se destruye al subir más arriba de esta coordenada Y (la fija galaga.gd)
var top_limit: float = -300.0

var _spent: bool = false

func _ready():
	monitoring = true
	area_entered.connect(_on_area_entered)

func _physics_process(delta):
	position.y -= speed * delta
	if position.y < top_limit:
		queue_free()

func _on_area_entered(area: Area2D):
	if _spent:
		return
	if area is GalagaEnemy:
		_spent = true
		area.take_damage(damage)
		queue_free()
