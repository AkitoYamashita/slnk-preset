# 個別実行: .\setup_extra.ps1
# チェックボックス形式でツールを選択して導入する。
param([string]$InstallDir, [ValidateSet('default', 'extra')][string]$Mode = 'extra')
$ErrorActionPreference = 'Stop'

if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
    throw "Interactive terminal required. Run 'slnk preset --task install:<tool>' directly."
}

$effectiveInstallDir = if ($InstallDir) { $InstallDir } else { Join-Path $HOME '.local\bin' }
$cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { Join-Path $HOME '.cargo' }
$arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }

function Test-CommandOnPath([string[]]$Names, [switch]$SkipWindowsAppsPython) {
    foreach ($name in $Names) {
        $cmds = @(Get-Command $name -All -CommandType Application -ErrorAction SilentlyContinue)
        foreach ($cmd in $cmds) {
            if ($SkipWindowsAppsPython -and $cmd.Source -like '*\Microsoft\WindowsApps\python*.exe') {
                continue
            }
            if ($cmd.Source -and (Test-Path -LiteralPath $cmd.Source -PathType Leaf)) {
                return $true
            }
        }
    }
    return $false
}

function Test-AnyFile([string[]]$Paths) {
    foreach ($path in $Paths) {
        if ($path -and (Test-Path -LiteralPath $path -PathType Leaf)) {
            return $true
        }
    }
    return $false
}

