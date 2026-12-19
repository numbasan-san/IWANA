extends Minigame

# Bullethell: mueves el alma con las flechas dentro de la arena y esquivas los
# proyectiles, que rebotan en las paredes.

@export var soul_speed: float = 170.0
# Mitad del tamaño del área jugable: limita al alma y es donde rebotan las balas
@export var arena_half_size: Vector2 = Vector2(205, 180)
# Máximo de rebotes por bala (cada una rebota entre 1 y este número). 0 = sin rebotes
@export var max_bounces: int = 2

@onready var _spawner: BullethellSpawner = $projectile_spawner

func _init():
	max_life = 5
	survival_time = 30.0
	min_spawn_interval = 0.25
	max_spawn_interval = 0.7

func _on_start():
	_soul.position = Vector2.ZERO

func _tick(delta):
	var input_dir: Vector2 = Input.get_vector("rpg_left", "rpg_right", "rpg_up", "rpg_down")
	var new_pos: Vector2 = _soul.position + input_dir * soul_speed * delta
	new_pos.x = clampf(new_pos.x, -arena_half_size.x, arena_half_size.x)
	new_pos.y = clampf(new_pos.y, -arena_half_size.y, arena_half_size.y)
	_soul.position = new_pos

func _spawn():
	_spawner.spawn_wave(_soul.position, arena_half_size, max_bounces)
