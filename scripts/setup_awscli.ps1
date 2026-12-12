# 個別実行: .\setup_awscli.ps1
$ErrorActionPreference = 'Stop'

foreach ($candidate in @(
    ((Get-Command aws -CommandType Application -ErrorAction SilentlyContinue).Source),
    (Join-Path $env:ProgramFiles 'Amazon\AWSCLIV2\aws.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Amazon\AWSCLIV2\aws.exe')
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] awscli already exists: $candidate"
        return
    }
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found. Install AWS CLI from https://aws.amazon.com/cli/'
}
& $winget.Source install --id Amazon.AWSCLI --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -in @(-1978335189, -1978335135)) {
    Write-Host '[SKIP] awscli already installed via winget'
    return
}
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: awscli'
