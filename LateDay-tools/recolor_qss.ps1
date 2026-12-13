param(
    [string]$Root = 'D:\Nextcloud\Mixxx\LateDay'
)

function Convert-HexColor([string]$hex, [string]$role) {
    $h = $hex.TrimStart('#')
    if ($h.Length -eq 3) { $h = "$($h[0])$($h[0])$($h[1])$($h[1])$($h[2])$($h[2])" }
    if ($h.Length -ne 6) { return $hex }
    $r = [Convert]::ToInt32($h.Substring(0,2),16)
    $g = [Convert]::ToInt32($h.Substring(2,2),16)
    $b = [Convert]::ToInt32($h.Substring(4,2),16)
    $max = [Math]::Max($r,[Math]::Max($g,$b)); $min = [Math]::Min($r,[Math]::Min($g,$b))
    $chroma = $max - $min
    $lum = (0.299*$r + 0.587*$g + 0.114*$b) / 255.0

    if ($role -eq 'text') {
        # Dark text stays dark; light text flips to dark
        if ($lum -gt 0.45) {
            if ($chroma -le 30) { return '#141414' }
            $scale = 0.25 / $lum
            $nr=[int][Math]::Min(255,[Math]::Round($r*$scale)); $ng=[int][Math]::Min(255,[Math]::Round($g*$scale)); $nb=[int][Math]::Min(255,[Math]::Round($b*$scale))
            return '#{0:x2}{1:x2}{2:x2}' -f $nr,$ng,$nb
        }
        return $hex
    }

    if ($role -eq 'bg') {
        if ($chroma -le 28) {
            $newLum = 0.985 + (0.35 - 0.985) * $lum
            $v = [int][Math]::Round($newLum * 255)
            return '#{0:x2}{1:x2}{2:x2}' -f $v,$v,$v
        }
        # Colored backgrounds (selection etc): keep hue, brighten
        if ($lum -lt 0.45) {
            $newLum = 0.82
            $scale = $newLum / $lum
            $nr=[int][Math]::Min(255,[Math]::Round($r*$scale)); $ng=[int][Math]::Min(255,[Math]::Round($g*$scale)); $nb=[int][Math]::Min(255,[Math]::Round($b*$scale))
            return '#{0:x2}{1:x2}{2:x2}' -f $nr,$ng,$nb
        }
        return $hex
    }

    if ($role -eq 'border') {
        if ($chroma -le 28) {
            $newLum = 0.80 + (0.45 - 0.80) * $lum
            $v = [int][Math]::Round($newLum * 255)
            return '#{0:x2}{1:x2}{2:x2}' -f $v,$v,$v
        }
        return $hex
    }

    return $hex
}

function Convert-Qss([string]$path) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '(?<prop>background-color|alternate-background-color|background|border-top|border-bottom|border-left|border-right|border|outline|selection-background-color|selection-color|color)\s*:\s*(?<val>[^;]+)'
    $new = [regex]::Replace($text, $pattern, {
        param($m)
        $prop = $m.Groups['prop'].Value.ToLower()
        $val = $m.Groups['val'].Value
        $role = if ($prop -match 'background') { 'bg' }
                elseif ($prop -match 'border|outline') { 'border' }
                else { 'text' }
        $newVal = [regex]::Replace($val, '#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b', { param($h) Convert-HexColor $h.Value $role })
        return "$($m.Groups['prop'].Value): $newVal"
    })
    # Handle rgba() dark backgrounds
    $new = [regex]::Replace($new, 'rgba\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)', {
        param($m)
        $r=[int]$m.Groups[1].Value; $g=[int]$m.Groups[2].Value; $b=[int]$m.Groups[3].Value; $a=$m.Groups[4].Value
        $c = Convert-HexColor ('#{0:x2}{1:x2}{2:x2}' -f $r,$g,$b) 'bg'
        $hh = $c.TrimStart('#')
        $nr=[Convert]::ToInt32($hh.Substring(0,2),16); $ng=[Convert]::ToInt32($hh.Substring(2,2),16); $nb=[Convert]::ToInt32($hh.Substring(4,2),16)
        return "rgba($nr, $ng, $nb, $a)"
    })
    [IO.File]::WriteAllText($path, $new)
}

foreach ($f in 'style.qss','style_brightsun.qss','style_notsoclassic.qss') {
    Convert-Qss (Join-Path $Root $f)
}
Write-Output 'QSS recolored'
