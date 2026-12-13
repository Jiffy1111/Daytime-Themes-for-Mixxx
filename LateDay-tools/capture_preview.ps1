param(
    [Parameter(Mandatory=$true)][string]$OutputPath,
    [int]$CropTop = 31,
    [int]$TaskbarHeight = 48,
    [int]$TargetWidth = 1920,
    [int]$TargetHeight = 1057
)

Add-Type -AssemblyName System.Windows.Forms,System.Drawing

$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($screen.Location, [System.Drawing.Point]::Empty, $screen.Size)
$g.Dispose()

# Crop out OS title bar at top and the bottom taskbar
$cropHeight = $screen.Height - $CropTop - $TaskbarHeight
$crop = New-Object System.Drawing.Bitmap $screen.Width, $cropHeight
$g = [System.Drawing.Graphics]::FromImage($crop)
$g.DrawImage($bmp, (New-Object System.Drawing.Rectangle 0,0,$screen.Width,$cropHeight), (New-Object System.Drawing.Rectangle 0,$CropTop,$screen.Width,$cropHeight), [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose()
$bmp.Dispose()

$out = New-Object System.Drawing.Bitmap $TargetWidth, $TargetHeight
$g = [System.Drawing.Graphics]::FromImage($out)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($crop, 0, 0, $TargetWidth, $TargetHeight)
$g.Dispose()
$out.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$crop.Dispose()
$out.Dispose()
Write-Output "Saved $OutputPath ($TargetWidth x $TargetHeight), cropped $TaskbarHeight px bottom"
