param(
    [string]$Root = 'D:\Nextcloud\Mixxx\LateDay\notsoclassic\buttons',
    [double]$Factor = 0.6,
    [double]$Floor = 0.4,
    [string]$StrokeColor = '#2b2b2b'
)

function Thin-Width([double]$value) {
    if ($value -gt 0.8) { return [Math]::Max($Floor, [Math]::Round($value * $Factor, 4)) }
    return $value
}

$count = 0
foreach ($file in Get-ChildItem $Root -Filter *.svg) {
    $text = [IO.File]::ReadAllText($file.FullName)
    $orig = $text

    $text = [regex]::Replace($text, 'stroke-width="([0-9]*\.?[0-9]+)"', {
        param($m)
        $v = Thin-Width ([double]$m.Groups[1].Value)
        'stroke-width="{0:0.####}"' -f $v
    })

    $text = [regex]::Replace($text, 'stroke-width:\s*([0-9]*\.?[0-9]+)', {
        param($m)
        $v = Thin-Width ([double]$m.Groups[1].Value)
        'stroke-width:{0:0.####}' -f $v
    })

    $replacement = 'stroke="' + $StrokeColor + '"'
    $text = $text.Replace('stroke="#000000"', $replacement)
    $text = $text.Replace('stroke="#000"', $replacement)
    $styleReplacement = 'stroke:' + $StrokeColor
    $text = [regex]::Replace($text, 'stroke:\s*#000000', $styleReplacement)
    $text = [regex]::Replace($text, 'stroke:\s*#000(?!0)', $styleReplacement)

    if ($text -ne $orig) {
        [IO.File]::WriteAllText($file.FullName, $text)
        $count++
    }
}
Write-Output "Thinned outlines in $count of $((Get-ChildItem $Root -Filter *.svg).Count) files"
