# 個別実行: .\setup_curl.ps1
$ErrorActionPreference = 'Stop'

$found = Get-Command curl.exe -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] curl already exists: $($found.Source)"
    return
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found to install curl.'
}
& $winget.Source install --id cURL.cURL --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: curl'
