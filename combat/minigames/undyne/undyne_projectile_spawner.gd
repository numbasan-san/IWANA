class_name UndyneProjectileSpawner
extends Node2D

@export var projectile_scene: PackedScene
# "up", "down", "left" o "right" — de qué lado nace (informativo)
@export var direction_name: String = ""
@export var base_speed: float = 220.0
@export var speed_variance: float = 80.0
@export var damage: int = 1

# Crea un proyectil en este spawner viajando hacia el centro (0, 0). El sprite
# está dibujado apuntando hacia arriba, así que se gira según su dirección.
func spawn_projectile() -> MinigameProjectile:
	if not projectile_scene:
		push_error("UndyneProjectileSpawner | No hay projectile_scene asignada en " + name)
		return null
	var proj: MinigameProjectile = projectile_scene.instantiate()
	proj.position = position
	proj.direction = (Vector2.ZERO - position).normalized()
	proj.rotation = proj.direction.angle() + PI / 2.0
	proj.speed = base_speed + randf_range(-speed_variance, speed_variance)
	proj.damage = damage
	proj.origin_direction = direction_name
	get_parent().add_child(proj)
	return proj
