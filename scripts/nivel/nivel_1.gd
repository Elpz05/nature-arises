extends "res://scripts/nivel/nivel_base.gd"

func _configurar_nivel() -> void:
	preload("res://scripts/nivel/campana.gd").configurar_progreso(self, 1)
	musica_nivel = preload("res://audios/nivel_musica/nivel_1/Beach_01.ogg")
	musica_nivel.loop = true