function Get-ToolStatus([string]$Name) {
    $onPath = $false
    $offPath = $false
    $supported = $true

    switch ($Name) {
        'curl'       {
            $onPath = Test-CommandOnPath @('curl.exe')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\curl.exe')) }
        }
        'wget'       {
            $onPath = Test-CommandOnPath @('wget.exe')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\wget.exe')) }
        }
        'git'        {
            $onPath = Test-CommandOnPath @('git.exe')
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $env:ProgramFiles 'Git\cmd\git.exe'),
                    (Join-Path ${env:ProgramFiles(x86)} 'Git\cmd\git.exe'),
                    (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')
                )
            }
        }
        'vim'        { $onPath = Test-CommandOnPath @('vim.exe'); $supported = $false }
        'tmux'       { $onPath = Test-CommandOnPath @('tmux.exe'); $supported = $false }
        'htop'       { $onPath = Test-CommandOnPath @('htop.exe'); $supported = $false }
        'tree'       {
            $onPath = Test-CommandOnPath @('tree.com')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $env:SystemRoot 'System32\tree.com')) }
            $supported = $false
        }
        'make'       { $onPath = Test-CommandOnPath @('make.exe'); $supported = $false }
        'rustup'     {
            $onPath = Test-CommandOnPath @('rustup.exe')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $cargoHome 'bin\rustup.exe')) }
            $supported = $false
        }
        'cargo-make' {
            $onPath = Test-CommandOnPath @('cargo-make.exe')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $cargoHome 'bin\cargo-make.exe')) }
            $supported = $false
        }
        'makers'     {
            $onPath = Test-CommandOnPath @('makers.exe')
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $effectiveInstallDir 'makers.exe'),
                    (Join-Path $cargoHome 'bin\makers.exe')
                )
            }
            if ($arch -ne 'AMD64') { $supported = $false }
        }
        'dasel'      {
            $onPath = Test-CommandOnPath @('dasel')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $effectiveInstallDir 'dasel.exe')) }
        }
        'micro'      {
            $onPath = Test-CommandOnPath @('micro')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $effectiveInstallDir 'micro.exe')) }
        }
        'herdr'      {
            $onPath = Test-CommandOnPath @('herdr')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $effectiveInstallDir 'herdr.exe')) }
        }
        'herdr-core' {
            $onPath = Test-CommandOnPath @('herdr-core')
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $effectiveInstallDir 'herdr-core.exe'),
                    (Join-Path $env:LOCALAPPDATA 'Programs\herdr-core\herdr-core.exe')
                )
            }
            if ($arch -ne 'AMD64') { $supported = $false }
        }
        'python'     {
            $onPath = Test-CommandOnPath @('python', 'python3') -SkipWindowsAppsPython
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $effectiveInstallDir 'python.exe'),
                    (Join-Path $effectiveInstallDir 'python.cmd'),
                    (Join-Path $effectiveInstallDir 'python3.exe'),
                    (Join-Path $effectiveInstallDir 'python3.cmd')
                )
            }
        }
        'rclone'     {
            $onPath = Test-CommandOnPath @('rclone')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $effectiveInstallDir 'rclone.exe')) }
        }
        'tailscale'  {
            $onPath = Test-CommandOnPath @('tailscale')
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe'),
                    (Join-Path ${env:ProgramFiles(x86)} 'Tailscale\tailscale.exe')
                )
            }
        }
        'awscli'     {
            $onPath = Test-CommandOnPath @('aws')
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $env:ProgramFiles 'Amazon\AWSCLIV2\aws.exe'),
                    (Join-Path $env:LOCALAPPDATA 'Programs\Amazon\AWSCLIV2\aws.exe')
                )
            }
        }
        'gcloud'     {
            $onPath = Test-CommandOnPath @('gcloud')
            if (-not $onPath) {
                $offPath = Test-AnyFile @(
                    (Join-Path $HOME 'google-cloud-sdk\bin\gcloud.cmd'),
                    (Join-Path $env:LOCALAPPDATA 'Google\Cloud SDK\google-cloud-sdk\bin\gcloud.cmd'),
                    (Join-Path ${env:ProgramFiles(x86)} 'Google\Cloud SDK\google-cloud-sdk\bin\gcloud.cmd')
                )
            }
        }
        'terraform'  {
            $onPath = Test-CommandOnPath @('terraform')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $effectiveInstallDir 'terraform.exe')) }
        }
        'docker'     {
            $onPath = Test-CommandOnPath @('docker')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe')) }
        }
        'rustdesk'   {
            $onPath = Test-CommandOnPath @('rustdesk')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $env:ProgramFiles 'RustDesk\rustdesk.exe')) }
        }
        'opencode'   {
            $onPath = Test-CommandOnPath @('opencode')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $effectiveInstallDir 'opencode.exe')) }
        }
        'ffmpeg'     {
            $onPath = Test-CommandOnPath @('ffmpeg.exe')
            if (-not $onPath) { $offPath = Test-AnyFile @((Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\ffmpeg.exe')) }
        }
    }

    if ($onPath) { return @{ State = 'installed'; OffPath = $false } }
    if ($offPath) { return @{ State = 'installed'; OffPath = $true } }
    if (-not $supported) { return @{ State = 'unsupported'; OffPath = $false } }
    return @{ State = 'missing'; OffPath = $false }
}

$items = @(
    @{ Name = 'awscli';    Desc = 'AWS CLI v2' },
    @{ Name = 'gcloud';    Desc = 'Google Cloud CLI' },
    @{ Name = 'terraform'; Desc = 'Terraform (IaC)' },
    @{ Name = 'docker';    Desc = 'Docker Desktop' },
    @{ Name = 'rustdesk';  Desc = 'RustDesk' },
    @{ Name = 'opencode';  Desc = 'AI coding agent' },
    @{ Name = 'ffmpeg';    Desc = 'Audio/video processor' }
)
$selected = @($false, $false, $false, $false, $false, $false, $false)
if ($Mode -eq 'default') {
    $standard = @(
        @{ Name = 'curl';       Desc = 'HTTP client' },
        @{ Name = 'wget';       Desc = 'Downloader' },
        @{ Name = 'git';        Desc = 'Version control' },
        @{ Name = 'vim';        Desc = 'Editor' },
        @{ Name = 'tmux';       Desc = 'Terminal multiplexer' },
        @{ Name = 'htop';       Desc = 'Process viewer' },
        @{ Name = 'tree';       Desc = 'Directory tree' },
        @{ Name = 'make';       Desc = 'Makefile runner' },
        @{ Name = 'rustup';     Desc = 'Rust toolchain' },
        @{ Name = 'cargo-make'; Desc = 'cargo make + makers' },
        @{ Name = 'makers';     Desc = 'Standalone makers' },
        @{ Name = 'dasel';      Desc = 'Data converter' },
        @{ Name = 'micro';      Desc = 'Editor' },
        @{ Name = 'herdr';      Desc = 'herdr' },
        @{ Name = 'herdr-core'; Desc = 'herdr-core' },
        @{ Name = 'python';     Desc = 'Python / python3' },
        @{ Name = 'rclone';     Desc = 'Remote file sync' },
        @{ Name = 'tailscale';  Desc = 'Tailscale' }
    )
    $items = @($standard) + $items
    $selected = @($standard | ForEach-Object { $true }) + $selected
    for ($i = 0; $i -lt $items.Count; $i++) {
        if ($items[$i].Name -eq 'docker') { $selected[$i] = $true }
    }
}

$count = $items.Count
$states = @()
for ($i = 0; $i -lt $count; $i++) {
    $status = Get-ToolStatus $items[$i].Name
    $states += $status.State
    if ($status.OffPath) {
        $items[$i].Desc = "$($items[$i].Desc) (off PATH)"
    }
    if ($status.State -ne 'missing') {
        $selected[$i] = $false
    }
}

$cursor = 0
# Use the height at menu startup, leaving room for the title, controls, legend, footer and cursor.
$terminalHeight = [Console]::WindowHeight
if ($terminalHeight -le 0) { $terminalHeight = 24 }
$pageSize = [Math]::Max(1, $terminalHeight - 6)
$rows = [Math]::Min($pageSize, $count)

Write-Host "slnk-preset ($Mode)"
Write-Host 'Up/Down or j/k: move; Space: toggle; a: all; Enter: run; q: cancel'
Write-Host 'Legend: [x] installed  [ ] not installed  [-] unsupported (before -> after)'

# 描画用の空行を確保して開始行を記録する。
for ($i = 0; $i -lt ($rows + 1); $i++) { Write-Host '' }
$startTop = [Math]::Max(0, [Console]::CursorTop - $rows - 1)

function Show-Menu {
    $page = [int][Math]::Floor($cursor / $pageSize)
    $width = [Math]::Max(1, [Console]::WindowWidth - 1)
    $toInstall = 0
    for ($k = 0; $k -lt $count; $k++) {
        if ($states[$k] -eq 'missing' -and $selected[$k]) { $toInstall++ }
    }
    for ($row = 0; $row -le $rows; $row++) {
        [Console]::SetCursorPosition(0, $startTop + $row)
        $i = $page * $pageSize + $row
        $line = ''
        if ($row -eq $rows) {
            $line = if ($count -gt $pageSize) {
                '  Page {0}/{1} ({2} to install)' -f ($page + 1), [Math]::Ceiling($count / $pageSize), $toInstall
            } else {
                '  {0} tools ({1} to install)' -f $count, $toInstall
            }
        } elseif ($i -lt $count) {
            $pointer = if ($i -eq $cursor) { '>' } else { ' ' }
            switch ($states[$i]) {
                'installed'   { $before = 'x'; $after = 'x' }
                'unsupported' { $before = '-'; $after = '-' }
                default       { $before = ' '; $after = if ($selected[$i]) { 'x' } else { ' ' } }
            }
            $line = ('  {0} [{1}] -> [{2}] {3,-10} - {4}' -f $pointer, $before, $after, $items[$i].Name, $items[$i].Desc)
        }
        if ($line.Length -gt $width) { $line = $line.Substring(0, $width) }
        Write-Host -NoNewline $line.PadRight($width)
    }
    [Console]::SetCursorPosition(0, $startTop + $rows + 1)
}

$prevCursorVisible = $true
try { $prevCursorVisible = [Console]::CursorVisible; [Console]::CursorVisible = $false } catch {}

$cancelled = $false
try {
    Show-Menu
    while ($true) {
        $key = [Console]::ReadKey($true)
        switch ($key.Key) {
            'UpArrow'    { $cursor = ($cursor - 1 + $count) % $count; Show-Menu }
            'DownArrow'  { $cursor = ($cursor + 1) % $count; Show-Menu }
            'K'          { $cursor = ($cursor - 1 + $count) % $count; Show-Menu }
            'J'          { $cursor = ($cursor + 1) % $count; Show-Menu }
            'Spacebar'   {
                if ($states[$cursor] -eq 'missing') {
                    $selected[$cursor] = -not $selected[$cursor]
                    Show-Menu
                }
            }
            'A'          {
                $allOn = $true
                for ($i = 0; $i -lt $count; $i++) {
                    if ($states[$i] -eq 'missing' -and -not $selected[$i]) { $allOn = $false; break }
                }
                for ($i = 0; $i -lt $count; $i++) {
                    if ($states[$i] -eq 'missing') { $selected[$i] = -not $allOn }
                }
                Show-Menu
            }
            'Enter'      { break }
            'Escape'     { $cancelled = $true; break }
            'Q'          { $cancelled = $true; break }
        }
        if ($key.Key -in @('Enter', 'Escape', 'Q')) { break }
    }
} finally {
    try { [Console]::CursorVisible = $prevCursorVisible } catch {}
}

if ($cancelled) {
    Write-Host 'Cancelled.'
    return
}

$chosen = @()
for ($i = 0; $i -lt $count; $i++) {
    if ($states[$i] -eq 'missing' -and $selected[$i]) { $chosen += $items[$i].Name }
}

if ($chosen.Count -eq 0) {
    Write-Host 'No tools selected to install.'
    return
}

foreach ($tool in $chosen) {
    Write-Host "`n=== Installing $tool ==="
    $stem = $tool.Replace('-', '_')
    $scriptPath = Join-Path $PSScriptRoot "setup_$stem.ps1"
    $params = @{}
    if ($InstallDir -and $tool -in @('makers', 'dasel', 'micro', 'herdr', 'herdr-core', 'python', 'rclone', 'terraform', 'opencode')) {
        $params.InstallDir = $InstallDir
    }
    $global:LASTEXITCODE = 0
    & $scriptPath @params
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        throw "setup_$tool.ps1 failed: $LASTEXITCODE"
    }
}
