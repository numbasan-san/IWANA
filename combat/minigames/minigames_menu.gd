extends Control

# Menú del arcade. No conoce a ningún minijuego concreto: por convención, cada
# Button de menu/buttons llamado "<juego>_btn" arranca el nodo "<juego>" de
# game_area (cuya raíz debe extender Minigame). Añadir un minijuego no requiere
# tocar este script.

@onready var _menu: Control = $menu
@onready var _buttons: Control = $menu/buttons
@onready var _game_area: Control = $game_area
@onready var _close: Button = $close

var _current: Minigame

func _ready():
	for button in _buttons.get_children():
		if button is Button:
			button.pressed.connect(_start_game.bind(String(button.name).trim_suffix("_btn")))
	for game in _game_area.get_children():
		game.hide()
	_close.pressed.connect(close)
	hide()

# Lo llama arcade.gd al acercarse al arcade
func open():
	if visible:
		return
	_set_player_enabled(false)
	_show_selection()
	show()

# Detiene el minijuego en curso (si lo hay) y cierra el menú entero
func close():
	_stop_current()
	hide()
	_set_player_enabled(true)

func _show_selection():
	_menu.show()
	_game_area.hide()

func _start_game(game_name: String):
	var game := _game_area.get_node_or_null(game_name) as Minigame
	if game == null:
		push_error("Minigames | No existe un minijuego (Minigame) llamado " + game_name)
		return
	_stop_current()
	_current = game
	_menu.hide()
	_game_area.show()
	game.show()
	game.finished.connect(_on_finished, CONNECT_ONE_SHOT)
	game.start()

# Al ganar o perder se vuelve a la selección
func _on_finished(_won: bool):
	_stop_current()
	_show_selection()

func _stop_current():
	if _current:
		if _current.finished.is_connected(_on_finished):
			_current.finished.disconnect(_on_finished)
		_current.stop()
		_current.hide()
		_current = null

# Mientras el menú está abierto, el personaje no se mueve ni interactúa (usa el
# mismo flag is_enabled que ya gestiona el ScreenManager). No se desactiva el
# mundo entero para no reiniciar las áreas de colisión: si no, al cerrar se
# volvería a disparar el arcade.
func _set_player_enabled(enabled: bool):
	var character = Player.character
	if character == null:
		return
	var model = character.rpg_model
	var control := model.get_node_or_null("PlayerControl") as PlayerControl
	if control:
		control.is_enabled = enabled and ScreenManager.rpg_screen.is_active
	if not enabled:
		model.set_axis(0, 0)
