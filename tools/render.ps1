# Renders entry.png: the world news of Friday 4 December 2026 in one picture (version 3, 19 stories, 6 continents).
# Usage (from the repository root):  powershell -ExecutionPolicy Bypass -File tools/render.ps1 [-Out entry.png] [-Preview preview300.png]
# Pure .NET System.Drawing, flat shapes only. Non-ASCII characters are built with [char] so the
# script reads the same under Windows PowerShell 5.1 whatever the file encoding.
# Every text box is measured first: the script stops with an error rather than clip or overlap text.
param(
  [string]$Out = (Join-Path (Split-Path -Parent $PSScriptRoot) 'entry.png'),
  [string]$Preview = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$W = 1024; $H = 1024
$script:fitErrors = @()
$dot   = [string][char]0x00B7      # middle dot
$deg   = [string][char]0x00B0      # degree sign
$minus = [string][char]0x2212      # minus sign
$ndash = [string][char]0x2013

function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }
function Br([string]$hex) { New-Object System.Drawing.SolidBrush (C $hex) }
function Pn([string]$hex, [float]$w) {
  $p = New-Object System.Drawing.Pen ((C $hex), $w)
  $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p.LineJoin = 'Round'
  return $p
}
function F([float]$size, [string]$style = 'Regular', [string]$family = 'Segoe UI') {
  New-Object System.Drawing.Font ($family, $size, [System.Drawing.FontStyle]$style, [System.Drawing.GraphicsUnit]::Pixel)
}
function RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2 * $r
  $gp.AddArc($x, $y, $d, $d, 180, 90)
  $gp.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $gp.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $gp.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $gp.CloseFigure()
  return $gp
}
function Pts([float[]]$xy) {
  $list = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
  for ($i = 0; $i -lt $xy.Length; $i += 2) { $list.Add((New-Object System.Drawing.PointF ($xy[$i], $xy[$i + 1]))) }
  return $list.ToArray()
}
# Word-wraps text into a box; returns the height used. Throws if it does not fit, so nothing is ever clipped silently.
function Text([System.Drawing.Graphics]$g, [string]$s, $font, $brush, [float]$x, [float]$y, [float]$w, [float]$maxH, [string]$name) {
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Trimming = 'None'
  $size = $g.MeasureString($s, $font, [int]$w, $fmt)
  if ($size.Height -gt $maxH + 0.5) { $script:fitErrors += "Text '$name' needs $([int]$size.Height)px but has $maxH px: $s" }
  $g.DrawString($s, $font, $brush, (New-Object System.Drawing.RectangleF ($x, $y, $w, $maxH)), $fmt)
  return $size.Height
}
# One line of text that must fit in width $w; returns its width.
function Line([System.Drawing.Graphics]$g, [string]$s, $font, $brush, [float]$x, [float]$y, [float]$w, [string]$name) {
  $sw = $g.MeasureString($s, $font, 4000, [System.Drawing.StringFormat]::GenericTypographic).Width
  if ($sw -gt $w) { $script:fitErrors += "Line '$name' is $([int]$sw)px wide but has $([int]$w)px: $s" }
  $g.DrawString($s, $font, $brush, $x, $y, [System.Drawing.StringFormat]::GenericTypographic)
  return $sw
}

# ---------- status labels ----------
$statusColor = @{ CONFIRMED = '#2FA86A'; OFFICIAL = '#3B8FE0'; CLAIM = '#E8752A'; FORECAST = '#9B6BE0' }
$fChip = F 10.5 'Bold'
function ChipWidth($g, [string]$label) { $g.MeasureString($label, $fChip, 4000, [System.Drawing.StringFormat]::GenericTypographic).Width + 12 }
function Chip($g, [string]$label, [float]$x, [float]$y) {
  $chw = ChipWidth $g $label
  $g.FillPath((Br $statusColor[$label]), (RoundRect $x $y $chw 17 8.5))
  $g.DrawString($label, $fChip, (Br '#FFFFFF'), $x + 6, $y + 2.5, [System.Drawing.StringFormat]::GenericTypographic)
  return $chw
}
function Badge($g, [string]$n, [float]$x, [float]$y, [float]$d, [float]$fs) {
  $g.FillEllipse((Br '#F2B134'), $x, $y, $d, $d)
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $g.DrawString($n, (F $fs 'Bold'), (Br '#0E1726'), (New-Object System.Drawing.RectangleF ($x, ($y + 0.5), $d, $d)), $sf)
}

