# 個別実行: .\setup_tailscale.ps1
# 未導入なら winget でインストールし、未ログインなら tailscale up を実行する。
# 非対話ログインする場合は環境変数 TAILSCALE_AUTHKEY を設定して実行する。
$ErrorActionPreference = 'Stop'

function Find-Tailscale {
    $cmd = Get-Command tailscale -CommandType Application -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($candidate in @(
        (Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Tailscale\tailscale.exe')
    )) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            return $candidate
        }
    }
    return $null
}

$tsBin = Find-Tailscale
if (-not $tsBin) {
    $winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw 'winget not found. Install Tailscale from https://tailscale.com/download/windows'
    }
    & $winget.Source install --id Tailscale.Tailscale --exact --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -notin @(0, -1978335189, -1978335135)) { throw "winget install failed: $LASTEXITCODE" }
    $tsBin = Find-Tailscale
    if (-not $tsBin) { throw 'tailscale.exe not found after installation.' }
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] installed: $tsBin"
    } else {
        Write-Host "[SKIP] tailscale already installed: $tsBin"
    }
} else {
    Write-Host "[SKIP] tailscale already installed: $tsBin"
}

$isRunning = $false
try {
    $raw = & $tsBin status --json 2>$null
    if ($LASTEXITCODE -eq 0 -and $raw) {
        $status = ($raw -join "`n") | ConvertFrom-Json
        if ($status.BackendState -eq 'Running') {
            $isRunning = $true
        }
    }
} catch {
    $isRunning = $false
}

if ($isRunning) {
    Write-Host '[SKIP] tailscale already logged in and running'
    return
}

if ($env:TAILSCALE_AUTHKEY) {
    & $tsBin up "--auth-key=$($env:TAILSCALE_AUTHKEY)"
} else {
    & $tsBin up
}
if ($LASTEXITCODE -ne 0) { throw "tailscale up failed: $LASTEXITCODE" }
Write-Host '[OK] tailscale connected'
