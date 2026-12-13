$p = 'D:\Nextcloud\Mixxx\LateDay\skin.xml'
$q = [IO.File]::ReadAllText($p)

$repls = [ordered]@{
  # BrightSun
  '<SetVariable name="BgColorOverview_12">#19191a</SetVariable>' = '<SetVariable name="BgColorOverview_12">#f2f2f2</SetVariable>'
  '<SetVariable name="BgColorOverview_34">#001b23</SetVariable>' = '<SetVariable name="BgColorOverview_34">#e6f4f6</SetVariable>'
  '<SetVariable name="BgColorOverview_SamPre">rgba(15, 15, 15, 20)</SetVariable>' = '<SetVariable name="BgColorOverview_SamPre">rgba(245, 245, 245, 20)</SetVariable>'
  '<SetVariable name="BgColorWaveform_12">#0f0f0e</SetVariable>' = '<SetVariable name="BgColorWaveform_12">#fafafa</SetVariable>'
  '<SetVariable name="BgColorWaveform_34">#001b23</SetVariable>' = '<SetVariable name="BgColorWaveform_34">#eaf6f8</SetVariable>'
  '<SetVariable name="AxesColor">#999</SetVariable>' = '<SetVariable name="AxesColor">#777777</SetVariable>'
  '<SetVariable name="BeatColor">#999</SetVariable>' = '<SetVariable name="BeatColor">#555555</SetVariable>'
  '<SetVariable name="PlayedOverlayColor">#dd151515</SetVariable>' = '<SetVariable name="PlayedOverlayColor">#b8ffffff</SetVariable>'
  '<SetVariable name="BarBgColor">#020202</SetVariable>' = '<SetVariable name="BarBgColor">#f0f0f0</SetVariable>'
  '<SetVariable name="BarColorPitch">#888</SetVariable>' = '<SetVariable name="BarColorPitch">#555555</SetVariable>'
  # NotSoClassic
  '<SetVariable name="BgColorOverview_12">rgba(15, 15, 15, 20)</SetVariable>' = '<SetVariable name="BgColorOverview_12">rgba(245, 245, 245, 20)</SetVariable>'
  '<SetVariable name="BgColorOverview_34">rgba(0, 27, 35, 120)</SetVariable>' = '<SetVariable name="BgColorOverview_34">rgba(220, 240, 245, 120)</SetVariable>'
  '<SetVariable name="BgColorOverview_SamPre">#0f0f0f</SetVariable>' = '<SetVariable name="BgColorOverview_SamPre">#f2f2f2</SetVariable>'
  '<SetVariable name="AxesColor">#ffffff</SetVariable>' = '<SetVariable name="AxesColor">#444444</SetVariable>'
  '<SetVariable name="BeatColor">#ffffff</SetVariable>' = '<SetVariable name="BeatColor">#222222</SetVariable>'
  '<SetVariable name="PlayedOverlayColor">#bb000000</SetVariable>' = '<SetVariable name="PlayedOverlayColor">#b8ffffff</SetVariable>'
}

foreach ($k in $repls.Keys) {
    if (-not $q.Contains($k)) { Write-Warning "Missing: $k" }
    $q = $q.Replace($k, $repls[$k])
}
[IO.File]::WriteAllText($p, $q)
Write-Output 'skin.xml colors updated'
