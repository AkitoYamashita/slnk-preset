$ErrorActionPreference = 'Stop'
$found = Get-Command 'rsync.exe' -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] rsync already exists: $($found.Source)"
    return
}
Write-Host '[SKIP] rsync: automatic installation is unsupported on Windows; use Ubuntu/WSL or install manually.'
