param(
    [string]$OutDir = 'D:\Nextcloud\Mixxx\LateDay\brightsun\buttons'
)

$svgs = @{
'btn__slip.svg' = @"
<svg width="42" height="36" version="1.1" viewBox="0 0 21 18" xmlns="http://www.w3.org/2000/svg">
  <path d="M7.3334 14.97 1 4.0003h12.666L7.3334 14.97z" fill="#4a4a4a" stroke="#3a3a3a" stroke-linejoin="miter" stroke-width="0.6"/>
  <path d="M7.3333 4.0003l6.3333 10.965 6.3333-10.965H7.3333zm2.9292 1.7021h6.8083l-3.4042 5.8979-3.4042-5.8979z" fill="#4a4a4a" stroke="#3a3a3a" stroke-linejoin="miter" stroke-width="0.6"/>
</svg>
"@
'btn__quantize.svg' = @"
<svg width="42" height="36" version="1.1" viewBox="0 0 21 18" xmlns="http://www.w3.org/2000/svg">
  <path d="M9.156 4c-2.7614 0-5 2.2386-5 5s2.2386 5 5 5h7.844v-3h-7.969c-1.1046 0-2-.89543-2-2 0-1.1046.89543-2 2-2h7.969V4H9.156z" fill="#4a4a4a"/>
  <path d="M17 11h-3v3h3zM17 4h-2.9896v3h2.9896z" fill="#4a4a4a"/>
</svg>
"@
'btn__keylock.svg' = @"
<svg width="42" height="36" version="1.1" viewBox="0 0 21 18" xmlns="http://www.w3.org/2000/svg">
  <path d="M10.5 2.5c-1.3568 0-2.5597.6128-3.3848 1.5625l1.5039 1.3066c.45838-.52834 1.1265-.86914 1.8809-.86914 1.3807 0 2.5 1.1193 2.5 2.5v1h2v-1c0-2.4853-2.0147-4.5-4.5-4.5zM10 10v3h1v-3zM4.5 8h13v7h-13z" fill="#4a4a4a"/>
</svg>
"@
'btn__eject.svg' = @"
<svg width="42" height="36" version="1.1" viewBox="0 0 21 18" xmlns="http://www.w3.org/2000/svg">
  <path d="M4.4322 11 11 3.728 17.5677 11H4.4322z" fill="#4a4a4a"/>
  <rect x="5" y="12.1232" width="12" height="2.8768" fill="#4a4a4a"/>
</svg>
"@
'btn__beat_curpos.svg' = @"
<svg width="42" height="36" version="1.1" viewBox="0 0 21 18" xmlns="http://www.w3.org/2000/svg">
  <rect x="2" y="4" width="17" height="10" fill="none" stroke="#4a4a4a" stroke-width="0.8"/>
  <path d="M2 4v6h2V4zM7 4v10h2V4zM12 4v10h2V4zM17 4v10h2V4zM2 12v2h2v-2z" fill="#4a4a4a"/>
</svg>
"@
}
foreach($k in $svgs.Keys){ [IO.File]::WriteAllText((Join-Path $OutDir $k), $svgs[$k]) }

$src = 'C:\Program Files\Mixxx\skins\LateNight\palemoon\buttons'
$activeNames = 'btn__eject_active_12.svg','btn__eject_active_34.svg','btn__repeat_active_12.svg','btn__repeat_active_34.svg','btn__quantize_active_12.svg','btn__quantize_active_34.svg','btn__slip_active_12.svg','btn__slip_active_34.svg','btn__keylock_active_12.svg','btn__keylock_active_34.svg','btn__beat_curpos_active_12.svg','btn__beat_curpos_active_34.svg'
foreach($n in $activeNames){
    $t=[IO.File]::ReadAllText("$src\$n")
    $t=$t.Replace('#988f86','#8a6d4a').Replace('#e6e6e6','#4a4a4a')
    $bg = '  <rect x="0.35" y="0.35" width="20.3" height="17.3" rx="1.2" fill="#64ff00"/>' + "`n"
    $t = $t -replace '(<svg[^>]*>\s*)', "`$1$bg"
    [IO.File]::WriteAllText((Join-Path $OutDir $n), $t)
}

$repeatSrc = 'C:\Program Files\Mixxx\skins\LateNight\palemoon\buttons\btn__repeat.svg'
$t = [IO.File]::ReadAllText($repeatSrc)
$t = [regex]::Replace($t,'stroke-width="([0-9]*\.?[0-9]+)"',{ param($m) $v=[double]$m.Groups[1].Value; if($v -gt 1.0){ 'stroke-width="{0:0.##}"' -f ($v*0.55) }else{ $m.Value } })
$t = $t.Replace('stroke="#000000"','stroke="#3a3a3a"').Replace('stroke="#000"','stroke="#3a3a3a"').Replace('stroke-linecap="round"','stroke-linecap="square"').Replace('stroke-linejoin="round"','stroke-linejoin="miter"')
[IO.File]::WriteAllText((Join-Path $OutDir 'btn__repeat.svg'), $t)
Write-Output 'Reverted transport icons to dark glyph / warm-accent style'
