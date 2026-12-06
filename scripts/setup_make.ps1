$ErrorActionPreference = 'Stop'
$found = Get-Command 'make.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] make already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] make: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
