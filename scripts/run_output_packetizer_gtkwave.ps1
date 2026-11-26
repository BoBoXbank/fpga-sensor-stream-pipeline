$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$vsim = (Get-Command vsim -ErrorAction SilentlyContinue).Source
$gtkwave = (Get-Command gtkwave -ErrorAction SilentlyContinue).Source

if (-not $vsim) {
    throw 'ModelSim ASE vsim.exe was not found in PATH.'
}

$waveform = Join-Path $projectRoot 'simulation\output_packetizer.vcd'

Push-Location $projectRoot
try {
    & $vsim -c -do 'scripts/output_packetizer_gtkwave.do'
    if ($LASTEXITCODE -ne 0) {
        throw "ModelSim exited with code $LASTEXITCODE."
    }

    if (-not $gtkwave) {
        throw "GTKWave was not found in PATH. VCD was generated at $waveform. Install GTKWave and add its bin directory to PATH."
    }

    & $gtkwave $waveform
    if ($LASTEXITCODE -ne 0) {
        throw "GTKWave exited with code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}
