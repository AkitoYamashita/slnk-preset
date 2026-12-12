# 個別実行: .\setup_extra.ps1
# チェックボックス形式で追加ツールを選択して導入する。
param([string]$InstallDir, [ValidateSet('default', 'extra')][string]$Mode = 'extra')
$ErrorActionPreference = 'Stop'

if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
    throw "Interactive terminal required. Run 'slnk preset --task install:<tool>' directly."
}

$items = @(
    @{ Name = 'awscli';    Desc = 'AWS CLI v2' },
    @{ Name = 'gcloud';    Desc = 'Google Cloud CLI' },
    @{ Name = 'terraform'; Desc = 'Terraform (IaC)' },
    @{ Name = 'docker';    Desc = 'Docker Desktop' },
    @{ Name = 'rustdesk';  Desc = 'RustDesk (Windows / macOS)' }
)
$selected = @($false, $false, $false, $false, $false)
if ($Mode -eq 'default') {
    $standard = @(
        @{ Name = 'curl'; Desc = 'HTTP client' },
        @{ Name = 'wget'; Desc = 'Downloader' },
        @{ Name = 'git'; Desc = 'Windows install unsupported' },
        @{ Name = 'vim'; Desc = 'Windows install unsupported' },
        @{ Name = 'tmux'; Desc = 'Windows install unsupported' },
        @{ Name = 'htop'; Desc = 'Windows install unsupported' },
        @{ Name = 'rsync'; Desc = 'Windows install unsupported' },
        @{ Name = 'tree'; Desc = 'Directory tree' },
        @{ Name = 'make'; Desc = 'Windows install unsupported' },
        @{ Name = 'rustup'; Desc = 'Windows install unsupported' },
        @{ Name = 'cargo-make'; Desc = 'Windows install unsupported' },
        @{ Name = 'makers'; Desc = 'Standalone makers' },
        @{ Name = 'dasel'; Desc = 'Data converter' },
        @{ Name = 'micro'; Desc = 'Editor' },
        @{ Name = 'herdr'; Desc = 'herdr' },
        @{ Name = 'herdr-core'; Desc = 'herdr-core' },
        @{ Name = 'python'; Desc = 'Python / python3' },
        @{ Name = 'rclone'; Desc = 'Remote file sync' },
        @{ Name = 'tailscale'; Desc = 'Tailscale' }
    )
    $items = @($standard) + $items
    $selected = @($standard | ForEach-Object { $true }) + $selected
    for ($i = 0; $i -lt $items.Count; $i++) {
        if ($items[$i].Name -eq 'docker') { $selected[$i] = $true }
    }
}
$cursor = 0
$count = $items.Count
# Use the height at menu startup, leaving room for the header, footer and cursor.
$terminalHeight = [Console]::WindowHeight
if ($terminalHeight -le 0) { $terminalHeight = 24 }
$pageSize = [Math]::Max(1, $terminalHeight - 4)
$rows = [Math]::Min($pageSize, $count)

Write-Host 'Select tools: Up/Down or j/k: move; Space: toggle; a: all; Enter: run; q: cancel'

# 描画用の空行を確保して開始行を記録する。
for ($i = 0; $i -lt ($rows + 1); $i++) { Write-Host '' }
$startTop = [Math]::Max(0, [Console]::CursorTop - $rows - 1)

function Show-Menu {
    $page = [int][Math]::Floor($cursor / $pageSize)
    $width = [Math]::Max(1, [Console]::WindowWidth - 1)
    for ($row = 0; $row -le $rows; $row++) {
        [Console]::SetCursorPosition(0, $startTop + $row)
        $i = $page * $pageSize + $row
        $line = ''
        if ($row -eq $rows) {
            $line = if ($count -gt $pageSize) {
                '  Page {0}/{1}' -f ($page + 1), [Math]::Ceiling($count / $pageSize)
            } else {
                '  {0} tools' -f $count
            }
        } elseif ($i -lt $count) {
            $mark = if ($selected[$i]) { 'x' } else { ' ' }
            $pointer = if ($i -eq $cursor) { '>' } else { ' ' }
            $line = ('  {0} [{1}] {2,-10} - {3}' -f $pointer, $mark, $items[$i].Name, $items[$i].Desc)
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
            'Spacebar'   { $selected[$cursor] = -not $selected[$cursor]; Show-Menu }
            'A'          {
                $allOn = -not ($selected -contains $false)
                for ($i = 0; $i -lt $count; $i++) { $selected[$i] = -not $allOn }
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
    if ($selected[$i]) { $chosen += $items[$i].Name }
}

if ($chosen.Count -eq 0) {
    Write-Host 'No tools selected.'
    return
}

foreach ($tool in $chosen) {
    Write-Host "`n=== Installing $tool ==="
    $stem = $tool.Replace('-', '_')
    $scriptPath = Join-Path $PSScriptRoot "setup_$stem.ps1"
    $params = @{}
    if ($InstallDir -and $tool -in @('makers', 'dasel', 'micro', 'herdr', 'herdr-core', 'python', 'rclone', 'terraform')) {
        $params.InstallDir = $InstallDir
    }
    $global:LASTEXITCODE = 0
    & $scriptPath @params
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        throw "setup_$tool.ps1 failed: $LASTEXITCODE"
    }
}
