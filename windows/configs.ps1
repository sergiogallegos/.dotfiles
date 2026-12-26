#requires -Version 7
param(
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
foreach ($name in $targets.Keys) {
    $source = Join-Path $PSScriptRoot "config/$name"
    $dest = $targets[$name]
    if (![IO.Path]::IsPathFullyQualified($dest)) { throw "Expected absolute destination for $name" }
    $existing = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($existing) {
        if ($existing.PSIsContainer -or $existing.LinkType) { throw "Refusing directory or link at $dest" }
        if ((Get-FileHash -LiteralPath $source).Hash -eq (Get-FileHash -LiteralPath $dest).Hash) {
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
            [IO.File]::Copy($source, $dest, $true)
        }
    } else {
        Write-Output "Create $dest"
        if ($Apply) {
            [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest)) | Out-Null
            [IO.File]::Copy($source, $dest)
        }
    }
}
