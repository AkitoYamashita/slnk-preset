$ErrorActionPreference = 'Stop'
$found = Get-Command 'vim.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] vim already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] vim: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
