#requires -Version 7
param(
    [switch]$Sublime,
    [switch]$Apply,
    [switch]$Replace,
    [ValidateNotNullOrEmpty()][string]$TestRoot
)
$ErrorActionPreference = 'Stop'
if ($TestRoot) {
    $base = [IO.Path]::GetFullPath($TestRoot, $PWD.Path)
    $shell = Join-Path $base 'Documents/PowerShell/Microsoft.PowerShell_profile.ps1'
    $terminal = Join-Path $base '.wezterm.lua'
    $promptFile = Join-Path $base '.config/starship.toml'
} else {
    $shell = $PROFILE.CurrentUserCurrentHost
    $terminal = $env:WEZTERM_CONFIG_FILE ?? (Join-Path $HOME '.wezterm.lua')
    $promptFile = $env:STARSHIP_CONFIG ?? (Join-Path ($env:XDG_CONFIG_HOME ?? "$HOME/.config") 'starship.toml')
}
$targets = [ordered]@{
    'Microsoft.PowerShell_profile.ps1' = $shell
    'wezterm.lua' = $terminal
    'starship.toml' = $promptFile
}
if ($Sublime) {
    . "$PSScriptRoot/sublime.ps1"
    $settings = Get-SublimeSettings
    $appData = if ($TestRoot) { Join-Path $base 'AppData/Roaming' } else { $env:APPDATA }
    $targets = [ordered]@{}
    foreach ($name in $settings.Keys) {
        $targets[$name] = Join-Path $appData "Sublime Text/Packages/User/$name"
    }
}
foreach ($name in $targets.Keys) {
    $content = if ($Sublime) { $settings[$name] } else {
        Get-Content -LiteralPath (Join-Path $PSScriptRoot "config/$name") -Raw
    }
    $dest = $targets[$name]
    if (![IO.Path]::IsPathFullyQualified($dest)) { throw "Expected absolute destination for $name" }
    $existing = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($existing) {
        if ($existing.PSIsContainer -or $existing.LinkType) { throw "Refusing directory or link at $dest" }
        if ([IO.File]::ReadAllText($dest) -ceq $content) {
            Write-Output "Unchanged $dest"
            continue
        }
        if (!$Replace) {
            Write-Output "Keeping local changes at $dest"
            continue
        }
        Write-Output "Back up and replace $dest"
        if ($Apply) {
            $backup = "$dest.bak-$([guid]::NewGuid())"
            [IO.File]::Copy($dest, $backup)
            Write-Output "Backup saved to $backup"
            [IO.File]::WriteAllText($dest, $content)
        }
    } else {
        Write-Output "Create $dest"
        if ($Apply) {
            [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest)) | Out-Null
            New-Item -ItemType File -Path $dest -Value $content | Out-Null
        }
    }
}
