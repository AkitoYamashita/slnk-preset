# 個別実行: .\setup_wget.ps1
$ErrorActionPreference = 'Stop'

$found = Get-Command wget.exe -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] wget already exists: $($found.Source)"
    return
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found to install wget.'
}
& $winget.Source install --id JernejSimoncic.Wget --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: wget'
