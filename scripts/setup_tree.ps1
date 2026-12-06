# 個別実行: .\setup_tree.ps1
$ErrorActionPreference = 'Stop'

$found = Get-Command tree.com -CommandType Application -ErrorAction SilentlyContinue
if ($found) {
    Write-Host "[SKIP] tree already exists: $($found.Source)"
    return
}
$sysTree = Join-Path $env:SystemRoot 'System32\tree.com'
if (Test-Path -LiteralPath $sysTree -PathType Leaf) {
    Write-Host "[SKIP] tree already exists: $sysTree"
    return
}
throw 'tree.com not found on this Windows system.'
