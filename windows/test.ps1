#requires -Version 7
$ErrorActionPreference = 'Stop'
$root = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-$([guid]::NewGuid())"
$scriptPath = Join-Path $PSScriptRoot 'configs.ps1'
try {
    & $scriptPath -TestRoot $root | Out-Null
    if (Test-Path -LiteralPath $root) { throw 'Preview wrote files' }
    & $scriptPath -TestRoot $root -Apply | Out-Null
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -Force -File)
    if ($files.Count -ne 3) { throw 'Missing templates' }
    foreach ($file in $files) { Set-Content -LiteralPath $file.FullName -Value 'custom' }
    & $scriptPath -TestRoot $root -Apply | Out-Null
    & $scriptPath -TestRoot $root -Replace | Out-Null
    foreach ($file in $files) {
        if ((Get-Content -LiteralPath $file.FullName -Raw).Trim() -ne 'custom') { throw 'Conflict overwritten' }
    }
    & $scriptPath -TestRoot $root -Apply -Replace | Out-Null
    $repeat = @(& $scriptPath -TestRoot $root -Apply -Replace)
    if (($repeat -like 'Unchanged *').Count -ne 3) { throw 'Repeat restore changed files' }
    foreach ($file in $files) {
        $backups = @(Get-ChildItem -LiteralPath $file.DirectoryName -Filter "$($file.Name).bak-*" -Force)
        if ($backups.Count -ne 1 -or (Get-Content -LiteralPath $backups[0].FullName) -ne 'custom') {
            throw 'Incorrect backup'
        }
    }
    Write-Output 'Config tests passed'
} finally {
    if ((Test-Path -LiteralPath $root) -and (Resolve-Path -LiteralPath $root).Path -eq $root) {
        Remove-Item -LiteralPath $root -Recurse -Force
    }
}
