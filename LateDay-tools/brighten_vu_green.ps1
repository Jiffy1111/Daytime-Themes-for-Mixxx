param(
    [string]$Dir = 'D:\Nextcloud\Mixxx\LateDay\brightsun\style',
    [string]$BrightGreen = '100,210,0',
    [string]$DarkGreen = '45,120,0',
    [string]$AltGreen = '110,220,0',
    [string]$Olive = '170,200,0'
)

Add-Type -AssemblyName System.Drawing

$map = @{
    '91,156,0'  = $BrightGreen
    '40,69,0'   = $DarkGreen
    '112,145,0' = $AltGreen
    '45,61,0'   = $DarkGreen
    '152,144,27'= $Olive
}

foreach ($file in Get-ChildItem $Dir -Filter 'vu*_active.png') {
    $bmp = New-Object System.Drawing.Bitmap($file.FullName)
    $out = New-Object System.Drawing.Bitmap($bmp.Width, $bmp.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $bmp.Height; $y++) {
        for ($x = 0; $x -lt $bmp.Width; $x++) {
            $c = $bmp.GetPixel($x, $y)
            $key = '{0},{1},{2}' -f $c.R, $c.G, $c.B
            if ($map.ContainsKey($key)) {
                $p = $map[$key] -split ','
                $out.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($c.A, [int]$p[0], [int]$p[1], [int]$p[2]))
            } else {
                $out.SetPixel($x, $y, $c)
            }
        }
    }
    $bmp.Dispose()
    $tmp = "$($file.FullName).tmp"
    $out.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
    Move-Item -Force $tmp $file.FullName
}
Write-Output 'VU greens brightened'
