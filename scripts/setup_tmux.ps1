$ErrorActionPreference = 'Stop'
$found = Get-Command 'tmux.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] tmux already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] tmux: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
