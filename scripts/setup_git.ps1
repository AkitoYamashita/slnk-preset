# 個別実行: .\setup_git.ps1
$ErrorActionPreference = 'Stop'

foreach ($candidate in @(
    ((Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source),
    (Join-Path $env:ProgramFiles 'Git\cmd\git.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'Git\cmd\git.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] git already exists: $candidate"
        return
    }
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found to install git.'
}
& $winget.Source install --id Git.Git --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -in @(-1978335189, -1978335135)) {
    Write-Host '[SKIP] git already installed via winget'
    return
}
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: git'
