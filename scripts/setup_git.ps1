$ErrorActionPreference = 'Stop'
$found = Get-Command 'git.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] git already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] git: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
