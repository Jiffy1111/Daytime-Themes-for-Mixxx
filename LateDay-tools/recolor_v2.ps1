param(
    [string]$Root = 'D:\Nextcloud\Mixxx\LateDay',
    [switch]$Restore
)

Add-Type -AssemblyName System.Drawing

function Get-Lum([int]$r, [int]$g, [int]$b) {
    return (0.299 * $r + 0.587 * $g + 0.114 * $b) / 255.0
}

function Convert-Rgb([int]$r, [int]$g, [int]$b, [string]$mode) {
    $max = [Math]::Max($r, [Math]::Max($g, $b))
    $min = [Math]::Min($r, [Math]::Min($g, $b))
    $chroma = $max - $min
    $lum = Get-Lum $r $g $b

    if ($mode -eq 'glyph') {
        if ($chroma -le 24) {
            if ($lum -lt 0.20) { $newLum = $lum } else { $newLum = 0.20 - ($lum - 0.20) * 0.125 }
            $v = [int][Math]::Round($newLum * 255)
            return @($v, $v, $v)
        }
        $newLum = $lum
        if ($lum -gt 0.80) { $newLum = 0.65 }
        elseif ($lum -lt 0.12) { $newLum = 0.20 }
        if ($lum -gt 0.0001) {
            $scale = $newLum / $lum
            $nr = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($r * $scale)))
            $ng = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($g * $scale)))
            $nb = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($b * $scale)))
            return @($nr, $ng, $nb)
        }
        return @($r, $g, $b)
    }

    if ($chroma -le 24) {
        $newLum = 0.97 + (0.20 - 0.97) * $lum
        $v = [int][Math]::Round($newLum * 255)
        return @($v, $v, $v)
    }
    if ($lum -lt 0.16) {
        $newLum = 0.16 + ($lum / 0.16) * 0.24
        $scale = if ($lum -gt 0.0001) { $newLum / $lum } else { 1.0 }
        $nr = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($r * $scale)))
        $ng = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($g * $scale)))
        $nb = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($b * $scale)))
        return @($nr, $ng, $nb)
    }
    return @($r, $g, $b)
}

function Convert-Hex([string]$hex, [string]$mode) {
    $h = $hex.TrimStart('#')
    if ($h.Length -eq 3) { $h = "$($h[0])$($h[0])$($h[1])$($h[1])$($h[2])$($h[2])" }
    if ($h.Length -ne 6) { return $hex }
    $r = [Convert]::ToInt32($h.Substring(0,2),16)
    $g = [Convert]::ToInt32($h.Substring(2,2),16)
    $b = [Convert]::ToInt32($h.Substring(4,2),16)
    $n = Convert-Rgb $r $g $b $mode
    return '#{0:x2}{1:x2}{2:x2}' -f $n[0],$n[1],$n[2]
}

function Get-Mode([string]$path) {
    $name = Split-Path $path -Leaf
    if ($path -match '\\buttons\\' -and $name -like 'btn__*') { return 'glyph' }
    if ($path -match '\\style\\' -and $name -match '^(menu_arrow|library_branch|vinyl_control|spinny_indicator|cover_default|autodj_status)') { return 'glyph' }
    return 'surface'
}

function Convert-SvgFile([string]$path, [string]$mode) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b'
    $new = [regex]::Replace($text, $pattern, { param($m) Convert-Hex $m.Value $mode })
    if ($new -ne $text) { [IO.File]::WriteAllText($path, $new) }
}

function Convert-PngFile([string]$path, [string]$mode) {
    $bmp = New-Object System.Drawing.Bitmap($path)
    $out = New-Object System.Drawing.Bitmap($bmp.Width, $bmp.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $bmp.Height; $y++) {
        for ($x = 0; $x -lt $bmp.Width; $x++) {
            $c = $bmp.GetPixel($x, $y)
            $n = Convert-Rgb $c.R $c.G $c.B $mode
            $out.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($c.A, $n[0], $n[1], $n[2]))
        }
    }
    $bmp.Dispose()
    $tmp = "$path.tmp.png"
    $out.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
    Move-Item -Force $tmp $path
}

$svgCount = 0
$pngCount = 0
Get-ChildItem $Root -Recurse -Filter *.svg | ForEach-Object {
    Convert-SvgFile $_.FullName (Get-Mode $_.FullName)
    $svgCount++
}
Get-ChildItem $Root -Recurse -Filter *.png | Where-Object { $_.Name -notmatch 'skin_preview' } | ForEach-Object {
    Convert-PngFile $_.FullName (Get-Mode $_.FullName)
    $pngCount++
}
Write-Output "Recolored $svgCount SVGs and $pngCount PNGs with glyph/surface modes"
