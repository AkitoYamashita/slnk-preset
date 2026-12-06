$ErrorActionPreference = 'Stop'
$found = Get-Command 'rustup.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] rustup already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] rustup: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
