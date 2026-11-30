extends SceneTree

const PORTRAITS = preload("res://scripts/HUD/retratos_unidad.gd")
var failures := 0

func _initialize():
	call_deferred("_run")

func _check(condition: bool, message: String):
	if not condition:
		failures += 1
		push_error(message)

func _run():
	var level = load("res://escenas/escenas_niveles/nivel_7.tscn").instantiate()
	for tipo in level.TIPOS_BESTIA:
		var scene: PackedScene = level._escena_para_tipo(tipo)
		for size in level.TAMANOS:
			var portrait: Dictionary = PORTRAITS.bestia(scene, size)
			var frame = portrait.textura
			var phase := "medium" if size == "mediano" else "little"
			if tipo == "flamma" and size == "grande":
				phase = "big"
			var path := "res://sprites/beasts/%s/%s/idle/beast_%s_%s_idle.png" % [tipo, phase, tipo, phase]
			_check(frame is AtlasTexture and frame.atlas.resource_path == path, "Portrait uses the correct species and phase: %s %s" % [tipo, size])
			_check(frame.get_size() == Vector2(32, 32), "Portrait contains exactly one frame")
			_check(portrait.tinte == Color.WHITE, "Full-color sprites do not inherit the placeholder tint")
		var unit = scene.instantiate()
		var custom := GradientTexture2D.new()
		unit.textura_mediano = custom
		var packed := PackedScene.new()
		_check(packed.pack(unit) == OK, "Custom texture fixture packs")
		var custom_portrait: Dictionary = PORTRAITS.bestia(packed, "mediano")
		_check(custom_portrait.textura == custom, "Exported custom texture keeps priority")
		unit.free()
	level.free()
	_check(PORTRAITS.bestia(null, "mediano").is_empty(), "A missing scene has no portrait")
	await process_frame
	print("Beast portrait checks: %s" % ("PASS" if failures == 0 else "%d FAILED" % failures))
	quit(0 if failures == 0 else 1)
