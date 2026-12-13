param(
    [string]$OutDir = 'D:\Nextcloud\Mixxx\LateDay\brightsun\buttons',
    [string]$Red = '#c93030',
    [string]$Green = '#2f9e2f'
)

$glyphs = [ordered]@{
    'slip' = @(
        @{ d = 'M7.3334 13.7 2.5 5.5h9.666L7.3334 13.7z'; fill = $false },
        @{ d = 'M7.3333 5.5l4.6667 8.0827L16.6667 5.5H7.3333zm2.1602 1.2557h5.0148l-2.5074 4.3434-2.5074-4.3434z'; fill = $false }
    )
    'quantize' = @(
        @{ d = 'M9.156 4.8c-2.3224 0-4.2 1.8776-4.2 4.2s1.8776 4.2 4.2 4.2h6.594v-2.5h-6.719c-.8273 0-1.5-.6727-1.5-1.5s.6727-1.5 1.5-1.5h6.719v-2.5H9.156z'; fill = $true },
        @{ d = 'M15.75 9.25h-2.5v2.5h2.5zM15.75 4.75h-2.4896v2.5h2.4896z'; fill = $true }
    )
    'keylock' = @(
        @{ d = 'M10.5 3.2c-1.1435 0-2.1529.5161-2.8461 1.319l1.2663 1.1013c.386-.4449.947-.7309 1.5798-.7309 1.1115 0 2 .8885 2 2v.8h1.6v-.8c0-1.9864-1.6067-3.6-3.6-3.6zM10 9.4v2.4h.8v-2.4zM5.2 8.8h10.6v5.6H5.2z'; fill = $true }
    )
    'eject' = @(
        @{ d = 'M4.4322 10.4 10.5 4.254 16.5677 10.4H4.4322z'; fill = $true },
        @{ d = 'M5.5 11.6h10v2.1h-10z'; fill = $true }
    )
    'repeat' = @(
        @{ d = 'M12.2 2.3v2.1H7.2c-2.17 0-3.9 1.73-3.9 3.9 0 .28.037.55.1.8l1.4-.81c-.02-.25-.03-.5-.03-.76 0-1.28.97-2.3 2.23-2.3h5.2v2.3l4.93-2.85L12.2 2.3z'; fill = $true },
        @{ d = 'M17.6 10.2l-1.4 0.8c-.02 1.28-.97 2.3-2.23 2.3H8.78v-2.3L5.34 13.2l3.44 2.0v-1.94h5.2c2.17 0 3.9-1.73 3.9-3.9 0-.28-.037-.55-.1-.8z'; fill = $true }
    )
    'beat_curpos' = @(
        @{ d = 'M2.8 4.8v5h1.6v-5zM7.2 4.8v8.4h1.6V4.8zM11.6 4.8v8.4h1.6V4.8zM16 4.8v8.4h1.6V4.8zM2.8 12v1.6h1.6V12z'; fill = $true }
    )
}

function New-Icon([string]$path, [string]$glyphName, [string]$fill, [array]$paths) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<svg width="42" height="36" version="1.1" viewBox="0 0 21 18" xmlns="http://www.w3.org/2000/svg">')
    [void]$sb.AppendLine("  <rect x=""0.35"" y=""0.35"" width=""20.3"" height=""17.3"" rx=""1.2"" fill=""$fill"" stroke=""#000000"" stroke-width=""0.45""/>")
    foreach ($p in $paths) {
        if ($p.fill) {
            [void]$sb.AppendLine("  <path d=""$($p.d)"" fill=""#000000""/>")
        } else {
            [void]$sb.AppendLine("  <path d=""$($p.d)"" fill=""none"" stroke=""#000000"" stroke-linejoin=""miter"" stroke-width=""0.55""/>")
        }
    }
    [void]$sb.AppendLine('</svg>')
    [IO.File]::WriteAllText($path, $sb.ToString())
}

foreach ($name in $glyphs.Keys) {
    $paths = $glyphs[$name]
    $suffixes = @('', '_active_12', '_active_34')
    foreach ($suffix in $suffixes) {
        $color = if ($suffix -eq '') { $Red } else { $Green }
        $file = Join-Path $OutDir "btn__$name$suffix.svg"
        New-Icon $file $name $color $paths
    }
}
Write-Output "Generated 18 transport icons in $OutDir"