$bmp = New-Object System.Drawing.Bitmap ($W, $H, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'
$g.InterpolationMode = 'HighQualityBicubic'
$g.PixelOffsetMode = 'HighQuality'

$M = 22; $CW = $W - 2 * $M
$card = Br '#18263D'; $white = Br '#FFFFFF'; $yellow = Br '#F2B134'
$soft = Br '#C9D3E3'; $grey = Br '#8D9BB3'

# ---------- header ----------
$g.Clear((C '#0E1726'))
$g.FillRectangle($yellow, $M, 18, 7, 92)
[void](Line $g "WORLD NEWS IN ONE PICTURE  $dot  19 STORIES  $dot  6 CONTINENTS" (F 17 'Bold') $yellow ($M + 18) 16 640 'kicker')
[void](Line $g 'Friday, 4 December 2026' (F 54 'Bold') $white ($M + 14) 31 636 'title')
[void](Line $g 'Every story carries a status label and its sources. Numbers on the map match the stories.' (F 14) $soft ($M + 18) 104 640 'sub')
# date-proof box
$bx = 676; $bw = $W - $M - $bx
$g.DrawPath((Pn '#F2B134' 2), (RoundRect $bx 18 $bw 96 10))
[void](Line $g 'DATE CHECK' (F 13 'Bold') $yellow ($bx + 12) 26 ($bw - 24) 'dc1')
[void](Text $g 'All 19 events happened, or were first reported, on Friday 4 Dec 2026 (UTC). Stories from other days are listed bottom right as left out.' (F 13.5) $white ($bx + 12) 44 ($bw - 24) 66 'dc2')

# ---------- in numbers ----------
$ny = 126; $nh = 60
$g.FillPath($card, (RoundRect $M $ny $CW $nh 10))
[void](Text $g "IN`nNUMBERS" (F 13 'Bold') $yellow ($M + 12) ($ny + 13) 80 40 'numsTitle')
$nums = @(
  @("${minus}6,000", 'US jobs in November'),
  @('62', 'dead in Papua unrest'),
  @('11,111', 'displaced in Papua'),
  @('3', 'tankers hit (Iran claim)'),
  @('~40', 'nations vs shadow fleet'),
  @("39${deg}C", 'Sydney forecast')
)
$tx0 = $M + 96; $tw = ($M + $CW - $tx0) / 6
for ($i = 0; $i -lt 6; $i++) {
  $x = $tx0 + $i * $tw
  $g.FillRectangle((Br '#2A3B57'), $x - 4, $ny + 10, 1.5, $nh - 20)
  [void](Line $g $nums[$i][0] (F 25 'Bold') $white ($x + 6) ($ny + 5) ($tw - 10) "num$i")
  [void](Line $g $nums[$i][1] (F 12) $soft ($x + 7) ($ny + 38) ($tw - 10) "numlbl$i")
}

# ---------- lead stories (1-4) ----------
$leads = @(
  @{ n = '1'; tag = "MIDDLE EAST $dot IRAN WAR"; st = 'CLAIM'
     head = "Iran's Guards say 3 tankers hit sea mines in the Strait of Hormuz"
     why = "Why it matters: about a fifth of the world's oil passes through Hormuz (US EIA). Iran's claim is not independently verified."
     src = 'Source: IRGC, via Al Jazeera, Al Arabiya, Reuters' },
  @{ n = '2'; tag = "ASIA $dot INDONESIA $dot RIOTS AFTER A HOAX, POLICE SAY"; st = 'OFFICIAL'
     head = 'Papua unrest: police count 62 dead, 69 hurt, 11,111 displaced'
     why = 'Why it matters: police say a false post that 18 Papuan students died in Kendari fuelled the riots; 2 spreaders named suspects Friday.'
     src = 'Source: Polri, via Kompas, kumparan, CNN Indonesia, Okezone' },
  @{ n = '3'; tag = "NORTH AMERICA $dot USA"; st = 'OFFICIAL'
     head = 'US economy lost 6,000 jobs in November; unemployment is 4.0%'
     why = 'Why it matters: forecasters expected a gain of about 86,000, so the report missed by roughly 92,000 jobs.'
     src = 'Source: US Labor Department, via NBC News, Al Jazeera' },
  @{ n = '4'; tag = "EUROPE $dot UKRAINE WAR"; st = 'CONFIRMED'
     head = "About 40 nations vow a tougher clampdown on Russia's shadow fleet"
     why = "Why it matters: these tankers carry Russian oil around Western sanctions, and oil money helps pay for Russia's war."
     src = 'Source: Paris talks led by France and UK, via Al Jazeera, France 24, Euronews' }
)
$ly = $ny + $nh + 8; $lw = ($CW - 10) / 2; $lh = 138
for ($i = 0; $i -lt 4; $i++) {
  $s = $leads[$i]
  $x = $M + ($i % 2) * ($lw + 10); $y = $ly + [math]::Floor($i / 2) * ($lh + 8)
  $g.FillPath($card, (RoundRect $x $y $lw $lh 12))
  $g.FillRectangle((Br $statusColor[$s.st]), $x, $y + 12, 4, $lh - 24)
  Badge $g $s.n ($x + 12) ($y + 11) 30 17
  $chw = ChipWidth $g $s.st
  [void](Chip $g $s.st ($x + $lw - 12 - $chw) ($y + 13))
  [void](Line $g $s.tag (F 13.5 'Bold') $yellow ($x + 52) ($y + 12) ($lw - 70 - $chw) "ltag$i")
  [void](Text $g $s.head (F 20 'Bold') $white ($x + 50) ($y + 30) ($lw - 62) 56 "lhead$i")
  [void](Text $g $s.why (F 12.5) $soft ($x + 50) ($y + 86) ($lw - 62) 35 "lwhy$i")
  [void](Line $g $s.src (F 11.5) $grey ($x + 52) ($y + 121) ($lw - 64) "lsrc$i")
}

# ---------- medium stories (5-13) ----------
$mids = @(
  @{ n = '5';  tag = 'RUSSIA';      st = 'OFFICIAL';  head = 'Blast at Sarov nuclear research centre kills 5; radiation normal'; src = 'Rosatom, via Reuters, NBC News' },
  @{ n = '6';  tag = 'UKRAINE';     st = 'OFFICIAL';  head = 'Overnight drones hit power sites in 3 regions; Kyiv mourns 13+ killed'; src = 'Ukraine PM via Ukrinform; Kyiv city via UNN' },
  @{ n = '7';  tag = "S. AMERICA $dot MERCOSUR"; st = 'CONFIRMED'; head = "Mercosur summit: Lula says members' solo trade deals cross a 'red line'"; src = 'Montevideo; Reuters, AP, Euronews' },
  @{ n = '8';  tag = 'WORLD HEALTH'; st = 'OFFICIAL'; head = "WHO cancer agency: smoking cannabis 'probably' causes cancer"; src = 'IARC, Reuters' },
  @{ n = '9';  tag = 'USA';         st = 'CONFIRMED'; head = 'Ex-security adviser John Bolton sentenced to 6 months'; src = 'NBC News, Al Jazeera' },
  @{ n = '10'; tag = 'SOUTH KOREA'; st = 'CONFIRMED'; head = "Court cuts ex-president Yoon's drone-case sentence to 23 years"; src = 'Yonhap, Korea Times' },
  @{ n = '11'; tag = 'CUBA';        st = 'CONFIRMED'; head = 'Small plane drops leaflets over Havana urging free elections'; src = 'AP, Al Jazeera' },
  @{ n = '12'; tag = 'IRAQ';        st = 'CONFIRMED'; head = "Huge Baghdad crowd answers Sadr's call to pray for reform"; src = 'Al Jazeera, Arab News, The National' },
  @{ n = '13'; tag = 'AUSTRALIA';   st = 'FORECAST';  head = "Sydney heatwave: 39${deg}C forecast, west above 40${deg}C"; src = 'AP, Al Jazeera' }
)
$my = $ly + 2 * $lh + 8 + 8; $mw = ($CW - 16) / 3; $mh = 77
for ($i = 0; $i -lt 9; $i++) {
  $s = $mids[$i]
  $x = $M + ($i % 3) * ($mw + 8); $y = $my + [math]::Floor($i / 3) * ($mh + 6)
  $g.FillPath($card, (RoundRect $x $y $mw $mh 10))
  Badge $g $s.n ($x + 8) ($y + 8) 22 12
  $chw = ChipWidth $g $s.st
  [void](Chip $g $s.st ($x + $mw - 8 - $chw) ($y + 7))
  [void](Line $g $s.tag (F 11.5 'Bold') $yellow ($x + 37) ($y + 9) ($mw - 50 - $chw) "mtag$i")
  [void](Text $g $s.head (F 14 'Bold') $white ($x + 35) ($y + 23) ($mw - 42) 39 "mhead$i")
  [void](Line $g $s.src (F 10.5) $grey ($x + 37) ($y + 61) ($mw - 44) "msrc$i")
}

# ---------- map ----------
$by = $my + 3 * $mh + 12 + 8
$mapW = 480; $mapX = $M; $mapY = $by + 18; $mapH = 172
[void](Line $g "WHERE IT HAPPENED  $dot  numbers = stories" (F 12 'Bold') $yellow ($M + 2) $by 470 'mapTitle')
$g.FillPath((Br '#13233D'), (RoundRect $mapX $mapY $mapW $mapH 10))
$lon0 = -130; $lon1 = 160; $lat0 = 74; $lat1 = -40
function MX([float]$lon) { $script:mapX + ($lon - $script:lon0) / ($script:lon1 - $script:lon0) * $script:mapW }
function MY([float]$lat) { $script:mapY + ($script:lat0 - $lat) / ($script:lat0 - $script:lat1) * $script:mapH }
function Land([float[]]$ll) {
  $xy = @()
  for ($i = 0; $i -lt $ll.Length; $i += 2) { $xy += (MX $ll[$i]); $xy += (MY $ll[$i + 1]) }
  $g.FillPolygon((Br '#2C4166'), (Pts $xy))
}
$clip = RoundRect $mapX $mapY $mapW $mapH 10
$g.SetClip($clip)
Land @(-168,66, -160,71, -140,70, -120,72, -95,74, -80,73, -62,60, -55,52, -66,45, -75,38, -81,31, -80,25, -82,29, -90,30, -97,26, -97,21, -90,21, -87,15, -83,9, -78,8, -85,12, -92,15, -105,20, -110,24, -117,33, -124,40, -125,48, -135,58, -150,60, -165,60)
Land @(-55,82, -25,83, -20,72, -40,62, -52,65, -58,76)
Land @(-78,8, -60,10, -50,0, -35,-6, -40,-22, -48,-28, -58,-38, -65,-48, -70,-55, -75,-50, -72,-30, -70,-18, -80,-5, -80,2)
Land @(-84,22, -78,23, -74,20, -80,21)
Land @(-10,36, -9,43, -2,44, -5,48, 2,51, 8,54, 10,58, 5,62, 15,69, 28,71, 40,67, 60,68, 60,50, 50,45, 40,41, 28,41, 26,38, 22,37, 18,40, 12,44, 8,44, 3,42, -5,36)
Land @(-6,50, 2,51, -2,56, -5,58, -3,55)
Land @(60,68, 80,73, 105,78, 140,72, 170,70, 180,66, 170,60, 160,52, 140,55, 135,43, 128,35, 122,40, 120,30, 110,20, 108,11, 104,2, 100,8, 98,16, 92,22, 80,8, 72,20, 66,25, 57,25, 52,28, 48,30, 56,24, 58,20, 52,15, 44,12, 40,20, 35,28, 35,33, 36,36, 28,41, 40,41, 50,45, 60,50)
Land @(-17,21, -10,30, -5,36, 10,37, 20,32, 32,31, 35,28, 43,12, 51,12, 45,2, 40,-10, 40,-15, 35,-25, 20,-35, 15,-28, 12,-15, 13,-5, 9,4, -5,5, -15,10, -17,15)
Land @(44,-25, 50,-15, 48,-25)
Land @(114,-22, 122,-17, 130,-12, 137,-12, 142,-11, 146,-19, 153,-26, 150,-37, 140,-38, 132,-32, 118,-35, 115,-34)
Land @(95,5, 106,-6, 100,-1)
Land @(109,1, 117,7, 119,0, 116,-4, 110,-3)
Land @(131,-1, 141,-3, 150,-10, 141,-9, 137,-5)
Land @(105,-6, 114,-8, 106,-7)
Land @(130,31, 136,34, 141,36, 142,43, 140,41, 135,35)
Land @(120,18, 122,18, 124,12, 126,7, 122,8)
$fCont = F 10.5 'Bold'; $contBr = Br '#7186A8'
foreach ($c in @(@('NORTH AMERICA', -124, 69), @('EUROPE', -22, 66), @('AFRICA', 12, 10), @('ASIA', 88, 58), @('OCEANIA', 98, -27), @('S. AMERICA', -72, -12))) {
  $g.DrawString($c[0], $fCont, $contBr, (MX $c[1]), (MY $c[2]), [System.Drawing.StringFormat]::GenericTypographic)
}
# pins: label, lon, lat, bubble offset dx, dy (pixels)
$pins = @(
  @('3 9', -77, 38.9, -30, -4), @('11', -82.4, 23.1, -18, 10), @('7', -56.2, -34.9, 18, -4),
  @('4 8 17', 3, 47, -26, 14), @('6', 30.5, 50.4, -4, -16), @('5', 43.3, 54.9, 16, -12),
  @('19', 34.4, 31.5, -20, 10), @('12', 44.4, 33.3, -4, -22), @('16', 51.4, 35.7, 16, -14), @('1', 56.3, 26.6, 16, 10),
  @('18', 25.6, -34, 18, -6), @('15', 96.2, 16.8, -16, 12), @('14', 121, 14.6, 16, 4),
  @('10', 127, 37.5, 14, -8), @('2', 138.9, -4.1, -16, 10), @('13', 151.2, -33.9, -18, -8)
)
$fPin = F 11 'Bold'; $leader = Pn '#F2B134' 1.3
foreach ($p in $pins) {
  $px = MX $p[1]; $py = MY $p[2]
  $bxp = $px + $p[3]; $byp = $py + $p[4]
  $g.DrawLine($leader, $px, $py, $bxp, $byp)
  $g.FillEllipse($white, $px - 2.5, $py - 2.5, 5, 5)
  $tw2 = $g.MeasureString($p[0], $fPin, 4000, [System.Drawing.StringFormat]::GenericTypographic).Width
  $bw2 = [math]::Max(16, $tw2 + 8)
  $g.FillPath($yellow, (RoundRect ($bxp - $bw2 / 2) ($byp - 8) $bw2 16 8))
  $g.DrawString($p[0], $fPin, (Br '#0E1726'), $bxp - $tw2 / 2, $byp - 6.5, [System.Drawing.StringFormat]::GenericTypographic)
}
$g.ResetClip()

# legend under the map
$gy = $mapY + $mapH + 6
$legend = @(
  @('CONFIRMED', 'reported as fact by 2+ outlets'), @('OFFICIAL', 'figure or ruling from an authority'),
  @('CLAIM', "one side's word, unverified"), @('FORECAST', 'a prediction')
)
for ($i = 0; $i -lt 4; $i++) {
  $x = $M + ($i % 2) * 242; $y = $gy + [math]::Floor($i / 2) * 20
  $chw = Chip $g $legend[$i][0] $x $y
  [void](Line $g $legend[$i][1] (F 11.5) $soft ($x + $chw + 5) ($y + 2) (236 - $chw - 5) "leg$i")
}

# ---------- right column: briefs and left-out box ----------
$rx = $M + $mapW + 12; $rw = $W - $M - $rx
$briefs = @(
  @{ n = '14'; st = 'CONFIRMED'; t = 'Philippines: VP Sara Duterte testifies at her impeachment trial'; src = 'Al Jazeera, Rappler' },
  @{ n = '15'; st = 'CONFIRMED'; t = "Myanmar: rallies against UN court's Rohingya genocide ruling"; src = 'Al Jazeera, Arab News' },
  @{ n = '16'; st = 'CONFIRMED'; t = "Tehran hosts ECO summit; Pakistan's Sharif urges diplomacy"; src = 'Al Jazeera, Business Recorder' },
  @{ n = '17'; st = 'OFFICIAL';  t = "WEF board picks ECB chief Lagarde as chair, pending ECB approval"; src = 'WEF statement, Reuters, Al Jazeera' },
  @{ n = '18'; st = 'CONFIRMED'; t = "Cricket: SA's Pretorius, 20, youngest with tons in all formats"; src = 'Gqeberha v Bangladesh; ESPNcricinfo, Dhaka Tribune' },
  @{ n = '19'; st = 'OFFICIAL';  t = 'Gaza: UN chief urges Israel to lift aid curbs as storms hit'; src = 'Euronews, Al Jazeera' }
)
[void](Line $g "IN BRIEF" (F 12 'Bold') $yellow ($rx + 2) $by 200 'briefTitle')
$y = $by + 18
$fBrief = F 12; $fBriefSrc = F 10.5
foreach ($b in $briefs) {
  Badge $g $b.n $rx ($y + 1) 18 10
  $chw = Chip $g $b.st ($rx + 23) ($y + 1)
  [void](Line $g $b.t $fBrief $white ($rx + 30 + $chw) ($y + 1) ($rw - 32 - $chw) "brief$($b.n)")
  [void](Line $g $b.src $fBriefSrc $grey ($rx + 30 + $chw) ($y + 17) ($rw - 32 - $chw) "bsrc$($b.n)")
  $y += 30
}
# date check: popular stories left out because they belong to another day
$oy = $y + 1; $oh = $H - 7 - $oy
$g.DrawPath((Pn '#E8752A' 1.5), (RoundRect $rx $oy $rw $oh 8))
[void](Line $g "DATE CHECK $dot LEFT OUT (happened on another day)" (F 11.5 'Bold') (Br '#F5A25D') ($rx + 10) ($oy + 6) ($rw - 20) 'loTitle')
$left = @(
  "Kendari hoax: 2 arrested $ndash Thu 3", "Kyiv strikes that killed 13 $ndash Wed 2, Thu 3",
  "UN Horn of Africa famine alert $ndash Thu 3", "41 elephants dead in Botswana $ndash Thu 3",
  "Trump's 63 pardons $ndash Thu 3", "US Democrats reach 260 House seats $ndash Thu 3",
  "Ethiopia presidency vote $ndash Thu 3", "Gambia's presidential election $ndash Sat 5"
)
$colW = ($rw - 20) / 2
for ($i = 0; $i -lt $left.Count; $i++) {
  $x = $rx + 10 + ($i % 2) * $colW; $yy = $oy + 22 + [math]::Floor($i / 2) * 13.5
  [void](Line $g $left[$i] (F 10.5) $soft $x $yy ($colW - 4) "lo$i")
}
$need = $oy + 22 + 4 * 13.5 + 3
if ($need -gt $oy + $oh) { $script:fitErrors += "left-out box needs $([int]$need) but ends at $([int]($oy + $oh))" }

# footer: outlets used
$fy = $gy + 42
[void](Text $g 'Main sources: Reuters, AP, Al Jazeera, NBC News, Euronews, France 24, Ukrinform, IARC, WEF. Papua and the Kendari hoax: Indonesian police (Polri) via Kompas, kumparan, CNN Indonesia, Okezone.' (F 10.5) $grey $M $fy $mapW ($H - 4 - $fy) 'footer')

$g.Dispose()
# Refuse to write an image in which any text did not fit (all problems listed at once).
if ($script:fitErrors.Count -gt 0) { throw ("Text does not fit:`n" + ($script:fitErrors -join "`n")) }
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Output "wrote $Out"
if ($Preview) {
  $small = New-Object System.Drawing.Bitmap (300, 300)
  $sg = [System.Drawing.Graphics]::FromImage($small)
  $sg.InterpolationMode = 'HighQualityBicubic'
  $sg.DrawImage($bmp, 0, 0, 300, 300)
  $sg.Dispose()
  $small.Save($Preview, [System.Drawing.Imaging.ImageFormat]::Png)
  $small.Dispose()
  Write-Output "wrote $Preview"
}
$bmp.Dispose()
