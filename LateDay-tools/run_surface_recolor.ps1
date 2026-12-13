$paths = Get-Content 'D:\Nextcloud\Mixxx\LateDay-tools\paths.txt'
& 'D:\Nextcloud\Mixxx\LateDay-tools\recolor_surface_assets.ps1' -Paths $paths
Write-Output "Processed $($paths.Count) files"
