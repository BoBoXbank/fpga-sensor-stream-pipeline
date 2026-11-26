$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$vsim = (Get-Command vsim -ErrorAction SilentlyContinue).Source

if (-not $vsim) {
    throw 'ModelSim ASE vsim.exe was not found in PATH.'
}

Push-Location $projectRoot
try {
    & $vsim -gui -do 'scripts/output_packetizer_modelsim.do'
    if ($LASTEXITCODE -ne 0) {
        throw "ModelSim exited with code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}
