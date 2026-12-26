#requires -Version 7
param(
    [ValidateSet('Core', 'Toolchains', 'Extensions')]
    [string]$Group = 'Core',
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$list = @{ Core = 'packages.txt'; Toolchains = 'toolchains.txt'; Extensions = 'extensions.txt' }
$ids = @(Get-Content -LiteralPath (Join-Path $PSScriptRoot $list[$Group]) |
    Where-Object { $_ -and -not $_.StartsWith('#') })
foreach ($id in $ids) {
    if ($id -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._+-]*$') { throw 'Invalid package ID' }
}
foreach ($id in $ids) {
    Write-Output "$Group requested $id"
    if (!$Apply) { continue }
    if ($Group -eq 'Extensions') {
        code --install-extension $id
    } else {
        winget install --id $id --exact --source winget --no-upgrade
    }
    if ($LASTEXITCODE -ne 0) { throw "Install failed for $id ($LASTEXITCODE)" }
}
