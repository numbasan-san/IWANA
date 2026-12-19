class_name MinigameSoul
extends Area2D

# El "alma" del jugador, común a todos los minijuegos. Solo avisa de que algo la
# golpeó; Minigame decide qué hacer con la vida.
signal hit(damage: int)

func _ready():
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D):
	if area is MinigameProjectile:
		hit.emit(area.damage)
		area.queue_free()
