class_name MinigameProjectile
extends Area2D

# Proyectil común a todos los minijuegos: avanza en línea recta y, opcionalmente,
# rebota en los bordes de un rectángulo centrado en el origen del minijuego.
# El golpe contra el alma lo gestiona MinigameSoul; el bloqueo, la barrera.

var direction: Vector2 = Vector2.ZERO
var speed: float = 220.0
var damage: int = 1

# Solo informativo/depuración (por ejemplo, "up" en Undyne)
var origin_direction: String = ""

# --- Rebotes (por defecto desactivados) ---
# Mitad del tamaño del rectángulo donde rebota. Vector2.ZERO = sin límites.
var bounds_half_size: Vector2 = Vector2.ZERO
# Cuántos rebotes le quedan. 0 = no rebota.
var bounces_left: int = 0
# Cuánta velocidad conserva tras cada rebote (1.0 = ninguna pérdida)
@export_range(0.5, 1.0) var bounce_damping: float = 0.9

# Si se aleja más de esto del origen, se destruye
@export var despawn_distance: float = 400.0

func _ready():
	# Solo necesita ser detectable (monitorable); no detecta nada por sí mismo
	monitoring = false

func _physics_process(delta):
	position += direction * speed * delta
	if bounces_left > 0 and bounds_half_size != Vector2.ZERO:
		_bounce()
	if position.length() > despawn_distance:
		queue_free()

func _bounce():
	var bounced := false
	# Solo rebota si se está alejando de la pared (evita rebotes dobles)
	if absf(position.x) > bounds_half_size.x and signf(position.x) == signf(direction.x):
		position.x = signf(position.x) * bounds_half_size.x
		direction.x = -direction.x
		bounced = true
	if absf(position.y) > bounds_half_size.y and signf(position.y) == signf(direction.y):
		position.y = signf(position.y) * bounds_half_size.y
		direction.y = -direction.y
		bounced = true
	if bounced:
		bounces_left -= 1
		speed *= bounce_damping
