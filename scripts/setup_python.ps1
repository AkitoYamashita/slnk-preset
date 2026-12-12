# 個別実行: .\setup_python.ps1 -InstallDir "$HOME/.local/bin"
param([string]$InstallDir = "$HOME/.local/bin", [string]$MisePath)
$ErrorActionPreference = 'Stop'
$InstallDir = [IO.Path]::GetFullPath($InstallDir)
[IO.Directory]::CreateDirectory($InstallDir) | Out-Null

function Test-ValidPython([string]$Path) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    # Microsoft Store の App Execution Alias (偽スタブ) を除外する。
    if ($Path -like '*\Microsoft\WindowsApps\python*.exe') { return $false }
    try {
        $ver = & $Path --version 2>&1
        return ($LASTEXITCODE -eq 0 -and ($ver -join ' ') -match '^Python\s+\d')
    } catch {
        return $false
    }
}

foreach ($localName in @('python.exe', 'python.cmd', 'python3.exe', 'python3.cmd')) {
    $localPath = Join-Path $InstallDir $localName
    if (Test-Path -LiteralPath $localPath -PathType Leaf) {
        Write-Host "[SKIP] python already exists: $localPath"
        return
    }
}

foreach ($cmdName in @('python', 'python3')) {
    $cmds = @(Get-Command $cmdName -All -CommandType Application -ErrorAction SilentlyContinue)
    foreach ($cmd in $cmds) {
        if (Test-ValidPython $cmd.Source) {
            Write-Host "[SKIP] python already on PATH: $($cmd.Source)"
            return
        }
    }
}

$mise = $MisePath
if (!$PSBoundParameters.ContainsKey('MisePath')) {
    $mise = Join-Path $InstallDir 'mise.exe'
    if (!(Test-Path -LiteralPath $mise -PathType Leaf)) {
        $mise = (Get-Command mise -CommandType Application -ErrorAction Stop).Source
    }
}
$mise = (Get-Item -LiteralPath $mise -ErrorAction Stop).FullName

$runtimeDir = Join-Path $InstallDir '.python-runtime'
if (Test-Path -LiteralPath $runtimeDir) {
    throw "Runtime directory already exists: $runtimeDir"
}

$work = Join-Path $InstallDir ('.python-tmp-' + [guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($work) | Out-Null
try {
    $stage = Join-Path $work 'runtime'
    & $mise install-into python@latest $stage
    if ($LASTEXITCODE -ne 0) { throw "mise install-into failed: $LASTEXITCODE" }
    $binary = Get-ChildItem -LiteralPath $stage -Filter python.exe -File -Recurse | Select-Object -First 1
    if (!$binary) { throw 'Missing python.exe' }
    $relBinary = $binary.FullName.Substring($stage.Length).TrimStart('\', '/')
    Move-Item -LiteralPath $stage -Destination $runtimeDir

    $shimContent = "@echo off`r`n`"%~dp0.python-runtime\$relBinary`" %*`r`n"
    [IO.File]::WriteAllText((Join-Path $InstallDir 'python.cmd'), $shimContent, [Text.Encoding]::ASCII)
    [IO.File]::WriteAllText((Join-Path $InstallDir 'python3.cmd'), $shimContent, [Text.Encoding]::ASCII)
    Write-Host "[OK] installed: $(Join-Path $InstallDir 'python.cmd') (and python3.cmd)"
} finally {
    if (Test-Path -LiteralPath $work) {
        Remove-Item -LiteralPath $work -Recurse -Force
    }
}
