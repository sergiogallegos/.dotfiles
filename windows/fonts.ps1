#requires -Version 7
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$url = 'https://android.googlesource.com/platform/frameworks/base/+/android-4.4_r1/data/fonts/DroidSansMono.ttf?format=TEXT'
$hash = '12B552DE765DC1265D64F9F5566649930DDE4DBA07DA0251D9F92801E70A1047'
$cache = Join-Path $PSScriptRoot '../.local/windows/DroidSansMono.ttf'
$target = Join-Path $env:LOCALAPPDATA 'Microsoft/Windows/Fonts/DroidSansMono.ttf'
$key = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
$name = 'Droid Sans Mono (TrueType)'
Add-Type -AssemblyName System.Drawing
if ('Droid Sans Mono' -in ([Drawing.Text.InstalledFontCollection]::new()).Families.Name) {
    Write-Output 'Droid Sans Mono already installed'
    return
}
if ((Test-Path -LiteralPath $target) -or (Get-ItemProperty -LiteralPath $key -Name $name -ErrorAction SilentlyContinue)) {
    throw 'Existing font file or registration. Sign out and back in, then check again.'
}
Write-Output "Install Droid Sans Mono for current user at $target"
if (!$Apply) { return }
if (!(Test-Path -LiteralPath $cache)) {
    $response = Invoke-WebRequest $url
    [IO.Directory]::CreateDirectory((Split-Path $cache)) | Out-Null
    [IO.File]::WriteAllBytes($cache, [Convert]::FromBase64String([string]$response.Content))
}
if ((Get-FileHash $cache).Hash -ne $hash) { throw 'Unexpected font hash' }
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class DotfilesFont {
    [DllImport("gdi32.dll", CharSet=CharSet.Unicode)]
    public static extern int AddFontResourceW(string file);
    [DllImport("user32.dll")]
    public static extern bool SendNotifyMessageW(IntPtr hwnd, uint msg, IntPtr wp, IntPtr lp);
}
'@
[IO.Directory]::CreateDirectory((Split-Path $target)) | Out-Null
if (!(Test-Path $key)) { New-Item $key | Out-Null }
[IO.File]::Copy($cache, $target)
try {
    New-ItemProperty $key -Name $name -Value $target -PropertyType String | Out-Null
} catch {
    Remove-Item -LiteralPath $target
    throw
}
if (![DotfilesFont]::AddFontResourceW($target)) { Write-Warning 'Sign out and back in to load the font.' }
[DotfilesFont]::SendNotifyMessageW(0xffff, 0x001D, 0, 0) | Out-Null
