# 個別実行: .\setup_gcloud.ps1
$ErrorActionPreference = 'Stop'

foreach ($candidate in @(
    ((Get-Command gcloud -CommandType Application -ErrorAction SilentlyContinue).Source),
    (Join-Path $HOME 'google-cloud-sdk\bin\gcloud.cmd'),
    (Join-Path $env:LOCALAPPDATA 'Google\Cloud SDK\google-cloud-sdk\bin\gcloud.cmd'),
    (Join-Path ${env:ProgramFiles(x86)} 'Google\Cloud SDK\google-cloud-sdk\bin\gcloud.cmd')
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] gcloud already exists: $candidate"
        return
    }
}

$winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
if (-not $winget) {
    throw 'winget not found. Install Google Cloud CLI from https://cloud.google.com/sdk/docs/install'
}
& $winget.Source install --id Google.CloudSDK --exact --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -in @(-1978335189, -1978335135)) {
    Write-Host '[SKIP] gcloud already installed via winget'
    return
}
if ($LASTEXITCODE -ne 0) { throw "winget install failed: $LASTEXITCODE" }
Write-Host '[OK] installed: gcloud'
