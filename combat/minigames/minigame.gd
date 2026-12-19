class_name Minigame
extends Control

# Clase base de TODOS los minijuegos. Se encarga de lo que siempre se repite:
# vida, cronómetro de supervivencia, temporizador de generación y limpieza de
# proyectiles. Cada minijuego solo escribe lo que lo hace distinto.
#
# Para crear un minijuego nuevo:
#   1. Escena con raíz Control (script que extienda Minigame) y estos hijos:
#      Soul (script minigame_soul.gd), SpawnTimer (Timer) y LifeLabel (Label).
#   2. Sobrescribe los ganchos que necesites: _on_start(), _on_stop(),
#      _tick(delta) y _spawn().
#   3. Instánciala en game_area de minigames_menu.tscn con nombre "<juego>" y
#      añade un botón "<juego>_btn" en menu/buttons. No hay que tocar más código.

signal life_changed(current: int, maximum: int)
signal finished(won: bool)

@export var max_life: int = 5
@export var survival_time: float = 30.0
@export var min_spawn_interval: float = 0.5
@export var max_spawn_interval: float = 1.2

var life: int = 0
var is_running: bool = false
var _time_alive: float = 0.0

@onready var _soul: MinigameSoul = $Soul
@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _life_label: Label = $LifeLabel

# Las subclases que sobrescriban _ready() deben llamar a super()
func _ready():
	_soul.hit.connect(_on_soul_hit)
	_spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	set_process(false)

# ---------------------------------------------------------------------------
# Ganchos para las subclases
# ---------------------------------------------------------------------------

func _on_start() -> void: pass
func _on_stop() -> void: pass
# Se llama cada frame mientras se juega
func _tick(_delta: float) -> void: pass
# Se llama cada vez que toca generar proyectiles
func _spawn() -> void: pass

# ---------------------------------------------------------------------------
# Flujo (lo usa minigames_menu.gd)
# ---------------------------------------------------------------------------

func start():
	stop()
	life = max_life
	_time_alive = 0.0
	is_running = true
	set_process(true)
	life_changed.emit(life, max_life)
	_update_life_label()
	_on_start()
	_schedule_next_spawn()

# Detiene la partida y limpia todo. Es seguro llamarlo varias veces.
func stop():
	is_running = false
	set_process(false)
	_spawn_timer.stop()
	_clear_projectiles()
	_on_stop()

func _process(delta):
	if not is_running:
		return
	_time_alive += delta
	_tick(delta)
	if is_running and _time_alive >= survival_time:
		_finish(true)

func _on_soul_hit(damage: int):
	if not is_running:
		return
	life -= damage
	life_changed.emit(life, max_life)
	_update_life_label()
	if life <= 0:
		_finish(false)

func _finish(won: bool):
	if not is_running:
		return
	is_running = false
	set_process(false)
	_spawn_timer.stop()
	finished.emit(won)

func _update_life_label():
	_life_label.text = "Vida: " + str(max(life, 0)) + " / " + str(max_life)

func _clear_projectiles():
	for child in get_children():
		if child is MinigameProjectile:
			child.queue_free()

func _schedule_next_spawn():
	_spawn_timer.start(randf_range(min_spawn_interval, max_spawn_interval))

func _on_spawn_timer_timeout():
	if is_running:
		_spawn()
		_schedule_next_spawn()
