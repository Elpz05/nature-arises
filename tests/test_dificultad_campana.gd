extends SceneTree

# Campaign difficulty layer: reinforcements, extra HP/speed, doubled challenge,
# untouched warm-up round and long spell recharges.
var failures := 0

func _initialize():
	call_deferred("_run")

func _check(ok: bool, message: String):
	if not ok:
		failures += 1
		push_error(message)

func _level(index: int, escalar: bool):
	var level = load("res://escenas/escenas_niveles/nivel_%d.tscn" % index).instantiate()
	level.escalar_campana = escalar
	root.add_child(level)
	level.set_process(false)
	level.set_physics_process(false)
	return level

func _run():
	root.get_node("Guardado").slot_actual = -1
	for index in 8:
		var base = _level(index, false)
		var dura = _level(index, true)
		var refuerzo: float = dura.REFUERZO_CAMPANA[index]
		_check(dura._plan_de_ronda(1, false) == base._plan_de_ronda(1, false), "Level %d: round 1 stays as authored" % (index + 1))
		_check(dura._ajuste_ronda(1) == base._ajuste_ronda(1), "Level %d: round 1 keeps its base HP and speed" % (index + 1))
		for numero in range(2, 6):
			var normal: int = base._plan_de_ronda(numero, false).size()
			var esperado := normal + roundi(normal * refuerzo)
			_check(dura._plan_de_ronda(numero, false).size() == esperado, "Level %d round %d adds %d%% reinforcements" % [index + 1, numero, int(refuerzo * 100)])
			var divisores := func(plan: Array) -> int: return plan.filter(func(c): return String(c).ends_with(":divisor")).size()
			_check(divisores.call(dura._plan_de_ronda(numero, false)) == divisores.call(base._plan_de_ronda(numero, false)), "Level %d round %d: reinforcements never copy the splitter" % [index + 1, numero])
			var ajuste: Vector3 = dura._ajuste_ronda(numero)
			var original: Vector3 = base._ajuste_ronda(numero)
			_check(is_equal_approx(ajuste.x, original.x * dura.VIDA_CAMPANA[index]) and is_equal_approx(ajuste.y, original.y * dura.VELOCIDAD_CAMPANA[index]) and is_equal_approx(ajuste.z, original.z), "Level %d round %d scales HP and speed, not spawn interval" % [index + 1, numero])
			if dura.desafios_ronda.has(numero):
				var extra_base: int = base._plan_de_ronda(numero, true).size() - normal
				var extra_dura: int = dura._plan_de_ronda(numero, true).size() - dura._plan_de_ronda(numero, false).size()
				_check(extra_dura == extra_base * dura.REPETICIONES_DESAFIO, "Level %d: the challenge sends its roster twice" % (index + 1))
		base.free()
		dura.free()
	var nivel = _level(0, true)
	_check(nivel.hud.intervalo_recarga_ataque(0) == 18.0 and nivel.hud.intervalo_recarga_ataque(5) == 24.0 and nivel.hud.intervalo_recarga_ataque(6) == 30.0, "Spells recharge in 18 s (Glacies 24 s, Venenum 30 s)")
	nivel.free()
	paused = false
	await process_frame
	print("Campaign difficulty checks: %s" % ("PASS" if failures == 0 else "%d FAILED" % failures))
	quit(0 if failures == 0 else 1)
