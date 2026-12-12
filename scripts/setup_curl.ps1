# 個別実行: .\setup_curl.ps1
$ErrorActionPreference = 'Stop'

foreach ($candidate in @(
    ((Get-Command curl.exe -CommandType Application -ErrorAction SilentlyContinue).Source),
    (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\curl.exe')
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] curl already exists: $candidate"
        return
    }
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found to install curl.'
}
& $winget.Source install --id cURL.cURL --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -in @(-1978335189, -1978335135)) {
    Write-Host '[SKIP] curl already installed via winget'
    return
}
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: curl'
