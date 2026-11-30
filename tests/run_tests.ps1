param(
    [string]$GodotPath = 'C:/Users/Admin/Desktop/godot/Godot_v4.7.2_console.exe',
    [string[]]$TestName = @(),
    [int]$TimeoutSeconds = 180,
    [switch]$VerifyFailureDetection
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$runRoot = Join-Path $projectRoot ('.godot/test_runs/' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $runRoot -Force | Out-Null

function Invoke-GodotCase([string]$Name, [string]$Script) {
    $caseRoot = Join-Path $runRoot $Name
    New-Item -ItemType Directory -Path $caseRoot -Force | Out-Null
    $start = [System.Diagnostics.ProcessStartInfo]::new()
    $start.FileName = (Get-Item -LiteralPath $GodotPath).FullName
    $start.WorkingDirectory = $projectRoot
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    # Arguments as one quoted string: ArgumentList does not exist in
    # Windows PowerShell 5.1 (.NET Framework).
    $start.Arguments = (@('--headless', '--path', $projectRoot, '--script', $Script, '--quit-after', '1200') |
        ForEach-Object { '"' + ($_ -replace '"', '\"') + '"' }) -join ' '
    $start.Environment['APPDATA'] = Join-Path $caseRoot 'roaming'
    $start.Environment['LOCALAPPDATA'] = Join-Path $caseRoot 'local'
    $process = [System.Diagnostics.Process]::new()
    $process.StartInfo = $start
    [void]$process.Start()
    $stdout = $process.StandardOutput.ReadToEndAsync()
    $stderr = $process.StandardError.ReadToEndAsync()
    $timedOut = -not $process.WaitForExit($TimeoutSeconds * 1000)
    if ($timedOut) { & taskkill.exe /PID $process.Id /T /F | Out-Null; $process.WaitForExit() }
    $output = $stdout.GetAwaiter().GetResult() + "`n" + $stderr.GetAwaiter().GetResult()
    $exitCode = $process.ExitCode
    $process.Dispose()
    $log = Join-Path $caseRoot 'output.log'
    [IO.File]::WriteAllText($log, $output)
    # Only these known startup/shutdown diagnostics are exempted. Script errors,
    # failed assertions and absent completion markers always fail the case.
    $hasErrors = $output -cmatch '(?m)^(SCRIPT ERROR:|ERROR: (?!Failed to read the root certificate store\.|\d+ resources? still in use at exit))'
    $hasPass = $output -cmatch '(?m)^[^\r\n]+: PASS\s*$'
    $hasFailure = $output -cmatch '\bFAIL(?:ED)?\b'
    $passed = -not $timedOut -and $exitCode -eq 0 -and $hasPass -and -not $hasErrors -and -not $hasFailure
    # Godot 4.7.2 sometimes crashes natively (0xC0000005) while shutting down,
    # after every check already passed. This also happens on code that is
    # otherwise clean, so it is flagged separately instead of being hidden.
    $shutdownCrash = -not $passed -and -not $timedOut -and $exitCode -eq -1073741819 -and $hasPass -and -not $hasErrors -and -not $hasFailure
    [pscustomobject]@{ Name = $Name; Passed = $passed; ExitCode = $exitCode; TimedOut = $timedOut; Completion = $hasPass; Errors = $hasErrors; ShutdownCrash = $shutdownCrash; Retried = $false; Log = $log }
}

# Retries a suite only once, and only after a crash on shutdown that
# followed PASS. Script errors, failed assertions, a missing PASS and
# timeouts are never retried.
function Invoke-GodotSuite([string]$Name, [string]$Script) {
    $result = Invoke-GodotCase $Name $Script
    if ($result.ShutdownCrash) {
        $retry = Invoke-GodotCase ($Name + '_retry') $Script
        $retry.Name = $Name
        $retry.Retried = $true
        return $retry
    }
    $result
}

if ($VerifyFailureDetection) {
    $fixtures = @{
        'script_error' = 'extends SceneTree
func _initialize():
    call_deferred("_run")
func _run():
    var value: Variant = Node.new()
    value.missing_method()
'
        'missing_pass' = 'extends SceneTree
func _initialize():
    quit(0)
'
        'error_with_pass' = 'extends SceneTree
func _initialize():
    push_error("Injected assertion failure")
    print("Injected checks: PASS")
    quit(0)
'
    }
    foreach ($name in $fixtures.Keys) {
        $path = Join-Path $runRoot ($name + '.gd')
        [IO.File]::WriteAllText($path, $fixtures[$name])
        $result = Invoke-GodotCase $name $path
        if ($result.Passed) { throw "Failure detection accepted $name. Log: $($result.Log)" }
        Write-Output "Rejected injected failure: $name"
    }
    Write-Output "Runner failure detection: PASS`nLogs: $runRoot"
    exit 0
}

$cases = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'test_*.gd' | Sort-Object Name)
# With -File a comma list arrives as one string: split it.
$TestName = @($TestName | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($TestName.Count -gt 0) {
    foreach ($name in $TestName) {
        if ($name -notin $cases.BaseName) { throw "Unknown test: $name" }
    }
    $cases = @($cases | Where-Object { $_.BaseName -in $TestName })
}
if ($cases.Count -eq 0) { throw 'No tests selected.' }
$results = @(foreach ($case in $cases) {
    $result = Invoke-GodotSuite $case.BaseName ('res://tests/' + $case.Name)
    $note = if ($result.Retried) { ', retried after a crash on shutdown' } else { '' }
    Write-Host ("{0}: {1} (exit={2}{3})" -f $case.BaseName, $(if ($result.Passed) { 'PASS' } else { 'FAIL' }), $result.ExitCode, $note)
    $result
})
$results | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $runRoot 'results.json') -Encoding utf8
$failed = @($results | Where-Object { -not $_.Passed })
Write-Output ("{0}/{1} passed. Logs: {2}" -f ($results.Count - $failed.Count), $results.Count, $runRoot)
if ($failed.Count -gt 0) {
    $failed | Format-Table Name, ExitCode, TimedOut, Completion, Errors, Log -AutoSize
    exit 1
}
exit 0
