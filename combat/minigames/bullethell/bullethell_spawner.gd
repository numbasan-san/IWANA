class_name BullethellSpawner
extends Node2D

# Genera proyectiles a lo largo del borde donde está colocado (el superior).
# Todo es ajustable desde el Inspector.

@export var projectile_scene: PackedScene = preload("res://combat/minigames/bullethell/bullethell_projectile.tscn")
@export var spawn_width: float = 400.0
@export var damage: int = 1

@export_group("Velocidad")
@export var min_speed: float = 110.0
@export var max_speed: float = 280.0

@export_group("Ángulo")
# Los disparos normales salen hacia abajo con un ángulo aleatorio de ±esto
@export var max_angle_degrees: float = 55.0
# Probabilidad (0-1) de que un disparo apunte al alma en vez de caer libre
@export_range(0.0, 1.0) var aimed_chance: float = 0.25
@export var aimed_jitter_degrees: float = 12.0

@export_group("Tamaño")
@export var min_scale: float = 0.8
@export var max_scale: float = 1.4

@export_group("Ráfagas")
# Probabilidad (0-1) de que el disparo sea una ráfaga de 2 a 3 proyectiles
@export_range(0.0, 1.0) var burst_chance: float = 0.2
@export var burst_spacing: float = 30.0

# Genera un disparo (o una ráfaga). "target" es la posición del alma (en el
# mismo espacio local); bounds_half_size y max_bounces configuran los rebotes.
func spawn_wave(target: Vector2, bounds_half_size: Vector2, max_bounces: int) -> void:
	if not projectile_scene:
		push_error("BullethellSpawner | No hay projectile_scene asignada")
		return
	var count := randi_range(2, 3) if randf() < burst_chance else 1
	var center_x := randf_range(-spawn_width / 2.0, spawn_width / 2.0)
	for i in count:
		var offset_x := (i - (count - 1) / 2.0) * burst_spacing
		_spawn_one(Vector2(center_x + offset_x, 0.0), target, bounds_half_size, max_bounces)

func _spawn_one(offset: Vector2, target: Vector2, bounds_half_size: Vector2, max_bounces: int) -> void:
	var proj: MinigameProjectile = projectile_scene.instantiate()
	proj.position = position + offset
	
	if randf() < aimed_chance:
		var jitter := deg_to_rad(randf_range(-aimed_jitter_degrees, aimed_jitter_degrees))
		proj.direction = (target - proj.position).normalized().rotated(jitter)
	else:
		proj.direction = Vector2.DOWN.rotated(deg_to_rad(randf_range(-max_angle_degrees, max_angle_degrees)))
	
	proj.speed = randf_range(min_speed, max_speed)
	proj.scale = Vector2.ONE * randf_range(min_scale, max_scale)
	proj.damage = damage
	proj.origin_direction = "up"
	proj.bounds_half_size = bounds_half_size
	proj.bounces_left = randi_range(mini(1, max_bounces), max_bounces)
	get_parent().add_child(proj)
