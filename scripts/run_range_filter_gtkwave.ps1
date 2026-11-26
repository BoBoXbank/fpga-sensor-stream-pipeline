$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$vsim = (Get-Command vsim -ErrorAction SilentlyContinue).Source
$gtkwave = (Get-Command gtkwave -ErrorAction SilentlyContinue).Source

if (-not $vsim) {
    throw 'ModelSim ASE vsim.exe was not found in PATH.'
}

if (-not $gtkwave) {
    throw 'GTKWave was not found in PATH. Install GTKWave and add its bin directory to PATH.'
}

$waveform = Join-Path $projectRoot 'simulation\range_filter.vcd'

Push-Location $projectRoot
try {
    & $vsim -c -do (Join-Path $PSScriptRoot 'range_filter_gtkwave.do')
    if ($LASTEXITCODE -ne 0) {
        throw "ModelSim exited with code $LASTEXITCODE."
    }

    & $gtkwave $waveform
    if ($LASTEXITCODE -ne 0) {
        throw "GTKWave exited with code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}
