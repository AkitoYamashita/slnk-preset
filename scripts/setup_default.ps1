param([string]$InstallDir)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/setup_extra.ps1" -InstallDir $InstallDir -Mode default
