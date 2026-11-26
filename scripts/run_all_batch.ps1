$ErrorActionPreference = 'Stop'
# Compiles every module + testbench with ModelSim in console mode, runs each
# self-checking testbench, and prints a PASS/FAIL summary.
# Usage (from the repo root):  powershell -ExecutionPolicy Bypass -File scripts\run_all_batch.ps1
$projectRoot = Split-Path -Parent $PSScriptRoot
$bin = $null
$vsim = (Get-Command vsim -ErrorAction SilentlyContinue).Source
if ($vsim) { $bin = Split-Path -Parent $vsim }
elseif (Test-Path 'D:\Program Files (x86)\modelsim_ase\win32aloem\vsim.exe') { $bin = 'D:\Program Files (x86)\modelsim_ase\win32aloem' }
else { throw 'vsim was not found in PATH. Add the ModelSim bin folder to PATH.' }

$rtl = 'rtl/fifo_buffer.v','rtl/range_filter.v','rtl/moving_avg.v','rtl/minmax_tracker.v','rtl/threshold_alarm.v','rtl/output_packetizer.v','rtl/top_module.v'
$tbs = 'fifo_buffer_tb','range_filter_tb','moving_avg_tb','minmax_tracker_tb','threshold_alarm_tb','output_packetizer_tb','top_module_tb'

Push-Location $projectRoot
try {
    if (-not (Test-Path 'simulation')) { New-Item -ItemType Directory -Path 'simulation' | Out-Null }
    $ErrorActionPreference = 'Continue'
    if (-not (Test-Path 'work')) { & "$bin\vlib.exe" work | Out-Null }
    $tbFiles = $tbs | ForEach-Object { "testbench/$_.v" }
    & "$bin\vlog.exe" -quiet @rtl @tbFiles 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { throw 'vlog failed' }

    $log = New-Object System.Collections.Generic.List[string]
    $rows = @()
    $allOk = $true
    foreach ($tb in $tbs) {
        $lines = & "$bin\vsim.exe" -c $tb -do 'run -all; quit -f' 2>&1 | ForEach-Object { "$_" }
        $text = $lines -join "`n"
        $ok = $text.Contains('TEST PASSED') -and -not ($text -match 'TEST FAILED|\*\* Error')
        if (-not $ok) { $allOk = $false }
        $rows += ('{0,-22} {1}' -f $tb, $(if ($ok) { 'PASS' } else { 'FAIL' }))
        $log.Add("==================== $tb ====================")
        $lines | Where-Object { $_ -match 'PASS|FAIL|ERROR|Error' } | ForEach-Object { $log.Add($_) }
    }
    $ErrorActionPreference = 'Stop'

    $summary = @('Testbench              Result', ('-' * 30)) + $rows
    $summary | ForEach-Object { Write-Host $_ }
    [System.IO.File]::WriteAllLines((Join-Path $projectRoot 'simulation/transcript_all.txt'), [string[]](@('Streaming pipeline regression - ModelSim', "Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')", '') + $summary + @('') + $log))
    if ($allOk) { Write-Host '==> REGRESSION: ALL TESTBENCHES PASSED'; exit 0 }
    Write-Host '==> REGRESSION: SOME TESTBENCHES FAILED'
    exit 1
} finally {
    Pop-Location
}
