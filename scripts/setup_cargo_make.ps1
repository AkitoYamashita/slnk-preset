$ErrorActionPreference = 'Stop'
$found = Get-Command 'cargo-make.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] cargo-make already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] cargo-make: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
