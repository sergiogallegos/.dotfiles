# Render the shared Sublime templates using native executables and npm entry points.
function Get-SublimeSettings {
    $templates = Join-Path $PSScriptRoot '../macos/home/Library/Application Support/Sublime Text/Packages/User'
    $modules = npm.cmd root -g
    if ($LASTEXITCODE -ne 0 -or !$modules) { throw 'Cannot locate global npm packages' }

    function Get-NpmEntryPoint($package, $command) {
        $dir = Join-Path $modules $package
        $manifest = Get-Content -LiteralPath (Join-Path $dir 'package.json') -Raw | ConvertFrom-Json
        $bin = if ($manifest.bin -is [string]) { $manifest.bin } else { $manifest.bin.$command }
        if (!$bin) { throw "Missing npm entry point for $command" }
        return (Get-Item -LiteralPath (Join-Path $dir $bin)).FullName
    }

    $paths = @{
        '@NODE@' = (Get-Command node.exe -CommandType Application).Source
        '@RUST-ANALYZER@' = (Get-Command rust-analyzer.exe -CommandType Application).Source
        '@PYRIGHT-LANGSERVER@' = Get-NpmEntryPoint pyright pyright-langserver
        '@TYPESCRIPT-LANGUAGE-SERVER@' = Get-NpmEntryPoint typescript-language-server typescript-language-server
    }
    $prettier = Get-NpmEntryPoint prettier prettier
    $settings = [ordered]@{}
    foreach ($syntax in 'Preferences','Package Control','LanguageServers','LSP','Rust','TypeScript','TSX') {
        $name = "$syntax.sublime-settings"
        $text = Get-Content -LiteralPath (Join-Path $templates $name) -Raw
        foreach ($tag in $paths.Keys) {
            $text = $text.Replace('"' + $tag + '"', (ConvertTo-Json $paths[$tag] -Compress))
        }
        if ($text -match '@[A-Z-]+@') { throw "Unresolved placeholder in $name" }
        $data = ConvertFrom-Json $text -AsHashtable
        if ($syntax -in 'TypeScript','TSX') {
            # Node must run the JavaScript entry point, not the Windows command wrapper.
            $data.JsPrettier.prettier_cli_path = $prettier
            $text = ($data | ConvertTo-Json -Depth 12) + [Environment]::NewLine
        }
        $settings[$name] = $text
    }
    return $settings
}
