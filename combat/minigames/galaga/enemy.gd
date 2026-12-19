class_name GalagaEnemy
extends Area2D

# Enemigo del Galaga. Tres patrones de movimiento:
#   SINE   - baja ondulando de lado a lado.
#   STRAFE - entra, se queda en la fila superior y patrulla de lado a lado.
#   DIVE   - entra, espera un momento y se lanza en picado hacia el alma.
# Todos (salvo en picado) disparan hacia abajo cada cierto tiempo.
# Lo crea galaga.gd, que llama a setup() antes de añadirlo al árbol.

signal killed(enemy: GalagaEnemy)
# Embistió al alma: galaga.gd lo conecta a _on_soul_hit
signal rammed(damage: int)

enum Pattern { SINE, STRAFE, DIVE }

@export var speed: float = 100.0
@export var health: int = 1
@export var contact_damage: int = 1
@export var points: int = 10

@export_group("Disparo")
@export var bullet_scene: PackedScene = preload("res://combat/minigames/galaga/enemy_bullet.tscn")
@export var min_shoot_interval: float = 1.2
@export var max_shoot_interval: float = 2.6
@export var bullet_speed: float = 190.0
# Probabilidad (0-1) de que el disparo apunte al alma en vez de caer recto
@export_range(0.0, 1.0) var aimed_chance: float = 0.3

@export_group("Movimiento")
@export var sway_amplitude: float = 70.0
@export var sway_speed: float = 2.0
@export var dive_speed_multiplier: float = 2.4
@export var dive_wait_time: float = 0.9

var pattern: Pattern = Pattern.SINE
var arena_min: Vector2 = Vector2(-248, -287)
var arena_max: Vector2 = Vector2(157, 253)
var target: Node2D = null

var _time: float = 0.0
var _start_x: float = 0.0
var _hold_y: float = 0.0
var _entered: bool = false
var _hold_left: float = 0.0
var _diving: bool = false
var _dive_dir: Vector2 = Vector2.DOWN
var _strafe_dir: float = 1.0
var _shoot_left: float = 0.0
var _dead: bool = false

# Llamar después de instanciar y antes de add_child()
func setup(new_pattern: Pattern, new_min: Vector2, new_max: Vector2, new_target: Node2D) -> void:
	pattern = new_pattern
	arena_min = new_min
	arena_max = new_max
	target = new_target
	_hold_y = new_min.y + randf_range(50.0, 150.0)

func _ready():
	monitoring = true
	monitorable = true
	area_entered.connect(_on_area_entered)
	_start_x = position.x
	_hold_left = dive_wait_time
	_strafe_dir = 1.0 if randf() < 0.5 else -1.0
	_reset_shoot_timer()

func _physics_process(delta):
	if _dead:
		return
	_time += delta
	match pattern:
		Pattern.SINE:
			_move_sine(delta)
		Pattern.STRAFE:
			_move_strafe(delta)
		Pattern.DIVE:
			_move_dive(delta)
	_update_shooting(delta)
	# Se fue de la arena sin morir
	if position.y > arena_max.y + 40.0 \
			or position.x < arena_min.x - 60.0 \
			or position.x > arena_max.x + 60.0:
		queue_free()

# ---------------------------------------------------------------------------
# Movimiento
# ---------------------------------------------------------------------------

func _move_sine(delta: float) -> void:
	position.y += speed * delta
	position.x = clampf(_start_x + sin(_time * sway_speed) * sway_amplitude, arena_min.x, arena_max.x)

# Baja hasta _hold_y. Devuelve true cuando ya está en su sitio.
func _enter(delta: float) -> bool:
	if _entered:
		return true
	position.y += speed * delta
	if position.y >= _hold_y:
		position.y = _hold_y
		_entered = true
	return _entered

func _move_strafe(delta: float) -> void:
	if not _enter(delta):
		return
	position.x += _strafe_dir * speed * 0.8 * delta
	if position.x <= arena_min.x:
		position.x = arena_min.x
		_strafe_dir = 1.0
	elif position.x >= arena_max.x:
		position.x = arena_max.x
		_strafe_dir = -1.0

func _move_dive(delta: float) -> void:
	if not _diving:
		if not _enter(delta):
			return
		_hold_left -= delta
		if _hold_left <= 0.0:
			_start_dive()
		return
	position += _dive_dir * speed * dive_speed_multiplier * delta

func _start_dive() -> void:
	_diving = true
	var to_target := Vector2.DOWN
	if target != null:
		to_target = target.position - position
	if to_target.length() < 1.0:
		to_target = Vector2.DOWN
	_dive_dir = to_target.normalized()
	# El sprite mira hacia abajo por defecto
	rotation = _dive_dir.angle() - PI / 2.0

# ---------------------------------------------------------------------------
# Disparo
# ---------------------------------------------------------------------------

func _reset_shoot_timer() -> void:
	_shoot_left = randf_range(min_shoot_interval, max_shoot_interval)

func _update_shooting(delta: float) -> void:
	# No dispara en picado ni mientras aún está fuera de la arena
	if _diving or position.y < arena_min.y + 10.0:
		return
	_shoot_left -= delta
	if _shoot_left <= 0.0:
		_shoot()
		_reset_shoot_timer()

func _shoot() -> void:
	if bullet_scene == null:
		return
	var bullet: MinigameProjectile = bullet_scene.instantiate()
	bullet.position = position + Vector2(0, 14)
	if target != null and target.position.y > position.y and randf() < aimed_chance:
		bullet.direction = (target.position - bullet.position).normalized()
	else:
		bullet.direction = Vector2.DOWN
	bullet.speed = bullet_speed
	bullet.origin_direction = "down"
	get_parent().add_child(bullet)

# ---------------------------------------------------------------------------
# Daño
# ---------------------------------------------------------------------------

# Lo llama la bala del jugador
func take_damage(amount: int = 1) -> void:
	if _dead:
		return
	health -= amount
	if health <= 0:
		_die(true)
	else:
		modulate = Color(1.0, 0.4, 0.4)
		create_tween().tween_property(self, "modulate", Color.WHITE, 0.12)

func _on_area_entered(area: Area2D) -> void:
	if _dead:
		return
	if area is MinigameSoul:
		rammed.emit(contact_damage)
		_die(false)

func _die(award_points: bool) -> void:
	_dead = true
	set_deferred("monitorable", false)
	set_deferred("monitoring", false)
	if award_points:
		killed.emit(self)
	queue_free()
