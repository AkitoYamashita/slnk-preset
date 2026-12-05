# 個別実行: .\setup_herdr_core.ps1
# -InstallDir 省略時は公式既定 (%LOCALAPPDATA%\Programs\herdr-core) に配置する。
param([string]$InstallDir)
$ErrorActionPreference = 'Stop'

$defaultDir = Join-Path $env:LOCALAPPDATA 'Programs\herdr-core'
$targetDir = if ($PSBoundParameters.ContainsKey('InstallDir') -and $InstallDir) {
    [IO.Path]::GetFullPath($InstallDir)
} else {
    $defaultDir
}

foreach ($candidate in @(
    (Join-Path $targetDir 'herdr-core.exe'),
    (Join-Path $defaultDir 'herdr-core.exe'),
    ((Get-Command herdr-core -CommandType Application -ErrorAction SilentlyContinue).Source)
)) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Write-Host "[SKIP] herdr-core already exists: $candidate"
        return
    }
}

$arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
if ($arch -ne 'AMD64') {
    Write-Host "[SKIP] herdr-core has no official release for Windows/$arch"
    return
}

$prevInstallDir = $env:HC_INSTALL_DIR
try {
    if ($PSBoundParameters.ContainsKey('InstallDir') -and $InstallDir) {
        $env:HC_INSTALL_DIR = $targetDir
    }
    $script = Invoke-RestMethod 'https://releases.herdr.dev/core/install.ps1' -ErrorAction Stop
    & ([scriptblock]::Create($script))
    Write-Host "[OK] installed: $(Join-Path $targetDir 'herdr-core.exe')"
} finally {
    if ($null -eq $prevInstallDir) {
        Remove-Item Env:HC_INSTALL_DIR -ErrorAction SilentlyContinue
    } else {
        $env:HC_INSTALL_DIR = $prevInstallDir
    }
}
