# 個別実行: .\setup_extra.ps1
# チェックボックス形式で追加ツールを選択して導入する。
param([string]$InstallDir)
$ErrorActionPreference = 'Stop'

if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
    throw "Interactive terminal required. Run 'slnk preset --task install:<tool>' directly."
}

$items = @(
    @{ Name = 'awscli';   Desc = 'AWS CLI v2' },
    @{ Name = 'gcloud';   Desc = 'Google Cloud CLI' },
    @{ Name = 'docker';   Desc = 'Docker Desktop' },
    @{ Name = 'rustdesk'; Desc = 'RustDesk (Windows / macOS)' }
)
$selected = @($false, $false, $false, $false)
$cursor = 0
$count = $items.Count

Write-Host 'Select extra tools to install (Up/Down: move, Space: toggle, a: all, Enter: run, q: cancel):'

# 描画用の空行を確保して開始行を記録する。
for ($i = 0; $i -lt $count; $i++) { Write-Host '' }
$startTop = [Math]::Max(0, [Console]::CursorTop - $count)

function Show-Menu {
    for ($i = 0; $i -lt $count; $i++) {
        [Console]::SetCursorPosition(0, $startTop + $i)
        $mark = if ($selected[$i]) { 'x' } else { ' ' }
        $pointer = if ($i -eq $cursor) { '>' } else { ' ' }
        $line = ('  {0} [{1}] {2,-10} - {3}' -f $pointer, $mark, $items[$i].Name, $items[$i].Desc)
        $pad = [Math]::Max(0, [Console]::WindowWidth - 1 - $line.Length)
        Write-Host -NoNewline ($line + (' ' * $pad))
    }
    [Console]::SetCursorPosition(0, $startTop + $count)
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
    $scriptPath = Join-Path $PSScriptRoot "setup_$tool.ps1"
    & $scriptPath
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        throw "setup_$tool.ps1 failed: $LASTEXITCODE"
    }
}
