# 個別実行: .\setup_docker.ps1
$ErrorActionPreference = 'Stop'

foreach ($candidate in @(
    ((Get-Command docker -CommandType Application -ErrorAction SilentlyContinue).Source),
    (Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe')
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] docker already exists: $candidate"
        return
    }
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found. Install Docker Desktop from https://www.docker.com/products/docker-desktop/'
}
& $winget.Source install --id Docker.DockerDesktop --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: docker (Docker Desktop)'
