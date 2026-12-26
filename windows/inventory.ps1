# PowerShell 7 on Windows. Keep the original export in an ignored directory.
$ErrorActionPreference = 'Stop'
$out = Join-Path $PSScriptRoot '../.local/windows'
New-Item -ItemType Directory -Path $out -Force | Out-Null
$raw = Join-Path $out 'winget.json'
winget export --output $raw --source winget --disable-interactivity
if ($LASTEXITCODE -ne 0) { throw "WinGet export failed ($LASTEXITCODE)" }
$data = Get-Content -Raw -LiteralPath $raw | ConvertFrom-Json
$ids = @($data.Sources | ForEach-Object { $_.Packages } |
    ForEach-Object { $_.PackageIdentifier } | Where-Object { $_ } | Sort-Object -Unique)
Set-Content -LiteralPath (Join-Path $out 'candidates.txt') -Value $ids -Encoding utf8
Write-Output "$($ids.Count) local candidates. Review before updating packages.txt."
