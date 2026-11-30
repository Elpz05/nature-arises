Pruebas de Nature Arises

Ejecutar desde la carpeta del proyecto, con Windows PowerShell 5.1 o
PowerShell 7:

    ./tests/run_tests.ps1

Si la política de ejecución bloquea el script:

    powershell -ExecutionPolicy Bypass -File tests/run_tests.ps1

Para otro motor o ubicación:

    ./tests/run_tests.ps1 -GodotPath 'C:/ruta/Godot_console.exe'

Para seleccionar suites:

    ./tests/run_tests.ps1 -TestName test_bestias,test_audio_persistence

Para comprobar que el ejecutor rechaza errores de script, aserciones
fallidas aunque se imprima PASS y salidas sin marca final de éxito:

    ./tests/run_tests.ps1 -VerifyFailureDetection

Cada suite recibe APPDATA y LOCALAPPDATA nuevos bajo .godot/test_runs.
Así no usa partidas personales ni hereda desbloqueos de otra prueba.
Cada ejecución conserva sus logs y results.json en su propia carpeta.

El ejecutor exige salida 0, marca final PASS y ausencia de errores de
script, carga y aserción. Un cierre por límite de tiempo sin PASS falla.
El límite real por suite es de 180 segundos; TimeoutSeconds lo modifica.
Los avisos conocidos de certificados y recursos retenidos al cerrar se
conservan en el log. Un cierre nativo con error sigue contando como fallo.

Godot 4.7.2 a veces cae (0xC0000005) al cerrarse, después de que la suite
ya imprimió PASS; también ocurre en el commit 49a32e8, que no incluye los
cambios actuales. Solo en ese caso exacto (PASS, sin errores ni FAIL, salida
0xC0000005) la suite se repite una vez y la consola lo indica con "retried
after a crash on shutdown". Si vuelve a caer, la suite falla.

Las suites se ejecutan sin renderizado. La revisión visual, la escucha
de audio, un mando físico y la prueba de exportación son controles aparte.
