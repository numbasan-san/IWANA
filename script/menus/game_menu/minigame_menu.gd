extends Control

@onready var game_area: Control = $game_area
@onready var undyne: Control = $game_area/undyne
@onready var bullethell: Control = $game_area/bullethell
@onready var galaga: Control = $game_area/galaga

func _ready():
	close()

func set_tab(undyne_visible: bool, 	bullethell_visible: bool, 	galaga_visible: bool):
	undyne.visible = undyne_visible
	bullethell.visible = bullethell_visible
	galaga.visible = galaga_visible
	$menu.visible = false if not(
		undyne_visible and bullethell_visible and galaga_visible
	) else true
	game_area.visible = true if (
		undyne_visible or bullethell_visible or galaga_visible
	) else false

func close():
	set_tab(false, false, false)
	undyne.stop()
	bullethell.stop()
	galaga.stop()
	self.visible = false

func open():
	self.visible = true
	$menu.visible = true

func _on_undyne_btn_pressed():
	set_tab(true, false, false)
	undyne.start()
	bullethell.stop()
	galaga.stop()

func _on_bullethell_btn_pressed():
	set_tab(false, true, false)
	undyne.stop()
	bullethell.start()
	galaga.stop()

func _on_galaga_btn_pressed():
	set_tab(false, false, true)
	undyne.stop()
	bullethell.stop()
	galaga.start()

func _on_close_pressed():
	close()
