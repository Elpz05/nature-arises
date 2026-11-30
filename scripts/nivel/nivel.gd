extends "res://scripts/nivel/nivel_base.gd"

func _configurar_nivel() -> void:
	preload("res://scripts/nivel/campana.gd").configurar_progreso(self, 0)
	musica_nivel = preload("res://audios/nivel_musica/nivel_0/Forest 03.ogg")
	musica_nivel.loop = true
