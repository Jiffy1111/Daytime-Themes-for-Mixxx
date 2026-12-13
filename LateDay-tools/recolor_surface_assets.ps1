param(
    [string[]]$Paths
)

Add-Type -AssemblyName System.Drawing

function Convert-Rgb([int]$r, [int]$g, [int]$b) {
    $max = [Math]::Max($r, [Math]::Max($g, $b))
    $min = [Math]::Min($r, [Math]::Min($g, $b))
    $chroma = $max - $min
    $lum = (0.299 * $r + 0.587 * $g + 0.114 * $b) / 255.0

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

function Convert-Hex([string]$hex) {
    $h = $hex.TrimStart('#')
    if ($h.Length -eq 3) { $h = "$($h[0])$($h[0])$($h[1])$($h[1])$($h[2])$($h[2])" }
    if ($h.Length -ne 6) { return $hex }
    $r = [Convert]::ToInt32($h.Substring(0,2),16)
    $g = [Convert]::ToInt32($h.Substring(2,2),16)
    $b = [Convert]::ToInt32($h.Substring(4,2),16)
    $n = Convert-Rgb $r $g $b
    return '#{0:x2}{1:x2}{2:x2}' -f $n[0],$n[1],$n[2]
}

foreach ($path in $Paths) {
    if ($path -like '*.svg') {
        $text = [IO.File]::ReadAllText($path)
        $new = [regex]::Replace($text, '#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b', { param($m) Convert-Hex $m.Value })
        [IO.File]::WriteAllText($path, $new)
    } elseif ($path -like '*.png') {
        $bmp = New-Object System.Drawing.Bitmap($path)
        $out = New-Object System.Drawing.Bitmap($bmp.Width, $bmp.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            for ($x = 0; $x -lt $bmp.Width; $x++) {
                $c = $bmp.GetPixel($x, $y)
                $n = Convert-Rgb $c.R $c.G $c.B
                $out.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($c.A, $n[0], $n[1], $n[2]))
            }
        }
        $bmp.Dispose()
        $tmp = "$path.tmp.png"
        $out.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
        $out.Dispose()
        Move-Item -Force $tmp $path
    }
}
Write-Output "Reapplied surface recolor to $($Paths.Count) files"
