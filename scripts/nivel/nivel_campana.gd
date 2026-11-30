extends "res://scripts/nivel/nivel_base.gd"

func _configurar_nivel():
	var catalogo = preload("res://scripts/nivel/campana.gd")
	# Ruta, árbol madre, pozo, atajos, géiseres y terreno vienen de campana.MAPAS.
	catalogo.configurar_progreso(self, numero_nivel)
	clima = catalogo.ETAPAS[numero_nivel].clima
	intensidad_tormenta = "mediano"
	musica_nivel = catalogo.musica_para_nivel(numero_nivel)
