# PowerShell 7 on Windows
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$ids = @(Get-Content -LiteralPath (Join-Path $PSScriptRoot 'packages.txt') |
    Where-Object { $_ -and -not $_.StartsWith('#') })
foreach ($id in $ids) {
    if ($id -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._+-]*$') { throw "Invalid package ID" }
}
if (!$ids.Count) { Write-Output 'No reviewed packages yet. Run inventory.ps1 first.' }
foreach ($id in $ids) {
    Write-Output "Requested package $id"
    if ($Apply) {
        winget install --id $id --exact --source winget --no-upgrade
        if ($LASTEXITCODE -ne 0) { throw "WinGet failed for $id ($LASTEXITCODE)" }
    }
}
