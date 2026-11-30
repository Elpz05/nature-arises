extends SceneTree

# Stars per level: thresholds, save validation, best-score keeping, and the
# victory screen and file menu that show them. Never writes player saves.
var failures := 0

func _initialize():
	call_deferred("_run")

func _check(ok: bool, message: String):
	if not ok:
		failures += 1
		push_error(message)

func _run():
	var save = root.get_node("Guardado")
	var old_slot: int = save.slot_actual
	var old_data: Dictionary = save.datos
	save.slot_actual = -1

	_check(save.calcular_estrellas(0, 20) == 0, "A defeat earns no stars")
	_check(save.calcular_estrellas(1, 20) == 1 and save.calcular_estrellas(9, 20) == 1, "Any victory earns one star")
	_check(save.calcular_estrellas(10, 20) == 2 and save.calcular_estrellas(17, 20) == 2, "Half health earns two stars")
	_check(save.calcular_estrellas(18, 20) == 3 and save.calcular_estrellas(20, 20) == 3, "90% health earns three stars")

	var legacy: Dictionary = save.validar_datos({"version": 2, "nivel_actual": 3, "niveles_completados": [0, 1, 2]})
	_check(legacy.estrellas.size() == save.NIVELES.size() and legacy.estrellas.slice(0, 4) == [1, 1, 1, 0], "Older saves get one star per cleared level")
	var garbage: Dictionary = save.validar_datos({"version": 2, "nivel_actual": 2, "niveles_completados": [0, 1], "estrellas": [9, "2", -4, 3, true]})
	_check(garbage.estrellas.slice(0, 4) == [3, 2, 0, 0], "Stars are clamped to 0–3 and only kept for cleared levels")
	_check(save.validar_datos({"estrellas": "x"}).estrellas.count(0) == save.NIVELES.size(), "A malformed star list is ignored")

	save.datos = save.validar_datos({"version": 2, "nivel_actual": 1, "niveles_completados": [0], "estrellas": [2]})
	save.completar_nivel(0, 1)
	_check(save.estrellas_de(0) == 2, "Replaying worse keeps the best star score")
	save.completar_nivel(0, 3)
	save.completar_nivel(1, 2)
	_check(save.estrellas_de(0) == 3 and save.estrellas_de(1) == 2 and save.total_estrellas() == 5, "Better scores and new levels add up")

	var widget = preload("res://scripts/HUD/estrellas.gd").new(5, 20.0)
	_check(widget.cantidad == 3 and widget.accessibility_name == "3 de 3 estrellas", "The star widget clamps and labels itself")
	widget.free()

	var victory = load("res://escenas/escenas_niveles/victoria_nivel.tscn").instantiate()
	victory.numero_nivel = 0
	victory.estrellas = 2
	root.add_child(victory)
	await process_frame
	var shown: Array = victory.find_children("*", "Control", true, false).filter(func(n): return n.get_script() == preload("res://scripts/HUD/estrellas.gd"))
	_check(shown.size() == 1 and shown[0].cantidad == 2, "The victory screen shows the earned stars")
	victory.free()
	paused = false

	save.datos = old_data
	save.slot_actual = old_slot
	await process_frame
	print("Star checks: %s" % ("PASS" if failures == 0 else "%d FAILED" % failures))
	quit(0 if failures == 0 else 1)
