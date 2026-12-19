extends Minigame

# Galaga: la nave (el alma) se mueve por la arena con las flechas y dispara hacia
# arriba. Los enemigos entran por arriba con distintos patrones (ver enemy.gd),
# disparan y pueden embestir. Se gana sobreviviendo survival_time segundos; cada
# enemigo destruido suma puntos.

@export var soul_speed: float = 170.0
# Límites donde se mueve el alma (ya descontado el radio del alma, 8 px).
# Coinciden con el interior de wall1..wall4 de galaga.tscn.
@export var arena_min: Vector2 = Vector2(-248, -287)
@export var arena_max: Vector2 = Vector2(157, 253)
@export var soul_start: Vector2 = Vector2(-45, 220)

@export_group("Disparo del jugador")
# Acción que dispara. "ui_accept" (Espacio/Enter) existe en todo proyecto Godot.
@export var shoot_action: StringName = &"ui_accept"
# Si es true dispara solo, sin pulsar nada
@export var auto_fire: bool = false
@export var fire_cooldown: float = 0.25
@export var player_bullet_scene: PackedScene = preload("res://combat/minigames/galaga/player_bullet.tscn")

@export_group("Enemigos")
@export var enemy_scene: PackedScene = preload("res://combat/minigames/galaga/enemy.tscn")
# Máximo de enemigos vivos a la vez
@export var max_enemies: int = 8
# Hasta este segundo solo salen enemigos sencillos; luego aparecen los demás
@export var easy_phase_time: float = 8.0

var _fire_timer: float = 0.0
var _score: int = 0

@onready var _score_label: Label = get_node_or_null("ScoreLabel") as Label

func _init():
	max_life = 5
	survival_time = 30.0
	min_spawn_interval = 0.6
	max_spawn_interval = 1.2

func _on_start():
	_soul.position = soul_start
	_fire_timer = 0.0
	_score = 0
	_update_score_label()

func _on_stop():
	_clear_entities()

func _tick(delta):
	# Movimiento
	var input_dir: Vector2 = Input.get_vector("rpg_left", "rpg_right", "rpg_up", "rpg_down")
	var new_pos: Vector2 = _soul.position + input_dir * soul_speed * delta
	new_pos.x = clampf(new_pos.x, arena_min.x, arena_max.x)
	new_pos.y = clampf(new_pos.y, arena_min.y, arena_max.y)
	_soul.position = new_pos

	# Disparo
	_fire_timer = maxf(_fire_timer - delta, 0.0)
	if _fire_timer == 0.0 and (auto_fire or Input.is_action_pressed(shoot_action)):
		_fire()

	_cull_enemy_projectiles()

func _spawn():
	if enemy_scene == null:
		push_error("Galaga | No hay enemy_scene asignada")
		return
	if _count_enemies() >= max_enemies:
		return
	var enemy: GalagaEnemy = enemy_scene.instantiate()
	enemy.position = Vector2(
		randf_range(arena_min.x + 20.0, arena_max.x - 20.0),
		arena_min.y - 10.0)
	enemy.setup(_pick_pattern(), arena_min, arena_max, _soul)
	enemy.killed.connect(_on_enemy_killed)
	# Embestir al alma cuenta como un golpe
	enemy.rammed.connect(_on_soul_hit)
	add_child(enemy)

func _pick_pattern() -> GalagaEnemy.Pattern:
	if _time_alive < easy_phase_time:
		return GalagaEnemy.Pattern.SINE
	var roll := randf()
	if roll < 0.4:
		return GalagaEnemy.Pattern.SINE
	elif roll < 0.7:
		return GalagaEnemy.Pattern.STRAFE
	return GalagaEnemy.Pattern.DIVE

func _fire():
	if player_bullet_scene == null:
		return
	var bullet: GalagaPlayerBullet = player_bullet_scene.instantiate()
	bullet.position = _soul.position + Vector2(0, -14)
	bullet.top_limit = arena_min.y - 10.0
	add_child(bullet)
	_fire_timer = fire_cooldown

func _on_enemy_killed(enemy: GalagaEnemy):
	_score += enemy.points
	_update_score_label()

func _update_score_label():
	if _score_label:
		_score_label.text = "Puntos: " + str(_score)

func _count_enemies() -> int:
	var count := 0
	for child in get_children():
		if child is GalagaEnemy and not child.is_queued_for_deletion():
			count += 1
	return count

# Las balas enemigas son MinigameProjectile (para que el alma las detecte) y su
# despawn_distance es una distancia al centro, así que aquí se destruyen al
# salir de la arena.
func _cull_enemy_projectiles():
	var rect := Rect2(arena_min - Vector2(20, 20), (arena_max - arena_min) + Vector2(40, 40))
	for child in get_children():
		if child is MinigameProjectile and not rect.has_point(child.position):
			child.queue_free()

# Base.stop() solo limpia MinigameProjectile; aquí van enemigos y balas propias
func _clear_entities():
	for child in get_children():
		if child is GalagaEnemy or child is GalagaPlayerBullet:
			child.queue_free()
