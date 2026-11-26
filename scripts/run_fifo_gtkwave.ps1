$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$vsim = (Get-Command vsim -ErrorAction SilentlyContinue).Source
$gtkwave = (Get-Command gtkwave -ErrorAction SilentlyContinue).Source

if (-not $vsim) {
    throw 'ModelSim ASE vsim.exe was not found in PATH.'
}

$waveform = Join-Path $projectRoot 'simulation\fifo_buffer.vcd'

Push-Location $projectRoot
try {
    & $vsim -c -do (Join-Path $PSScriptRoot 'fifo_gtkwave.do')
    if ($LASTEXITCODE -ne 0) {
        throw "ModelSim exited with code $LASTEXITCODE."
    }

    if (-not $gtkwave) {
        throw 'ModelSim simulation completed and VCD was generated, but GTKWave was not found in PATH. Install GTKWave and add its bin directory to PATH.'
    }

    & $gtkwave $waveform
    if ($LASTEXITCODE -ne 0) {
        throw "GTKWave exited with code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}
