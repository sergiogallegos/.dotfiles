#requires -Version 7
param([switch]$Sublime)
$ErrorActionPreference = 'Stop'
$expected = if ($Sublime) { 7 } else { 3 }
$root = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-$([guid]::NewGuid())"
$scriptPath = Join-Path $PSScriptRoot 'configs.ps1'
try {
    & $scriptPath -Sublime:$Sublime -TestRoot $root | Out-Null
    if (Test-Path -LiteralPath $root) { throw 'Preview wrote files' }
    & $scriptPath -Sublime:$Sublime -TestRoot $root -Apply | Out-Null
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -Force -File)
    if ($files.Count -ne $expected) { throw 'Missing templates' }
    if ($Sublime) {
        $dir = Join-Path $root 'AppData/Roaming/Sublime Text/Packages/User'
        foreach ($file in $files) {
            $text = Get-Content -LiteralPath $file.FullName -Raw
            if ($text -match '@[A-Z-]+@') { throw 'Unresolved tool path' }
            $text | ConvertFrom-Json | Out-Null
        }
        foreach ($syntax in 'TypeScript','TSX') {
            $data = Get-Content -LiteralPath "$dir/$syntax.sublime-settings" -Raw | ConvertFrom-Json
            if (!(Test-Path -LiteralPath $data.JsPrettier.prettier_cli_path -PathType Leaf) -or
                !$data.JsPrettier.auto_format_on_save_requires_prettier_config) { throw 'Invalid Prettier settings' }
        }
    }
    foreach ($file in $files) { Set-Content -LiteralPath $file.FullName -Value 'custom' }
    & $scriptPath -Sublime:$Sublime -TestRoot $root -Apply | Out-Null
    & $scriptPath -Sublime:$Sublime -TestRoot $root -Replace | Out-Null
    foreach ($file in $files) {
        if ((Get-Content -LiteralPath $file.FullName -Raw).Trim() -ne 'custom') { throw 'Conflict overwritten' }
    }
    & $scriptPath -Sublime:$Sublime -TestRoot $root -Apply -Replace | Out-Null
    $repeat = @(& $scriptPath -Sublime:$Sublime -TestRoot $root -Apply -Replace)
    if (($repeat -like 'Unchanged *').Count -ne $expected) { throw 'Repeat restore changed files' }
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
