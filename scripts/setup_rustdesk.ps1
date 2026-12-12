# 個別実行: .\setup_rustdesk.ps1
$ErrorActionPreference = 'Stop'

foreach ($candidate in @(
    ((Get-Command rustdesk -CommandType Application -ErrorAction SilentlyContinue).Source),
    (Join-Path $env:ProgramFiles 'RustDesk\rustdesk.exe')
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] rustdesk already exists: $candidate"
        return
    }
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found. Install RustDesk from https://rustdesk.com/'
}
& $winget.Source install --id RustDesk.RustDesk --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -in @(-1978335189, -1978335135)) {
    Write-Host '[SKIP] rustdesk already installed via winget'
    return
}
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: rustdesk'
