$ErrorActionPreference = 'Stop'
$found = Get-Command 'htop.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] htop already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] htop: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
