param(
    [string]$Root = 'D:\Nextcloud\Mixxx\LateDay',
    [double]$DarkTarget = 0.97,
    [double]$LightTarget = 0.20
)

Add-Type -AssemblyName System.Drawing

function Convert-Rgb([int]$r, [int]$g, [int]$b, [double]$darkTarget, [double]$lightTarget) {
    $max = [Math]::Max($r, [Math]::Max($g, $b))
    $min = [Math]::Min($r, [Math]::Min($g, $b))
    $lum = (0.299 * $r + 0.587 * $g + 0.114 * $b) / 255.0
    $chroma = $max - $min

    # Neutral / near-neutral: remap full luminance range from dark to bright
    if ($chroma -le 24) {
        $newLum = $darkTarget + ($lightTarget - $darkTarget) * $lum
        $v = [int][Math]::Round($newLum * 255)
        return @($v, $v, $v)
    }

    # Chromatic: preserve hue/saturation, lift only very dark colors toward mid
    $newLum = $lum
    if ($lum -lt 0.20) {
        $newLum = 0.20 + ($lum / 0.20) * 0.35
    }
    $scale = if ($lum -gt 0.0001) { $newLum / $lum } else { 1.0 }
    $nr = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($r * $scale)))
    $ng = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($g * $scale)))
    $nb = [int][Math]::Min(255, [Math]::Max(0, [Math]::Round($b * $scale)))
    return @($nr, $ng, $nb)
}

function Convert-Hex([string]$hex) {
    $h = $hex.TrimStart('#')
    if ($h.Length -eq 3) { $h = "$($h[0])$($h[0])$($h[1])$($h[1])$($h[2])$($h[2])" }
    if ($h.Length -ne 6) { return $hex }
    $r = [Convert]::ToInt32($h.Substring(0,2),16)
    $g = [Convert]::ToInt32($h.Substring(2,2),16)
    $b = [Convert]::ToInt32($h.Substring(4,2),16)
    $n = Convert-Rgb $r $g $b $DarkTarget $LightTarget
    return '#{0:x2}{1:x2}{2:x2}' -f $n[0],$n[1],$n[2]
}

function Convert-SvgFile([string]$path) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b'
    $new = [regex]::Replace($text, $pattern, { param($m) Convert-Hex $m.Value })
    if ($new -ne $text) { [IO.File]::WriteAllText($path, $new) }
}

function Convert-PngFile([string]$path) {
    $bmp = New-Object System.Drawing.Bitmap($path)
    $out = New-Object System.Drawing.Bitmap($bmp.Width, $bmp.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $bmp.Height; $y++) {
        for ($x = 0; $x -lt $bmp.Width; $x++) {
            $c = $bmp.GetPixel($x, $y)
            $n = Convert-Rgb $c.R $c.G $c.B $DarkTarget $LightTarget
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
Get-ChildItem $Root -Recurse -Filter *.svg | ForEach-Object { Convert-SvgFile $_.FullName; $svgCount++ }
Get-ChildItem $Root -Recurse -Filter *.png | Where-Object { $_.Name -notmatch 'skin_preview' } | ForEach-Object { Convert-PngFile $_.FullName; $pngCount++ }
Write-Output "Recolored $svgCount SVGs and $pngCount PNGs"
