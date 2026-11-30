extends SceneTree

const SLIDERS := {
	"Master": "FilaVolumenGeneral/SliderVolumenGeneral",
	"Music": "FilaMusica/SliderMusica",
	"SFX": "FilaSonidos/SliderSFX",
}
var failures := 0

func _initialize():
	call_deferred("_run")

func _check(condition: bool, message: String):
	if not condition:
		failures += 1
		push_error(message)

func _options():
	var menu = load("res://escenas/escenas_menu/settings_menu.tscn").instantiate()
	root.add_child(menu)
	return menu

func _slider(menu, bus: String):
	return menu.get_node("ContenedorAjustes/MarginContainer/ScrollContainer/Opciones/" + SLIDERS[bus])

func _run():
	if OS.get_cmdline_user_args().has("--verify-reload"):
		var menu = _options()
		for bus in SLIDERS:
			_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(bus)), "Silence survives a fresh process: " + bus)
			_check(_slider(menu, bus).value == 0.0, "Reopening settings shows zero without unmuting: " + bus)
		menu.free()
	else:
		var menu = _options()
		for bus in SLIDERS:
			var slider = _slider(menu, bus)
			slider.value = 0.4
			slider.value = 0.0
			_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(bus)), "Zero silences the bus: " + bus)
		menu.free()
		var output: Array = []
		var status := OS.execute(OS.get_executable_path(), PackedStringArray([
			"--headless", "--path", ProjectSettings.globalize_path("res://"),
			"--script", "res://tests/test_audio_persistence.gd", "--quit-after", "120", "--", "--verify-reload",
		]), output, true)
		_check(status == 0 and str(output).contains("Audio persistence checks: PASS") and not str(output).contains("SCRIPT ERROR"), "A second process restores all three silenced buses")
		menu = _options()
		for bus in SLIDERS:
			var slider = _slider(menu, bus)
			_check(slider.value == 0.0, "Settings remain silent when opened again: " + bus)
			slider.value = 0.6
			var index := AudioServer.get_bus_index(bus)
			_check(not AudioServer.is_bus_mute(index) and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(index)), 0.6), "A positive value restores audible volume: " + bus)
		menu.free()
		var settings = root.get_node("Ajustes")
		var legacy := ConfigFile.new()
		for key in settings.BUSES_AUDIO:
			legacy.set_value("audio", key, -6.0)
		_check(legacy.save(settings.RUTA_CONFIG) == OK, "Legacy audio fixture saves")
		settings.cargar_ajustes()
		for bus in SLIDERS:
			var index := AudioServer.get_bus_index(bus)
			_check(not AudioServer.is_bus_mute(index) and is_equal_approx(AudioServer.get_bus_volume_db(index), -6.0), "Legacy profiles without mute keys keep their volume: " + bus)
		legacy.set_value("audio", "master", "invalid")
		legacy.set_value("audio", "music_mute", "invalid")
		legacy.save(settings.RUTA_CONFIG)
		settings.cargar_ajustes()
		_check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")) == 0.0 and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "Malformed audio values fall back without script errors")
		var music = load("res://autoloads/musica_manager.gd").new()
		root.add_child(music)
		music.reproducir(load("res://audios/victoria_musica/Fanfare 03.ogg"))
		root.remove_child(music)
		_check(not music.player.playing and music.player.stream == null, "Removing the music manager releases its active audio stream")
		music.free()
	await process_frame
	print("Audio persistence checks: %s" % ("PASS" if failures == 0 else "%d FAILED" % failures))
	quit(0 if failures == 0 else 1)
