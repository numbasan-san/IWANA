extends Area2D

# Script del área del arcade (objects/arcade.tscn). PlayerControl llama a
# arcade_area() cuando el jugador entra en esta área.
func arcade_area():
	var menu = get_node("/root/ScreenManager/RPGScreen/minigame_layer/minigame_menu")
	if menu:
		print("minijuegos activados.")
		menu.open()
	else:
		print("Arcade | No se encontró RPGScreen/minigames_layer/minigames_menu")
