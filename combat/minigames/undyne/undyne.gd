extends Minigame

# Undyne: el alma está fija en el centro y las flechas levantan una barrera hacia
# ese lado para bloquear los proyectiles que llegan desde ahí.

const DIRECTION_MAP = {
	"rpg_up": "up",
	"rpg_down": "down",
	"rpg_right": "right",
	"rpg_left": "left"
}

var current_direction: String = ""
# La dirección realmente aplicada a las barreras. Solo se tocan las barreras
# cuando cambia: apagar y encender el CollisionShape2D cada frame impedía que
# el servidor de física registrara el solapamiento con los proyectiles.
var _applied_direction: String = "?"

@onready var _barriers: Dictionary = {
	"up": $barrier1,
	"down": $barrier2,
	"right": $barrier3,
	"left": $barrier4,
}
@onready var _spawners: Array[UndyneProjectileSpawner] = [
	$ProjectileSpawner,
	$ProjectileSpawner2,
	$ProjectileSpawner3,
	$ProjectileSpawner4,
]

func _init():
	max_life = 30
	survival_time = 60.0
	min_spawn_interval = 0.6
	max_spawn_interval = 1.4

func _ready():
	super()
	hide_all_barriers()

func _on_start():
	current_direction = ""
	_applied_direction = "?"

func _on_stop():
	hide_all_barriers()

func _tick(_delta):
	update_barrier()

func _spawn():
	_spawners[randi() % _spawners.size()].spawn_projectile()

func update_barrier():
	for action in DIRECTION_MAP:
		if Input.is_action_just_pressed(action):
			current_direction = DIRECTION_MAP[action]
	
	var any_pressed = false
	for action in DIRECTION_MAP:
		if Input.is_action_pressed(action):
			any_pressed = true
			break
	if not any_pressed:
		current_direction = ""
	
	if current_direction != _applied_direction:
		_applied_direction = current_direction
		hide_all_barriers()
		if current_direction != "":
			show_barrier(current_direction)

func hide_all_barriers():
	for barrier in _barriers.values():
		barrier.set_active(false)

func show_barrier(direction: String):
	if _barriers.has(direction):
		_barriers[direction].set_active(true)
